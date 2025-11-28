# Caching Implementation

## Overview
The CodeRadar app now implements comprehensive caching to improve performance, reduce API calls, and provide offline functionality.

## Features

### 1. Contest Caching
- **Cache Duration**: 30 minutes
- **Persistent Storage**: Yes (SharedPreferences)
- **Features**:
  - Automatic caching of contest data
  - Filters out past contests from cache
  - Returns stale cache on API errors
  - Force refresh capability
  - Manual cache clearing

### 2. News Caching
- **Cache Duration**: 1 hour
- **Persistent Storage**: Yes (SharedPreferences)
- **Features**:
  - Per-query caching (different cache for different search queries)
  - Memory cache + persistent storage
  - Returns stale cache on API errors
  - Force refresh capability
  - Manual cache clearing

### 3. Notification Preferences
- **Storage**: SharedPreferences
- **Cached Data**: User notification preferences (24h, 1h, 15min)

## Implementation Details

### Services

#### `ContestService`
```dart
// Cache is automatically used
final contests = await contestService.fetchUpcomingContests();

// Force refresh from server
final contests = await contestService.fetchUpcomingContests(forceRefresh: true);

// Clear cache
contestService.clearCache();
```

#### `NewsService`
```dart
// Cache is automatically used
final articles = await newsService.fetchTechNews();

// Force refresh from server
final articles = await newsService.fetchTechNews(forceRefresh: true);

// Clear cache
await newsService.clearCache();
```

#### `CacheManager`
```dart
// Get cache statistics
final stats = await cacheManager.getCacheStats();

// Get estimated cache size
final size = await cacheManager.getEstimatedCacheSize();

// Clear all cache
await cacheManager.clearAllCache();

// Check if cleanup needed
final needsCleanup = await cacheManager.needsCleanup();
```

### UI Features

#### Contest Screen
- **Refresh Button**: Force refresh from server (top right)
- **Menu**: Clear cache option
- **Pull to Refresh**: Uses cached data or refreshes if cache expired

#### News Screen
- **Refresh Button**: Force refresh from server (top right)
- **Menu**: Clear cache option
- **Pull to Refresh**: Uses cached data or refreshes if cache expired

#### Cache Management Screen
- View cache statistics
- See cache size
- Clear individual caches (contests, news)
- Clear all cache at once

## Cache Behavior

### On App Launch
1. Loads cached data from persistent storage
2. Displays cached data immediately (fast UI)
3. Checks if cache is still valid
4. If cache expired, fetches fresh data in background

### On Pull to Refresh
1. Uses cached data if valid
2. Shows loading indicator
3. Fetches fresh data if needed

### On Force Refresh
1. Ignores cache validity
2. Always fetches from server
3. Updates cache with new data
4. Shows confirmation message

### On Network Error
1. Returns cached data (even if stale)
2. Shows error message
3. User can retry or use cached data

## Benefits

1. **Performance**: Instant data loading from cache
2. **Reduced API Calls**: Saves bandwidth and API quota
3. **Offline Support**: Works with stale cache when offline
4. **User Experience**: Smooth, fast app experience
5. **Data Freshness**: Automatic cache expiration ensures fresh data

## Cache Keys

- `cached_contests`: Contest data
- `cache_time`: Contest cache timestamp
- `cached_news_<query>`: News articles per query
- `news_cache_time_<query>`: News cache timestamp per query
- `notify_24h`, `notify_1h`, `notify_15m`: Notification preferences

## Configuration

Cache durations can be adjusted in respective service files:

```dart
// ContestService
static const Duration _cacheTimeout = Duration(minutes: 30);

// NewsService
static const Duration _cacheTimeout = Duration(hours: 1);
```

## Testing Cache

1. **View cached data**: Open contests/news screen
2. **Check cache age**: Pull to refresh (shows age in logs)
3. **Force refresh**: Tap refresh button
4. **Test offline**: Turn off network, app still works with cache
5. **Clear cache**: Use menu option or Cache Management screen

## Future Enhancements

- [ ] Add cache size limits
- [ ] Implement LRU cache eviction
- [ ] Add cache compression
- [ ] Background cache refresh
- [ ] User-configurable cache duration
- [ ] Cache analytics/metrics
