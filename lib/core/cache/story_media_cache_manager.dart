import 'package:flutter_cache_manager/flutter_cache_manager.dart';

/// Custom cache manager for story media with 24-hour persistence
class StoryMediaCacheManager extends CacheManager {
  static const key = 'story_media_cache';

  static StoryMediaCacheManager? _instance;

  factory StoryMediaCacheManager() {
    _instance ??= StoryMediaCacheManager._();
    return _instance!;
  }

  StoryMediaCacheManager._()
    : super(
        Config(
          key,
          stalePeriod: const Duration(hours: 24),
          maxNrOfCacheObjects: 200,
          repo: JsonCacheInfoRepository(databaseName: key),
          fileSystem: IOFileSystem(key),
          fileService: HttpFileService(),
        ),
      );

  Future<void> clearCache() async {
    await emptyCache();
  }
}
