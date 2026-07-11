import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/story_repository.dart';
import 'stories_event.dart';
import 'stories_state.dart';

class StoriesBloc extends Bloc<StoriesEvent, StoriesState> {
  final StoryRepository _storyRepository;

  StoriesBloc(this._storyRepository) : super(StoriesInitial()) {
    on<StoriesLoadRequested>(_onStoriesLoadRequested);
    on<StoryViewed>(_onStoryViewed);
    on<StoryLiked>(_onStoryLiked);
    on<StoryPublished>(_onStoryPublished);
  }

  Future<void> _onStoriesLoadRequested(
    StoriesLoadRequested event,
    Emitter<StoriesState> emit,
  ) async {
    emit(StoriesLoadInProgress());
    final result = await _storyRepository.getActiveStories();
    if (result.isSuccess) {
      emit(StoriesLoadSuccess(result.dataOrThrow));
    } else {
      emit(StoriesLoadFailure(result.error?.message ?? 'Failed to load stories'));
    }
  }

  Future<void> _onStoryViewed(
    StoryViewed event,
    Emitter<StoriesState> emit,
  ) async {
    await _storyRepository.viewStory(event.storyId);
  }

  Future<void> _onStoryLiked(
    StoryLiked event,
    Emitter<StoriesState> emit,
  ) async {
    final currentState = state;
    if (currentState is StoriesLoadSuccess) {
      // Optimistic update
      final updatedStories = currentState.stories.map((s) {
        if (s.id == event.storyId) {
          return s.copyWith(
            isLiked: !s.isLiked,
            likesCount: s.isLiked ? s.likesCount - 1 : s.likesCount + 1,
          );
        }
        return s;
      }).toList();
      emit(StoriesLoadSuccess(updatedStories));
    }

    final result = await _storyRepository.likeStory(event.storyId);
    if (result.isFailure && currentState is StoriesLoadSuccess) {
      // Revert on failure
      emit(currentState);
    }
  }

  Future<void> _onStoryPublished(
    StoryPublished event,
    Emitter<StoriesState> emit,
  ) async {
    final currentState = state;
    emit(StoriesLoadInProgress());
    final result = await _storyRepository.publishStory(event.story);
    if (result.isSuccess) {
      if (currentState is StoriesLoadSuccess) {
        emit(StoriesLoadSuccess([...currentState.stories, result.dataOrThrow]));
      } else {
        add(StoriesLoadRequested());
      }
    } else {
      emit(StoriesLoadFailure(result.error?.message ?? 'Failed to publish story'));
    }
  }
}
