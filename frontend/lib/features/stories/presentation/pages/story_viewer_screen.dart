import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../domain/entities/story_entity.dart';
import '../../../../core/presentation/widgets/skeleton_loader.dart';
import '../bloc/stories_bloc.dart';
import '../bloc/stories_event.dart';
import '../bloc/stories_state.dart';
import '../widgets/story_progress_bar.dart';
import '../widgets/story_content_card.dart';

class StoryViewerScreen extends StatefulWidget {
  final String? initialStoryId;

  const StoryViewerScreen({
    super.key,
    this.initialStoryId,
  });

  @override
  State<StoryViewerScreen> createState() => _StoryViewerScreenState();
}

class _StoryViewerScreenState extends State<StoryViewerScreen> with SingleTickerProviderStateMixin {
  late StoriesBloc _storiesBloc;
  int _currentStoryIndex = 0;
  
  late AnimationController _progressController;
  bool _isPaused = false;
  double _currentProgress = 0.0;

  @override
  void initState() {
    super.initState();
    _storiesBloc = getIt<StoriesBloc>()..add(StoriesLoadRequested());
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5), // Default duration for image/text
    );
    _progressController.addListener(() {
      setState(() {
        _currentProgress = _progressController.value;
      });
    });
    _progressController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _onNextStory();
      }
    });
  }

  @override
  void dispose() {
    _progressController.dispose();
    super.dispose();
  }

  void _startProgress() {
    _progressController.forward(from: 0.0);
  }

  void _onNextStory() {
    final state = _storiesBloc.state;
    if (state is StoriesLoadSuccess) {
      if (_currentStoryIndex < state.stories.length - 1) {
        setState(() {
          _currentStoryIndex++;
          _currentProgress = 0.0;
        });
        final story = state.stories[_currentStoryIndex];
        _storiesBloc.add(StoryViewed(story.id));
        _progressController.duration = const Duration(seconds: 5);
        _startProgress();
      } else {
        context.pop(); // Close at the end
      }
    }
  }

  void _onPrevStory() {
    if (_currentStoryIndex > 0) {
      setState(() {
        _currentStoryIndex--;
        _currentProgress = 0.0;
      });
      _progressController.duration = const Duration(seconds: 5);
      _startProgress();
    }
  }

  void _pauseStory() {
    setState(() => _isPaused = true);
    _progressController.stop();
  }

  void _resumeStory() {
    setState(() => _isPaused = false);
    _progressController.forward();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _storiesBloc,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: BlocConsumer<StoriesBloc, StoriesState>(
          listener: (context, state) {
            if (state is StoriesLoadSuccess && state.stories.isNotEmpty) {
              if (widget.initialStoryId != null) {
                final index = state.stories.indexWhere((s) => s.id == widget.initialStoryId);
                if (index != -1) {
                  setState(() {
                    _currentStoryIndex = index;
                  });
                }
              }
              _startProgress();
              _storiesBloc.add(StoryViewed(state.stories[_currentStoryIndex].id));
            }
          },
          builder: (context, state) {
            if (state is StoriesLoadInProgress || state is StoriesInitial) {
              return SkeletonLoader(
                child: Container(
                  color: Colors.white,
                  width: double.infinity,
                  height: double.infinity,
                ),
              );
            }
            if (state is StoriesLoadFailure || (state is StoriesLoadSuccess && state.stories.isEmpty)) {
              return const Center(child: Text('No active stories found.', style: TextStyle(color: Colors.white)));
            }

            final stories = (state as StoriesLoadSuccess).stories;
            final currentStory = stories[_currentStoryIndex];

            return GestureDetector(
              onVerticalDragUpdate: (details) {
                if (details.primaryDelta! > 10) context.pop(); // Swipe down to close
              },
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Fullscreen Content Card
                  StoryContentCard(
                    story: currentStory,
                    isCurrent: true,
                    isPaused: _isPaused,
                    onVideoDurationLoaded: () {
                      // Adjust duration dynamically for video segments if supported
                    },
                  ),

                  // Tap areas
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.translucent,
                          onTap: _onPrevStory,
                          onLongPress: _pauseStory,
                          onLongPressUp: _resumeStory,
                          child: const SizedBox.expand(),
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.translucent,
                          onTap: _onNextStory,
                          onLongPress: _pauseStory,
                          onLongPressUp: _resumeStory,
                          child: const SizedBox.expand(),
                        ),
                      ),
                    ],
                  ),

                  // Top bars, details, progress indicator
                  Positioned(
                    top: MediaQuery.of(context).padding.top + 10,
                    left: 0,
                    right: 0,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        StoryProgressBar(
                          segmentProgresses: List.generate(stories.length, (index) => index == _currentStoryIndex ? _currentProgress : 0.0),
                          currentIndex: _currentStoryIndex,
                        ),
                        _buildBusinessHeader(context, currentStory),
                      ],
                    ),
                  ),

                  // CTA / View Offer button at bottom
                  if (currentStory.ctaLabel != null)
                    Positioned(
                      bottom: 4.h,
                      left: 10.w,
                      right: 10.w,
                      child: _buildCtaButton(context, currentStory),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildBusinessHeader(BuildContext context, StoryEntity story) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w),
      child: Row(
        children: [
          Hero(
            tag: 'story_logo_${story.businessId}',
            child: CircleAvatar(
              radius: 18,
              backgroundImage: CachedNetworkImageProvider(story.businessLogoUrl),
            ),
          ),
          SizedBox(width: 3.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                story.businessName,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
              ),
              const Text('1h ago', style: TextStyle(color: Colors.white70, fontSize: 11)),
            ],
          ),
          const Spacer(),
          IconButton(
            icon: Icon(story.isLiked ? Icons.favorite : Icons.favorite_border, color: story.isLiked ? Colors.red : Colors.white),
            onPressed: () => _storiesBloc.add(StoryLiked(story.id)),
          ),
          IconButton(
            icon: const Icon(Icons.close, color: Colors.white),
            onPressed: () => context.pop(),
          ),
        ],
      ),
    );
  }

  Widget _buildCtaButton(BuildContext context, StoryEntity story) {
    return SizedBox(
      height: 5.5.h,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white.withValues(alpha: 0.85),
          foregroundColor: Colors.black,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
        onPressed: () {
          context.pop(); // Close viewer
          context.push(story.ctaUrl ?? '/offer-detail');
        },
        child: Text(
          story.ctaLabel!,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
