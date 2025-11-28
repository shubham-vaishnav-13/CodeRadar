import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

// Simple unified model for responses
class CompetitiveProfile {
  final String platform;
  final String username;
  final int solved;
  final int? rating;
  final int? maxRating;
  final String? profileUrl;
  final Map<String, dynamic>? raw;

  CompetitiveProfile({
    required this.platform,
    required this.username,
    required this.solved,
    this.rating,
    this.maxRating,
    this.profileUrl,
    this.raw,
  });

  Map<String, dynamic> toJson() => {
        'platform': platform,
        'username': username,
        'solved': solved,
        'rating': rating,
        'maxRating': maxRating,
        'profileUrl': profileUrl,
        'raw': raw,
      };

  factory CompetitiveProfile.fromJson(Map<String, dynamic> json) {
    return CompetitiveProfile(
      platform: json['platform'] as String,
      username: json['username'] as String,
      solved: json['solved'] as int,
      rating: json['rating'] as int?,
      maxRating: json['maxRating'] as int?,
      profileUrl: json['profileUrl'] as String?,
      raw: json['raw'] as Map<String, dynamic>?,
    );
  }
}

class CompetitiveApiService {
  // Singleton pattern
  static final CompetitiveApiService _instance = CompetitiveApiService._internal();
  factory CompetitiveApiService() => _instance;
  CompetitiveApiService._internal();
  
  // Create a new client for each request to avoid "client closed" issues
  http.Client _createClient() => http.Client();
  
  static const int maxRetries = 3;
  static const Duration retryDelay = Duration(seconds: 2);
  static const Duration _cacheTimeout = Duration(minutes: 10);
  static const String _cacheKeyPrefix = 'competitive_profile_';
  static const String _cacheTimeKeyPrefix = 'competitive_cache_time_';

  final Map<String, CompetitiveProfile> _memoryCache = {};
  final Map<String, DateTime> _cacheTime = {};

  // Check if cache is valid for a handle
  bool _isCacheValid(String cacheKey) {
    final cacheTime = _cacheTime[cacheKey];
    return cacheTime != null && 
        DateTime.now().difference(cacheTime) < _cacheTimeout;
  }

  // Load cached profile from persistent storage
  Future<CompetitiveProfile?> _loadCachedProfile(String cacheKey) async {
    print('[Cache] Checking cache for: $cacheKey');
    
    if (_memoryCache.containsKey(cacheKey) && _isCacheValid(cacheKey)) {
      final age = DateTime.now().difference(_cacheTime[cacheKey]!).inMinutes;
      print('[Cache] ✓ Memory cache HIT for $cacheKey (age: ${age}m)');
      return _memoryCache[cacheKey];
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedJson = prefs.getString('$_cacheKeyPrefix$cacheKey');
      final cacheTimeStr = prefs.getString('$_cacheTimeKeyPrefix$cacheKey');
      
      if (cachedJson != null && cacheTimeStr != null) {
        final cacheTime = DateTime.parse(cacheTimeStr);
        final age = DateTime.now().difference(cacheTime);
        
        if (age < _cacheTimeout) {
          final profile = CompetitiveProfile.fromJson(
            json.decode(cachedJson) as Map<String, dynamic>
          );
          
          // Update memory cache
          _memoryCache[cacheKey] = profile;
          _cacheTime[cacheKey] = cacheTime;
          
          print('[Cache] ✓ Persistent cache HIT for $cacheKey (age: ${age.inMinutes}m)');
          return profile;
        } else {
          print('[Cache] ✗ Cache EXPIRED for $cacheKey (age: ${age.inMinutes}m, max: ${_cacheTimeout.inMinutes}m)');
        }
      } else {
        print('[Cache] ✗ No persistent cache found for $cacheKey');
      }
    } catch (e) {
      print('[Cache] ERROR loading cached profile: $e');
    }
    return null;
  }

