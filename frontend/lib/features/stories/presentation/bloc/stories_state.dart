import 'package:equatable/equatable.dart';
import '../../domain/entities/story_entity.dart';

abstract class StoriesState extends Equatable {
  const StoriesState();

  @override
  List<Object?> get props => [];
}

class StoriesInitial extends StoriesState {}

class StoriesLoadInProgress extends StoriesState {}

class StoriesLoadSuccess extends StoriesState {
  final List<StoryEntity> stories;
  const StoriesLoadSuccess(this.stories);

  @override
  List<Object?> get props => [stories];
}

class StoriesLoadFailure extends StoriesState {
  final String errorMessage;
  const StoriesLoadFailure(this.errorMessage);

  @override
  List<Object?> get props => [errorMessage];
}
