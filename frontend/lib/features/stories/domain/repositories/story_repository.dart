import '../../../../core/network/network_result.dart';
import '../entities/story_entity.dart';

abstract class StoryRepository {
  Future<NetworkResult<List<StoryEntity>>> getActiveStories();
  Future<NetworkResult<void>> viewStory(String storyId);
  Future<NetworkResult<void>> likeStory(String storyId);
  Future<NetworkResult<StoryEntity>> publishStory(StoryEntity story);
}
