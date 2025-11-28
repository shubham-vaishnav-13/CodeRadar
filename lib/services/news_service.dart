import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class NewsArticle {
  final String id;
  final String title;
  final String? description;
  final String url;
  final String? imageUrl;
  final String? sourceName;
  final DateTime? publishedAt;

  NewsArticle({
    required this.id,
    required this.title,
    required this.url,
    this.description,
    this.imageUrl,
    this.sourceName,
    this.publishedAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'url': url,
    'description': description,
    'urlToImage': imageUrl,
    'source': {'name': sourceName},
    'publishedAt': publishedAt?.toIso8601String(),
  };

  factory NewsArticle.fromJson(Map<String, dynamic> json) {
    DateTime? published;
    final raw = json['publishedAt']?.toString();
    if (raw != null) {
      try {
        published = DateTime.tryParse(raw)?.toLocal();
      } catch (_) {}
    }
    final source = json['source'] is Map<String, dynamic>
        ? (json['source'] as Map<String, dynamic>)
        : <String, dynamic>{};

    return NewsArticle(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      description: json['description']?.toString(),
      url: (json['url'] ?? '').toString(),
      imageUrl: json['urlToImage']?.toString(),
      sourceName: (source['name'] ?? source['id'] ?? '')?.toString(),
      publishedAt: published,
    );
  }
}

/*
  static const String _endpoint = 'https://news.knowivate.com/api/technologies';
  //static const String _endpoint = 'https://newsapi.org/v2/everything?q=tesla&from=2025-08-22&sortBy=publishedAt&apiKey=f7f526b8b35141e18cb0414158b09170';

*/

class NewsService {
  // Singleton pattern
  static final NewsService _instance = NewsService._internal();
  factory NewsService() => _instance;
  NewsService._internal();
  
  static const String _host = 'newsapi.org';
  static const String _path = '/v2/everything';
  static const String _apiKey = 'f7f526b8b35141e18cb0414158b09170';
  static const String _defaultQuery = 'technologies';
  static const Duration _cacheTimeout = Duration(hours: 1);
  static const String _cacheKeyPrefix = 'cached_news_';
  static const String _cacheTimeKeyPrefix = 'news_cache_time_';

  final Map<String, List<NewsArticle>> _memoryCache = {};
  final Map<String, DateTime> _cacheTime = {};

  // Check if cache is valid for a query
  bool _isCacheValid(String query) {
    final cacheTime = _cacheTime[query];
    return cacheTime != null && 
        DateTime.now().difference(cacheTime) < _cacheTimeout;
  }

  // Load cached news from persistent storage
  Future<List<NewsArticle>?> _loadCachedNews(String query) async {
    if (_memoryCache.containsKey(query) && _isCacheValid(query)) {
      print('Returning news from memory cache for query: $query');
      return _memoryCache[query];
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      final cacheKey = '$_cacheKeyPrefix${query.replaceAll(' ', '_')}';
      final cacheTimeKey = '$_cacheTimeKeyPrefix${query.replaceAll(' ', '_')}';
      
      final cachedJson = prefs.getString(cacheKey);
      final cacheTimeStr = prefs.getString(cacheTimeKey);
      
      if (cachedJson != null && cacheTimeStr != null) {
        final cacheTime = DateTime.parse(cacheTimeStr);
        if (DateTime.now().difference(cacheTime) < _cacheTimeout) {
          final List<dynamic> articlesJson = json.decode(cachedJson);
          final articles = articlesJson
              .map((json) => NewsArticle.fromJson(json as Map<String, dynamic>))
              .toList();
          
          // Update memory cache
          _memoryCache[query] = articles;
          _cacheTime[query] = cacheTime;
          
          print('Loaded ${articles.length} articles from persistent cache for query: $query');
          return articles;
        }
      }
    } catch (e) {
      print('Error loading cached news: $e');
    }
    return null;
  }

  // Save news to persistent storage
  Future<void> _saveCachedNews(String query, List<NewsArticle> articles) async {
    try {
      // Update memory cache
      _memoryCache[query] = articles;
      _cacheTime[query] = DateTime.now();

      // Save to persistent storage
      final prefs = await SharedPreferences.getInstance();
      final cacheKey = '$_cacheKeyPrefix${query.replaceAll(' ', '_')}';
      final cacheTimeKey = '$_cacheTimeKeyPrefix${query.replaceAll(' ', '_')}';
      
      final articlesJson = articles.map((a) => a.toJson()).toList();
      await prefs.setString(cacheKey, json.encode(articlesJson));
      await prefs.setString(cacheTimeKey, DateTime.now().toIso8601String());
      
      print('Saved ${articles.length} articles to persistent cache for query: $query');
    } catch (e) {
      print('Error saving cached news: $e');
    }
  }

  // Clear all news cache
  Future<void> clearCache() async {
    _memoryCache.clear();
    _cacheTime.clear();
    
    try {
      final prefs = await SharedPreferences.getInstance();
      final keys = prefs.getKeys();
      for (final key in keys) {
        if (key.startsWith(_cacheKeyPrefix) || key.startsWith(_cacheTimeKeyPrefix)) {
          await prefs.remove(key);
        }
      }
      print('News cache cleared');
    } catch (e) {
      print('Error clearing news cache: $e');
    }
  }

  Uri _buildRequestUri({String? query}) {
    final fromDate = DateTime.now().subtract(const Duration(days: 30));
    final fromIso = fromDate.toIso8601String().split('T').first;

    return Uri.https(_host, _path, {
      'q': (query ?? _defaultQuery).trim().isEmpty ? _defaultQuery : query ?? _defaultQuery,
      'from': fromIso,
      'sortBy': 'publishedAt',
      'language': 'en',
      'pageSize': '30',
      'apiKey': _apiKey,
    });
  }

  Future<List<NewsArticle>> fetchTechNews({String? query, bool forceRefresh = false}) async {
    final searchQuery = (query ?? _defaultQuery).trim().isEmpty ? _defaultQuery : query ?? _defaultQuery;
    
    // Return cached data if valid and not forcing refresh
    if (!forceRefresh) {
      final cachedArticles = await _loadCachedNews(searchQuery);
      if (cachedArticles != null) {
        return cachedArticles;
      }
    }

    final uri = _buildRequestUri(query: query);
    
    try {
      final res = await http
          .get(uri, headers: const {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 15));

      if (res.statusCode < 200 || res.statusCode >= 300) {
        // If request fails and we have cached data, return it even if stale
        final cachedArticles = _memoryCache[searchQuery];
        if (cachedArticles != null && cachedArticles.isNotEmpty) {
          print('Returning stale cached news due to API error');
          return cachedArticles;
        }
        throw Exception('News API error: HTTP ${res.statusCode}');
      }

      final body = json.decode(res.body) as Map<String, dynamic>;
      if (body['status'] == 'error') {
        throw Exception('News API error: ${body['code'] ?? ''} ${body['message'] ?? ''}'.trim());
      }

      // Prefer the new API shape: { status, totalResults, articles: [...] }
      List<dynamic>? rawList;
      if (body['articles'] is List) {
        rawList = body['articles'] as List<dynamic>;
      } else if (body['news'] is List) {
        // Fallback to old API shape if still returned
        rawList = body['news'] as List<dynamic>;
      }

      if (rawList == null) return [];

      final articles = rawList
          .whereType<Map<String, dynamic>>()
          .map((e) => NewsArticle.fromJson(e))
          .where((a) => a.title.isNotEmpty && a.url.isNotEmpty)
          .toList();

      // Sort by publishedAt descending (latest first)
      final epoch = DateTime.fromMillisecondsSinceEpoch(0);
      articles.sort((a, b) {
        final ad = a.publishedAt ?? epoch;
        final bd = b.publishedAt ?? epoch;
        return bd.compareTo(ad);
      });

      final limitedArticles = articles.length > 15 ? articles.sublist(0, 15) : articles;
      
      // Cache the results
      await _saveCachedNews(searchQuery, limitedArticles);
      
      return limitedArticles;
    } catch (e) {
      // If request fails and we have cached data, return it even if stale
      final cachedArticles = _memoryCache[searchQuery];
      if (cachedArticles != null && cachedArticles.isNotEmpty) {
        print('Returning stale cached news due to error: $e');
        return cachedArticles;
      }
      rethrow;
    }
  }
}

String formatRelativeTime(DateTime? time) {
  if (time == null) return '';
  final now = DateTime.now();
  final diff = now.difference(time);
  if (diff.inSeconds < 60) return 'just now';
  if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
  if (diff.inHours < 24) return '${diff.inHours}h ago';
  if (diff.inDays < 7) return '${diff.inDays}d ago';
  final weeks = (diff.inDays / 7).floor();
  if (weeks < 5) return '${weeks}w ago';
  final months = (diff.inDays / 30).floor();
  return '${months}mo ago';
}
