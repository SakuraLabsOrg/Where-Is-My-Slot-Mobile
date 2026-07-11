import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import '../../domain/entities/story_entity.dart';
import '../../../../core/presentation/widgets/skeleton_loader.dart';

class StoryContentCard extends StatefulWidget {
  final StoryEntity story;
  final bool isCurrent;
  final bool isPaused;
  final VoidCallback onVideoDurationLoaded;

  const StoryContentCard({
    super.key,
    required this.story,
    required this.isCurrent,
    required this.isPaused,
    required this.onVideoDurationLoaded,
  });

  @override
  State<StoryContentCard> createState() => _StoryContentCardState();
}

class _StoryContentCardState extends State<StoryContentCard> {
  VideoPlayerController? _videoController;
  bool _isVideoInitialized = false;

  @override
  void initState() {
    super.initState();
    if (widget.story.mediaType == StoryMediaType.video) {
      _initVideo();
    }
  }

  void _initVideo() async {
    _videoController = VideoPlayerController.networkUrl(Uri.parse(widget.story.mediaUrl));
    try {
      await _videoController!.initialize();
      if (!mounted) return;
      setState(() {
        _isVideoInitialized = true;
      });
      widget.onVideoDurationLoaded();
      if (widget.isCurrent && !widget.isPaused) {
        _videoController!.play();
      }
    } catch (_) {
      // Handle video load errors gracefully in UI
    }
  }

  @override
  void didUpdateWidget(covariant StoryContentCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_videoController == null || !_isVideoInitialized) return;

    if (widget.isCurrent && !widget.isPaused) {
      _videoController!.play();
    } else {
      _videoController!.pause();
    }
  }

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    switch (widget.story.mediaType) {
      case StoryMediaType.video:
        return _isVideoInitialized
            ? AspectRatio(
                aspectRatio: _videoController!.value.aspectRatio,
                child: VideoPlayer(_videoController!),
              )
            : SkeletonLoader(
                child: Container(
                  color: Colors.white24,
                  width: double.infinity,
                  height: double.infinity,
                ),
              );

      case StoryMediaType.text:
        return Container(
          padding: EdgeInsets.symmetric(horizontal: 8.w),
          alignment: Alignment.center,
          color: const Color(0xFF1E1B4B),
          child: Text(
            widget.story.textContent ?? '',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18.sp,
              color: Colors.white,
              fontWeight: FontWeight.bold,
              height: 1.5,
            ),
          ),
        );

      case StoryMediaType.image:
      default:
        return CachedNetworkImage(
          imageUrl: widget.story.mediaUrl,
          fit: BoxFit.cover,
          width: double.infinity,
          height: double.infinity,
          placeholder: (context, url) => SkeletonLoader(
            child: Container(
              color: Colors.white24,
              width: double.infinity,
              height: double.infinity,
            ),
          ),
          errorWidget: (context, url, err) => Container(
            color: Colors.grey[900],
            child: const Icon(Icons.broken_image, color: Colors.white),
          ),
        );
    }
  }
}
