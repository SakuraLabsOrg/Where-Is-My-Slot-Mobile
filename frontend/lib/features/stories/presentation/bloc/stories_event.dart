import 'package:equatable/equatable.dart';
import '../../domain/entities/story_entity.dart';

abstract class StoriesEvent extends Equatable {
  const StoriesEvent();

  @override
  List<Object?> get props => [];
}

class StoriesLoadRequested extends StoriesEvent {}

class StoryViewed extends StoriesEvent {
  final String storyId;
  const StoryViewed(this.storyId);

  @override
  List<Object?> get props => [storyId];
}

class StoryLiked extends StoriesEvent {
  final String storyId;
  const StoryLiked(this.storyId);

  @override
  List<Object?> get props => [storyId];
}

class StoryPublished extends StoriesEvent {
  final StoryEntity story;
  const StoryPublished(this.story);

  @override
  List<Object?> get props => [story];
}
