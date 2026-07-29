import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/presentation/widgets/auth_required_sheet.dart';
import '../../../../core/storage/secure_storage_service.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../posts/data/datasources/posts_remote_datasource.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../posts/domain/entities/post_entity.dart';

/// HeartButton handles micro-animated liking with Guest Auth check.
class HeartButton extends StatefulWidget {
  final PostEntity post;

  const HeartButton({
    super.key,
    required this.post,
  });

  @override
  State<HeartButton> createState() => _HeartButtonState();
}

class _HeartButtonState extends State<HeartButton>
    with SingleTickerProviderStateMixin {
  bool _isLiked = false;
  late int _likesCount;
  late AnimationController _animController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _isLiked = widget.post.isLiked;
    _likesCount = widget.post.likesCount;
    _checkLocalLikedState();

    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.3), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 1.3, end: 1.0), weight: 50),
    ]).animate(_animController);
  }

  Future<void> _checkLocalLikedState() async {
    final storage = getIt<SecureStorageService>();
    final likedIds = await storage.getLikedPostIds();
    if (likedIds.contains(widget.post.id) && mounted) {
      setState(() => _isLiked = true);
    }
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _onTap() async {
    final authState = context.read<AuthBloc>().state;
    if (authState is! AuthAuthenticated) {
      final isLoggedIn = await getIt<SecureStorageService>().isLoggedIn();
      if (!isLoggedIn) {
        if (mounted) {
          AuthRequiredSheet.show(
            context,
            title: 'Like this post',
            message: 'Sign in or create an account to like posts and support local businesses.',
          );
        }
        return;
      } else if (mounted) {
        context.read<AuthBloc>().add(AuthCheckStatusRequested());
      }
    }

    final wasLiked = _isLiked;
    _animController.forward(from: 0.0);
    setState(() {
      _isLiked = !_isLiked;
      _likesCount = (_likesCount + (_isLiked ? 1 : -1)).clamp(0, 999999);
    });

    final storage = getIt<SecureStorageService>();
    await storage.toggleLikedPostId(widget.post.id);

    final result = await getIt<PostsRemoteDataSource>().toggleLike(widget.post.id);
    if (!result.isSuccess) {
      setState(() {
        _isLiked = wasLiked;
        _likesCount += wasLiked ? 1 : -1;
      });
      await storage.toggleLikedPostId(widget.post.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return ScaleTransition(
      scale: _scaleAnimation,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: Icon(
              _isLiked ? CupertinoIcons.heart_fill : CupertinoIcons.heart,
              color: _isLiked ? Colors.redAccent : (isDark ? Colors.white70 : Colors.black87),
              size: 20,
            ),
            onPressed: _onTap,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
          const SizedBox(width: 4),
          Text(
            '$_likesCount',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: _isLiked ? Colors.redAccent : (isDark ? Colors.white60 : Colors.black54),
            ),
          ),
        ],
      ),
    );
  }
}