  // Save profile to persistent storage
  Future<void> _saveCachedProfile(String cacheKey, CompetitiveProfile profile) async {
    try {
      // Update memory cache
      _memoryCache[cacheKey] = profile;
      _cacheTime[cacheKey] = DateTime.now();

      // Save to persistent storage
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('$_cacheKeyPrefix$cacheKey', json.encode(profile.toJson()));
      await prefs.setString('$_cacheTimeKeyPrefix$cacheKey', DateTime.now().toIso8601String());
      
      print('[Cache] ✓ Saved profile to cache: $cacheKey (platform: ${profile.platform}, solved: ${profile.solved})');
    } catch (e) {
      print('[Cache] ERROR saving cached profile: $e');
    }
  }

  // Clear all cache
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
      print('Competitive API cache cleared');
    } catch (e) {
      print('Error clearing cache: $e');
    }
  }

  // Generic retry mechanism for HTTP requests
  Future<http.Response> _requestWithRetry(
    Future<http.Response> Function() request,
    {int maxAttempts = maxRetries}
  ) async {
    Exception? lastException;
    
    for (int attempt = 1; attempt <= maxAttempts; attempt++) {
      try {
        final response = await request();
        return response;
      } catch (e) {
        lastException = e is Exception ? e : Exception(e.toString());
        
        if (attempt == maxAttempts) {
          throw lastException;
        }
        
        // Wait before retry with exponential backoff
        await Future.delayed(retryDelay * attempt);
      }
    }
    
    throw lastException ?? Exception('Unknown error in retry mechanism');
  }

  // Codeforces: user.info + user.status to estimate solved problems
  Future<CompetitiveProfile?> fetchCodeforcesProfile(String handle) async {
    final cacheKey = 'codeforces_$handle';
    print('[API] Fetching Codeforces profile for: $handle');
    
    // Check cache first
    final cached = await _loadCachedProfile(cacheKey);
    if (cached != null) {
      print('[API] ✓ Using cached Codeforces data for: $handle');
      return cached;
    }
    
    print('[API] → Fetching fresh Codeforces data from API for: $handle');
    final client = _createClient();
    try {
      // Fetch user info with retry mechanism
      final infoRes = await _requestWithRetry(() => client.get(
        Uri.parse('https://codeforces.com/api/user.info?handles=$handle'),
      ).timeout(const Duration(seconds: 10)));

      if (infoRes.statusCode != 200) {
        throw Exception('HTTP ${infoRes.statusCode}: Failed to fetch Codeforces user info');
      }

      final infoJson = jsonDecode(infoRes.body);
      if (infoJson['status'] != 'OK') {
        final comment = infoJson['comment'] ?? 'Unknown error';
        throw Exception('Codeforces API error: $comment');
      }

      final userObj = (infoJson['result'] as List).first;
      int? rating = userObj['rating'];
      int? maxRating = userObj['maxRating'];
      final profileUrl = 'https://codeforces.com/profile/$handle';

      // Fetch submissions to count unique accepted problems with retry
  int solved = 0;
      try {
        final statusRes = await _requestWithRetry(() => client.get(
          Uri.parse('https://codeforces.com/api/user.status?handle=$handle'),
        ).timeout(const Duration(seconds: 15)));

        if (statusRes.statusCode == 200) {
          final statusJson = jsonDecode(statusRes.body);
          if (statusJson['status'] == 'OK') {
            final submissions = statusJson['result'] as List;
            final Set<String> solvedSet = {};
            for (final s in submissions) {
              if (s['verdict'] == 'OK' && s['problem'] != null) {
                final p = s['problem'];
                final id = '${p['contestId'] ?? ''}-${p['index'] ?? ''}';
                solvedSet.add(id);
              }
            }
            solved = solvedSet.length;
          }
        }
      } catch (e) {
        // If submissions fetch fails, continue with just user info
        print('Warning: Could not fetch Codeforces submissions for $handle: $e');
      }

      final profile = CompetitiveProfile(
        platform: 'codeforces',
        username: handle,
        solved: solved,
        rating: rating,
        maxRating: maxRating,
        profileUrl: profileUrl,
        raw: {'info': userObj},
      );
      
      await _saveCachedProfile(cacheKey, profile);
      return profile;
    } catch (e) {
      print('Error fetching Codeforces profile for $handle: $e');
      return null;
    } finally {
      client.close();
    }
  }

  // LeetCode: Use CompeteAPI for comprehensive data including rating
  Future<CompetitiveProfile?> fetchLeetCodeProfile(String username) async {
    final cacheKey = 'leetcode_$username';
    print('[API] Fetching LeetCode profile for: $username');
    
    // Check cache first
    final cached = await _loadCachedProfile(cacheKey);
    if (cached != null) {
      print('[API] ✓ Using cached LeetCode data for: $username');
      return cached;
    }
    
    print('[API] → Fetching fresh LeetCode data from API for: $username');
    final client = _createClient();
    try {
      final url = Uri.parse('https://competeapi.vercel.app/user/leetcode/$username');
      final res = await _requestWithRetry(() => 
        client.get(url).timeout(const Duration(seconds: 12))
      );
      
      if (res.statusCode != 200) {
        throw Exception('HTTP ${res.statusCode}: Failed to fetch LeetCode profile');
      }
      
      if (res.body.isEmpty) {
        throw Exception('Empty response from LeetCode API');
      }
      
      final data = jsonDecode(res.body);
      
      // Check for API error responses
      if (data is Map && data.containsKey('error')) {
        throw Exception('LeetCode API error: ${data['error']}');
      }

      int solved = 0;
      int? rating;
      int? globalRanking;
      int? streak;
      int? totalActiveDays;
      int? attendedContests;
      double? topPercentage;
      String? avatarUrl;
      
      // Parse new API response format
      if (data is Map<String, dynamic> && data.containsKey('data')) {
        final dataMap = data['data'] as Map<String, dynamic>;
        
        // Get user info
        if (dataMap.containsKey('matchedUser')) {
          final user = dataMap['matchedUser'] as Map<String, dynamic>;
          
          // Get avatar
          if (user.containsKey('profile')) {
            final profile = user['profile'] as Map<String, dynamic>;
            avatarUrl = profile['userAvatar'] as String?;
          }
          
          // Get problems solved from submitStats
          if (user.containsKey('submitStats')) {
            final submitStats = user['submitStats'] as Map<String, dynamic>;
            final acArr = submitStats['acSubmissionNum'] as List?;
            if (acArr != null && acArr.isNotEmpty) {
              final all = acArr.firstWhere(
                (e) => e['difficulty'] == 'All',
                orElse: () => null,
              );
              if (all != null) {
                solved = all['count'] as int? ?? 0;
              }
            }
          }
          
          // Get calendar stats
          if (user.containsKey('userCalendar')) {
            final calendar = user['userCalendar'] as Map<String, dynamic>;
            streak = calendar['streak'] as int?;
            totalActiveDays = calendar['totalActiveDays'] as int?;
          }
        }
        
        // Get contest ranking and rating
        if (dataMap.containsKey('userContestRanking')) {
          final contestRanking = dataMap['userContestRanking'] as Map<String, dynamic>;
          final ratingValue = contestRanking['rating'];
          if (ratingValue is num) {
            rating = ratingValue.round();
          }
          globalRanking = contestRanking['globalRanking'] as int?;
          attendedContests = contestRanking['attendedContestsCount'] as int?;
          final topPerc = contestRanking['topPercentage'];
          if (topPerc is num) {
            topPercentage = topPerc.toDouble();
          }
        }
      }

      final profile = CompetitiveProfile(
        platform: 'leetcode',
        username: username,
        solved: solved,
        rating: rating,
        maxRating: null, // LeetCode doesn't have historical max rating in this API
        profileUrl: 'https://leetcode.com/u/$username/',
        raw: data is Map<String, dynamic> ? {
          ...data,
          'streak': streak,
          'totalActiveDays': totalActiveDays,
          'globalRanking': globalRanking,
          'attendedContests': attendedContests,
          'topPercentage': topPercentage,
          'avatarUrl': avatarUrl,
        } : {'raw': data},
      );
      
      await _saveCachedProfile(cacheKey, profile);
      return profile;
    } catch (e) {
      print('Error fetching LeetCode profile for $username: $e');
      return null;
    } finally {
      client.close();
    }
  }

  // CodeChef (public Vercel mirror): https://codechefapi.vercel.app/handle/{username}
  // This avoids OAuth and provides basic stats. Parsing is tolerant to field variations.
  Future<CompetitiveProfile?> fetchCodeChefProfileVercel(String username) async {
    final cacheKey = 'codechef_$username';
    
    // Check cache first
    final cached = await _loadCachedProfile(cacheKey);
    if (cached != null) return cached;
    
    final client = _createClient();
    try {
      final url = Uri.parse('https://codechefapi.vercel.app/handle/$username');
      final res = await _requestWithRetry(() =>
        client.get(url).timeout(const Duration(seconds: 12))
      );

      if (res.statusCode != 200) {
        throw Exception('HTTP ${res.statusCode}: Failed to fetch CodeChef profile');
      }
      if (res.body.isEmpty) {
        throw Exception('Empty response from CodeChef API');
      }

      final dynamic json = jsonDecode(res.body);
      Map<String, dynamic>? data;
      if (json is Map<String, dynamic>) {
        // Some mirrors wrap in {"result": {...}}
        if (json.containsKey('result') && json['result'] is Map<String, dynamic>) {
          data = Map<String, dynamic>.from(json['result']);
        } else {
          data = json;
        }
      }

      int solved = 0;
      int? rating;
      int? maxRating;
      String profileUrl = 'https://www.codechef.com/users/$username';

      if (data != null) {
  // Common keys observed: numberOfProblemsSolved (preferred), solved, fullySolved, problemsSolved, totalSolved
  final solvedRaw = data['numberOfProblemsSolved'] ?? data['solved'] ?? data['fullySolved'] ?? data['problemsSolved'] ?? data['totalSolved'];
        if (solvedRaw is int) {
          solved = solvedRaw;
        } else if (solvedRaw != null) {
          solved = int.tryParse('$solvedRaw') ?? 0;
        }

        final ratingRaw = data['currentRating'] ?? data['rating'];
        if (ratingRaw is int) {
          rating = ratingRaw;
        } else if (ratingRaw is num) {
          rating = ratingRaw.round();
        } else if (ratingRaw != null) {
          rating = int.tryParse('$ratingRaw');
        }

        final maxRaw = data['highestRating'] ?? data['maxRating'];
        if (maxRaw is int) {
          maxRating = maxRaw;
        } else if (maxRaw is num) {
          maxRating = maxRaw.round();
        } else if (maxRaw != null) {
          maxRating = int.tryParse('$maxRaw');
        }

        // Prefer canonical profile URL if provided
        if (data['profileUrl'] is String && (data['profileUrl'] as String).isNotEmpty) {
          profileUrl = data['profileUrl'] as String;
        }
      }

      final profile = CompetitiveProfile(
        platform: 'codechef',
        username: username,
        solved: solved,
        rating: rating,
        maxRating: maxRating,
        profileUrl: profileUrl,
        raw: data ?? (json is Map<String, dynamic> ? json : {'raw': json}),
      );
      
      await _saveCachedProfile(cacheKey, profile);
      return profile;
    } catch (e) {
      print('Error fetching CodeChef profile (vercel) for $username: $e');
      return null;
    } finally {
      client.close();
    }
  }

  // CodeChef: requires client credentials - best-effort implementation
  // Provide clientId and clientSecret which you must keep secret (do NOT commit).
  Future<CompetitiveProfile?> fetchCodeChefProfile(
    String username, {
    required String clientId,
    required String clientSecret,
  }) async {
    final client = _createClient();
    try {
      // obtain token
      final tokenRes = await client.post(
        Uri.parse('https://api.codechef.com/oauth/token'),
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: {
          'grant_type': 'client_credentials',
          'client_id': clientId,
          'client_secret': clientSecret,
        },
      ).timeout(const Duration(seconds: 10));

      final tokenJson = jsonDecode(tokenRes.body);
      final access = tokenJson?['result']?['data']?['access_token'] ??
          tokenJson?['access_token'];
      if (access == null) return null;

      final userRes = await client.get(
        Uri.parse('https://api.codechef.com/users/$username'),
        headers: {'Authorization': 'Bearer $access'},
      ).timeout(const Duration(seconds: 10));

      final userJson = jsonDecode(userRes.body);
      final data = userJson?['result']?['data'];
      if (data == null) return null;

      final rating = data['rating'] as int?;
      final practiceSolved = (data['practiceProblemsSolved'] is int)
          ? data['practiceProblemsSolved'] as int
          : int.tryParse('${data['practiceProblemsSolved']}') ?? 0;

      return CompetitiveProfile(
        platform: 'codechef',
        username: username,
        solved: practiceSolved,
        rating: rating,
        maxRating: null,
        profileUrl: 'https://www.codechef.com/users/$username',
        raw: data is Map ? Map<String, dynamic>.from(data) : {'raw': data},
      );
    } catch (_) {
      return null;
    } finally {
      client.close();
    }
  }

  // GeeksforGeeks: Use provided REST endpoint as requested
  Future<CompetitiveProfile?> fetchGeeksForGeeksProfile(String username) async {
    final cacheKey = 'geeksforgeeks_$username';
    
    // Check cache first
    final cached = await _loadCachedProfile(cacheKey);
    if (cached != null) return cached;
    
    final client = _createClient();
    try {
      final url = Uri.parse('https://geeks-for-geeks-api.vercel.app/$username');
      final res = await _requestWithRetry(() => 
        client.get(url).timeout(const Duration(seconds: 12))
      );
      
      if (res.statusCode != 200) {
        throw Exception('HTTP ${res.statusCode}: Failed to fetch GeeksforGeeks profile');
      }
      
      if (res.body.isEmpty) {
        throw Exception('Empty response from GeeksforGeeks API');
      }
      
      final data = jsonDecode(res.body);
      
      // Check for API error responses
      if (data is Map && data.containsKey('error')) {
        throw Exception('GeeksforGeeks API error: ${data['error']}');
      }

      int solved = 0;
      int? codingScore;
      int? currentStreak;
      int? maxStreak;
      int? instituteRank;
      
      // Handle new API response format
      if (data is Map<String, dynamic>) {
        // New format: data has 'info' and 'solvedStats' keys
        if (data.containsKey('info')) {
          final info = data['info'] as Map<String, dynamic>;
          solved = info['totalProblemsSolved'] as int? ?? 0;
          codingScore = info['codingScore'] as int?;
          currentStreak = info['currentStreak'] as int?;
          maxStreak = info['maxStreak'] as int?;
          instituteRank = info['instituteRank'] as int?;
        }
        
        // Fallback: try to get from top level
        if (solved == 0) {
          final s = data['solved'] ?? data['totalSolved'] ?? data['problemsSolved'] ?? data['totalProblemsSolved'];
          if (s is int) {
            solved = s;
          } else if (s != null) {
            solved = int.tryParse('$s') ?? 0;
          }
        }
      }

      final profile = CompetitiveProfile(
        platform: 'geeksforgeeks',
        username: username,
        solved: solved,
        rating: codingScore, // Use coding score as rating
        maxRating: maxStreak, // Use max streak as max rating
        profileUrl: 'https://auth.geeksforgeeks.org/user/$username/',
        raw: data is Map<String, dynamic> ? {
          ...data,
          'currentStreak': currentStreak,
          'instituteRank': instituteRank,
        } : {'raw': data},
      );
      
      await _saveCachedProfile(cacheKey, profile);
      return profile;
    } catch (e) {
      print('Error fetching GeeksforGeeks profile for $username: $e');
      return null;
    } finally {
      client.close();
    }
  }

  // Add method to check service health
  Future<bool> checkServiceHealth() async {
    final client = _createClient();
    try {
      // Test with a simple known endpoint
      await _requestWithRetry(() => client.get(
        Uri.parse('https://httpbin.org/status/200')
      ).timeout(const Duration(seconds: 5)));
      return true;
    } catch (e) {
      print('Service health check failed: $e');
      return false;
    } finally {
      client.close();
    }
  }
}