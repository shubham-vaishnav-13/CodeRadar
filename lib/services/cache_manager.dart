import 'package:shared_preferences/shared_preferences.dart';

/// Central cache manager for the app
/// Provides utilities for managing cache across different services
class CacheManager {
  static final CacheManager _instance = CacheManager._internal();
  factory CacheManager() => _instance;
  CacheManager._internal();

  /// Get cache statistics
  Future<CacheStats> getCacheStats() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final keys = prefs.getKeys();
      
      int contestCacheCount = 0;
      int newsCacheCount = 0;
      int otherCacheCount = 0;
      
      for (final key in keys) {
        if (key.startsWith('cached_contests') || key.startsWith('cache_time')) {
          contestCacheCount++;
        } else if (key.startsWith('cached_news_') || key.startsWith('news_cache_time_')) {
          newsCacheCount++;
        } else if (key.startsWith('notify_') || key.contains('cache')) {
          otherCacheCount++;
        }
      }
      
      return CacheStats(
        totalKeys: keys.length,
        contestCacheKeys: contestCacheCount,
        newsCacheKeys: newsCacheCount,
        otherCacheKeys: otherCacheCount,
      );
    } catch (e) {
      return CacheStats(
        totalKeys: 0,
        contestCacheKeys: 0,
        newsCacheKeys: 0,
        otherCacheKeys: 0,
      );
    }
  }

  /// Clear all cache in the app
  Future<void> clearAllCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final keys = prefs.getKeys().toList();
      
      for (final key in keys) {
        // Clear all cache keys but preserve user preferences
        if (key.contains('cache') || 
            key.startsWith('cached_') ||
            key.startsWith('news_cache_') ||
            key == 'cache_time') {
          await prefs.remove(key);
        }
      }
      
      print('Cleared all cache (${keys.length} keys checked)');
    } catch (e) {
      print('Error clearing all cache: $e');
    }
  }

  /// Get estimated cache size (approximate)
  Future<String> getEstimatedCacheSize() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final keys = prefs.getKeys();
      int totalSize = 0;
      
      for (final key in keys) {
        final value = prefs.get(key);
        if (value is String) {
          totalSize += value.length;
        }
      }
      
      // Convert bytes to readable format
      if (totalSize < 1024) {
        return '$totalSize B';
      } else if (totalSize < 1024 * 1024) {
        return '${(totalSize / 1024).toStringAsFixed(2)} KB';
      } else {
        return '${(totalSize / (1024 * 1024)).toStringAsFixed(2)} MB';
      }
    } catch (e) {
      return 'Unknown';
    }
  }

  /// Check if cache needs cleanup (e.g., too many keys)
  Future<bool> needsCleanup() async {
    final stats = await getCacheStats();
    return stats.totalKeys > 50; // Arbitrary threshold
  }
}

class CacheStats {
  final int totalKeys;
  final int contestCacheKeys;
  final int newsCacheKeys;
  final int otherCacheKeys;

  CacheStats({
    required this.totalKeys,
    required this.contestCacheKeys,
    required this.newsCacheKeys,
    required this.otherCacheKeys,
  });

  @override
  String toString() {
    return 'CacheStats(total: $totalKeys, contests: $contestCacheKeys, news: $newsCacheKeys, other: $otherCacheKeys)';
  }
}
