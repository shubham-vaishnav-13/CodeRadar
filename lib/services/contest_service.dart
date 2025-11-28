import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class Contest {
  final String id;
  final String title;
  final DateTime startTime;
  final Duration duration;
  final String resource;
  final String url;

  Contest({
    required this.id,
    required this.title,
    required this.startTime,
    required this.duration,
    required this.resource,
    required this.url,
  });

  // Convert to JSON for caching
  Map<String, dynamic> toJson() => {
    'id': id,
    'event': title,
    'start': startTime.toIso8601String(),
    'duration': duration.inSeconds,
    'resource': resource,
    'href': url,
  };

  factory Contest.fromJson(Map<String, dynamic> json) {
    try {
      final id = json['id']?.toString() ?? '';
      final title = json['event']?.toString() ?? 'Unknown Contest';
      
      
      DateTime startTime;
      final rawStart = json['start']?.toString();
      if (rawStart != null && rawStart.isNotEmpty) {
        try {
          // Normalize to RFC3339: replace space with 'T', ensure timezone suffix.
          String s = rawStart.trim();
          if (!s.contains('T') && s.contains(' ')) {
            s = s.replaceFirst(' ', 'T');
          }
          // Normalize offsets like +0000 -> +00:00
          final m = RegExp(r"([+-])(\d{2})(\d{2})$").firstMatch(s);
          if (m != null) {
            s = s.replaceFirst(RegExp(r"([+-]\d{4})$"), "${m.group(1)}${m.group(2)}:${m.group(3)}");
          }
          final hasTz = RegExp(r"(Z|[+-]\d{2}:\d{2})$").hasMatch(s);
          if (!hasTz) {
            s = s.endsWith('Z') ? s : s + 'Z';
          }
          final parsed = DateTime.parse(s);
          startTime = parsed.toUtc();
        } catch (e) {
          startTime = DateTime.now().toUtc();
        }
      } else {
        startTime = DateTime.now().toUtc();
      }
      
      // Parse duration safely
      Duration duration;
      try {
        final durationValue = json['duration'];
        if (durationValue is int) {
          duration = Duration(seconds: durationValue);
        } else if (durationValue is String) {
          final secs = double.tryParse(durationValue)?.round() ?? int.parse(durationValue);
          duration = Duration(seconds: secs);
        } else {
          duration = const Duration(hours: 2); // default
        }
      } catch (e) {
        duration = const Duration(hours: 2); // default
      }
      
      // Parse resource safely
      String resource;
      if (json['resource'] is Map) {
        resource = json['resource']['name']?.toString() ?? 'Unknown';
      } else {
        resource = json['resource']?.toString() ?? 'Unknown';
      }
      
      final url = json['href']?.toString() ?? '';

      return Contest(
        id: id,
        title: title,
        startTime: startTime,
        duration: duration,
        resource: resource,
        url: url,
      );
    } catch (e) {
      // Return a default contest if parsing fails
      return Contest(
        id: 'error',
        title: 'Error parsing contest',
        startTime: DateTime.now(),
        duration: const Duration(hours: 2),
        resource: 'Unknown',
        url: '',
      );
    }
  }

  // Helper methods for display
  // Convert a DateTime to India Standard Time (UTC+05:30)
  static DateTime _toIst(DateTime dt) => dt.toUtc().add(const Duration(hours: 5, minutes: 30));

  // Start time in IST
  DateTime get startTimeIst => _toIst(startTime);

  // Format IST datetime like: 20 Sep 2025, 14:30 IST
  String get startTimeIstFormatted {
    final dt = startTimeIst;
    const months = [
      'Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'
    ];
    String two(int n) => n.toString().padLeft(2, '0');
    final day = two(dt.day);
    final mon = months[dt.month - 1];
    final year = dt.year;
    final hour = two(dt.hour);
    final min = two(dt.minute);
    return '$day $mon $year, $hour:$min IST';
  }

  String get formattedStartTime {
    final now = DateTime.now();
    final difference = startTime.difference(now);
    
    if (difference.isNegative) {
      // Contest has started or ended
      final pastDifference = now.difference(startTime);
      if (pastDifference.inHours < 24) {
        return 'Live now';
      } else {
        return 'Ended';
      }
    } else {
      // Contest is upcoming - format as dd:hh:mm
      final days = difference.inDays;
      final hours = difference.inHours % 24;
      final minutes = difference.inMinutes % 60;
      
      return '${days.toString().padLeft(2, '0')}:${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}';
    }
  }

  String get formattedDuration {
    final days = duration.inDays;
    final hours = duration.inHours % 24;
    final minutes = duration.inMinutes % 60;
    
    if (days > 0) {
      return '${days}d ${hours}h ${minutes}m';
    } else if (hours > 0) {
      return '${hours}h ${minutes}m';
    } else {
      return '${minutes}m';
    }
  }

  // Additional helper for countdown display
  String get countdownDisplay {
    // Use IST consistently
    final nowIst = DateTime.now().toUtc().add(const Duration(hours: 5, minutes: 30));
    final difference = startTimeIst.difference(nowIst);
    
    if (difference.isNegative) {
      return 'Started';
    }
    
    final days = difference.inDays;
    final hours = difference.inHours % 24;
    final minutes = difference.inMinutes % 60;
    final seconds = difference.inSeconds % 60;
    
    return '${days.toString().padLeft(2, '0')}:${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}

class ContestService {
  // Singleton pattern
  static final ContestService _instance = ContestService._internal();
  factory ContestService() => _instance;
  ContestService._internal() : _client = http.Client();
  
  static const String _username = 'shubham_2313';
  static const String _apiKey = '8ed69fc3c9f22c6317619f546766b7d57ea0023b';
  static const String _baseUrl = 'https://clist.by/api/v2/contest/';
  static const Duration _cacheTimeout = Duration(minutes: 30);
  static const String _cacheKey = 'cached_contests';
  static const String _cacheTimeKey = 'cache_time';

  final http.Client _client;
  List<Contest>? _cachedContests;
  DateTime? _lastCacheTime;

  // Check if cache is still valid
  bool get _isCacheValid => _lastCacheTime != null && 
      DateTime.now().difference(_lastCacheTime!) < _cacheTimeout;

  // Load cached contests from persistent storage
  Future<void> _loadCachedData() async {
    if (_cachedContests != null) return; // Already loaded in memory
    
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedJson = prefs.getString(_cacheKey);
      final cacheTimeStr = prefs.getString(_cacheTimeKey);
      
      if (cachedJson != null && cacheTimeStr != null) {
        _lastCacheTime = DateTime.parse(cacheTimeStr);
        final List<dynamic> contestsJson = json.decode(cachedJson);
        _cachedContests = contestsJson
            .map((json) => Contest.fromJson(json as Map<String, dynamic>))
            .where((contest) => contest.id != 'error')
            .toList();
        print('Loaded ${_cachedContests!.length} contests from persistent cache');
      }
    } catch (e) {
      print('Error loading cached data: $e');
      _cachedContests = null;
      _lastCacheTime = null;
    }
  }

  // Save contests to persistent storage
  Future<void> _saveCachedData(List<Contest> contests) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final contestsJson = contests.map((c) => c.toJson()).toList();
      await prefs.setString(_cacheKey, json.encode(contestsJson));
      await prefs.setString(_cacheTimeKey, DateTime.now().toIso8601String());
      print('Saved ${contests.length} contests to persistent cache');
    } catch (e) {
      print('Error saving cached data: $e');
    }
  }

  // Clear cache
  Future<void> clearCache() async {
    _cachedContests = null;
    _lastCacheTime = null;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_cacheKey);
      await prefs.remove(_cacheTimeKey);
      print('Cache cleared');
    } catch (e) {
      print('Error clearing cache: $e');
    }
  }

  Future<List<Contest>> fetchUpcomingContests({int limit = 30, bool forceRefresh = false}) async {
    // Load cached data from persistent storage if not in memory
    await _loadCachedData();
    
    // Return cached data if valid and not forcing refresh
    if (!forceRefresh && _isCacheValid && _cachedContests != null) {
      print('Returning cached contests (age: ${DateTime.now().difference(_lastCacheTime!).inMinutes} minutes)');
      // Filter out past contests from cache
      final now = DateTime.now();
      final validContests = _cachedContests!.where((c) => c.startTime.isAfter(now)).toList();
      if (validContests.isNotEmpty) {
        return validContests;
      }
      // If all cached contests are past, fetch new ones
      print('All cached contests are past, fetching new data');
    }

    final nowUtcIso = DateTime.now().toUtc().toIso8601String();
    final uri = Uri.parse(_baseUrl).replace(queryParameters: {
      'username': _username,
      'api_key': _apiKey,
      'upcoming': 'true',
      'start__gte': nowUtcIso,
      'limit': limit.toString(),
      'order_by': 'start',
    });

    int retryCount = 0;
    const maxRetries = 3;
    
    while (retryCount < maxRetries) {
      try {
        print('Fetching contests from: $uri (attempt ${retryCount + 1})'); // Debug log
        
        final response = await _client.get(uri).timeout(
          const Duration(seconds: 15),
        );

        print('Response status: ${response.statusCode}'); // Debug log

        if (response.statusCode == 429) {
          // Rate limited, wait and retry
          await Future.delayed(Duration(seconds: (retryCount + 1) * 2));
          retryCount++;
          continue;
        }

        if (response.statusCode != 200) {
          throw Exception('Failed to load contests: HTTP ${response.statusCode}');
        }

  final jsonData = json.decode(response.body);
        
        if (jsonData is! Map<String, dynamic>) {
          throw Exception('Invalid response format');
        }
        
        final objects = jsonData['objects'];
        if (objects is! List) {
          throw Exception('No contests data found');
        }
        
        final contests = <Contest>[];
        for (final contestJson in objects) {
          if (contestJson is Map<String, dynamic>) {
            try {
              final contest = Contest.fromJson(contestJson);
              if (contest.id != 'error') { // Only add valid contests
                contests.add(contest);
              }
            } catch (e) {
              print('Error parsing contest: $e'); // Debug log
              continue; // Skip invalid contests
            }
          }
        }
        print('Parsed contests count: ${contests.length}');
        
        // Update cache (both in-memory and persistent)
        _cachedContests = contests;
        _lastCacheTime = DateTime.now();
        await _saveCachedData(contests);
        
        return contests;
      } catch (e) {
        print('Error in fetchUpcomingContests (attempt ${retryCount + 1}): $e'); // Debug log
        retryCount++;
        
        if (retryCount >= maxRetries) {
          // If all retries failed and we have cached data, return it (even if stale)
          if (_cachedContests != null && _cachedContests!.isNotEmpty) {
            print('Returning stale cached contests due to error (${_cachedContests!.length} contests)');
            final now = DateTime.now();
            final validContests = _cachedContests!.where((c) => c.startTime.isAfter(now)).toList();
            return validContests.isNotEmpty ? validContests : _cachedContests!;
          }
          throw Exception('Error fetching contests after $maxRetries attempts: $e');
        }
        
        // Wait before retry
        await Future.delayed(Duration(seconds: retryCount * 2));
      }
    }
    
    return [];
  }

  Future<List<Contest>> fetchContestsByPlatform(String platform, {int limit = 30}) async {
    final nowUtcIso = DateTime.now().toUtc().toIso8601String();
    final uri = Uri.parse(_baseUrl).replace(queryParameters: {
      'username': _username,
      'api_key': _apiKey,
      'upcoming': 'true',
      'start__gte': nowUtcIso,
      'limit': limit.toString(),
      'order_by': 'start',
      'resource__name__icontains': platform,
    });

    try {
      final response = await _client.get(uri).timeout(
        const Duration(seconds: 15),
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to load $platform contests: HTTP ${response.statusCode}');
      }

      final jsonData = json.decode(response.body);
      
      if (jsonData is! Map<String, dynamic>) {
        throw Exception('Invalid response format');
      }
      
      final objects = jsonData['objects'];
      if (objects is! List) {
        throw Exception('No contests data found');
      }
      
      final contests = <Contest>[];
      for (final contestJson in objects) {
        if (contestJson is Map<String, dynamic>) {
          try {
            final contest = Contest.fromJson(contestJson);
            if (contest.id != 'error') {
              contests.add(contest);
            }
          } catch (e) {
            continue; // Skip invalid contests
          }
        }
      }
      
      return contests;
    } catch (e) {
      throw Exception('Error fetching $platform contests: $e');
    }
  }
  
  // Get contests happening today
  Future<List<Contest>> getTodaysContests() async {
    final allContests = await fetchUpcomingContests();
    final todayIst = DateTime.now().toUtc().add(const Duration(hours: 5, minutes: 30));
    
    return allContests.where((contest) {
      final contestDate = contest.startTimeIst;
      return contestDate.year == todayIst.year &&
             contestDate.month == todayIst.month &&
             contestDate.day == todayIst.day;
    }).toList();
  }
  
  // Get contests happening this week
  Future<List<Contest>> getThisWeeksContests() async {
    final allContests = await fetchUpcomingContests();
    final nowIst = DateTime.now().toUtc().add(const Duration(hours: 5, minutes: 30));
    final weekEnd = nowIst.add(const Duration(days: 7));
    
    return allContests.where((contest) {
      final start = contest.startTimeIst;
      return start.isAfter(nowIst) && start.isBefore(weekEnd);
    }).toList();
  }
  
  // Get contest by ID
  Future<Contest?> getContestById(String id) async {
    final allContests = await fetchUpcomingContests();
    try {
      return allContests.firstWhere((contest) => contest.id == id);
    } catch (e) {
      return null;
    }
  }
  
  // Check if service is available
  Future<bool> isServiceAvailable() async {
    try {
      final response = await _client.get(
        Uri.parse(_baseUrl),
      ).timeout(const Duration(seconds: 5));
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
  
  void dispose() {
    _client.close();
  }
}
