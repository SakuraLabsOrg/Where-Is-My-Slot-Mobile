import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../core/constants/app_images.dart';
import '../../../../core/presentation/widgets/app_snackbar.dart';
import '../../../../core/presentation/widgets/skeleton_loader.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../data/datasources/posts_remote_datasource.dart';
import '../../data/models/comment_model.dart';
import '../../domain/entities/post_entity.dart';

class CommentsScreen extends StatefulWidget {
  final String postId;
  final PostEntity? post;

  const CommentsScreen({
    super.key,
    required this.postId,
    this.post,
  });

  @override
  State<CommentsScreen> createState() => _CommentsScreenState();
}

class _CommentsScreenState extends State<CommentsScreen> {
  final TextEditingController _commentController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  List<CommentModel> _comments = [];
  bool _isLoading = false;
  bool _isSending = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadComments();
  }

  @override
  void dispose() {
    _commentController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  String _formatTimeAgo(DateTime dateTime) {
    final difference = DateTime.now().difference(dateTime);
    if (difference.inDays >= 30) {
      return '${(difference.inDays / 30).floor()}mo ago';
    } else if (difference.inDays >= 7) {
      return '${(difference.inDays / 7).floor()}w ago';
    } else if (difference.inDays >= 1) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours >= 1) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes >= 1) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }

  Future<void> _loadComments() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final result = await getIt<PostsRemoteDataSource>().getComments(widget.postId);
    if (result.isSuccess) {
      final Map<String, dynamic> data = result.dataOrThrow;
      final List? list;
      final rawData = data['data'];
      if (rawData is List) {
        list = rawData;
      } else if (rawData is Map && rawData['comments'] is List) {
        list = rawData['comments'] as List;
      } else if (data['comments'] is List) {
        list = data['comments'] as List;
      } else {
        list = null;
      }

      setState(() {
        _comments = list
                ?.whereType<Map<String, dynamic>>()
                .map((json) => CommentModel.fromJson(json))
                .toList() ??
            [];
        _isLoading = false;
      });

      // Scroll to bottom after load
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollController.hasClients) {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
      });
    } else {
      setState(() {
        _errorMessage = result.error?.message ?? 'Failed to load comments';
        _isLoading = false;
      });
    }
  }

  Future<void> _addComment() async {
    final text = _commentController.text.trim();
    if (text.isEmpty) return;

    final authState = context.read<AuthBloc>().state;
    if (authState is! AuthAuthenticated) {
      AppSnackBar.show(
        context,
        message: 'Log in to comment',
        type: SnackBarType.info,
      );
      context.push('/auth');
      return;
    }

    setState(() {
      _isSending = true;
    });

    final result = await getIt<PostsRemoteDataSource>().addComment(widget.postId, text);
    if (!mounted) return;
    if (result.isSuccess) {
      _commentController.clear();
      FocusScope.of(context).unfocus();
      await _loadComments();
    } else {
      AppSnackBar.show(
        context,
        message: result.error?.message ?? 'Failed to post comment',
        type: SnackBarType.error,
      );
    }
    setState(() {
      _isSending = false;
    });
  }

  Future<void> _deleteComment(String commentId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Comment'),
        content: const Text('Are you sure you want to delete this comment?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Colors.redAccent),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    final result = await getIt<PostsRemoteDataSource>().deleteComment(commentId);
    if (!mounted) return;
    if (result.isSuccess) {
      AppSnackBar.show(
        context,
        message: 'Comment deleted',
        type: SnackBarType.success,
      );
      _loadComments();
    } else {
      AppSnackBar.show(
        context,
        message: result.error?.message ?? 'Failed to delete comment',
        type: SnackBarType.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final authState = context.watch<AuthBloc>().state;
    final currentUserId = authState is AuthAuthenticated ? authState.user.account.id : null;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Comments'),
        centerTitle: true,
        backgroundColor: theme.colorScheme.surface,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: Column(
        children: [
          // 1. Post Context Header
          if (widget.post != null) _buildPostHeader(theme, isDark),

          // 2. Comments List
          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadComments,
              color: theme.colorScheme.primary,
              child: _isLoading && _comments.isEmpty
                  ? _buildLoadingSkeleton()
                  : _errorMessage != null
                      ? _buildErrorWidget(theme)
                      : _comments.isEmpty
                          ? _buildEmptyState(theme)
                          : ListView.separated(
                              controller: _scrollController,
                              padding: EdgeInsets.all(4.w),
                              itemCount: _comments.length,
                              separatorBuilder: (_, __) => SizedBox(height: 1.5.h),
                              itemBuilder: (context, index) {
                                final comment = _comments[index];
                                final isOwn = currentUserId != null && comment.userId == currentUserId;
                                return _buildCommentRow(context, comment, isOwn, theme);
                              },
                            ),
            ),
          ),

          // 3. Comment Input Bar
          _buildInputBar(theme, isDark),
        ],
      ),
    );
  }

  Widget _buildPostHeader(ThemeData theme, bool isDark) {
    final post = widget.post!;
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.grey[50],
        border: Border(
          bottom: BorderSide(
            color: theme.colorScheme.outline.withValues(alpha: 0.5),
            width: 1.0,
          ),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 4.5.w,
            backgroundImage: post.businessLogo != null && post.businessLogo!.isNotEmpty
                ? CachedNetworkImageProvider(post.businessLogo!)
                : const CachedNetworkImageProvider(AppImages.placeholderBusiness),
          ),
          SizedBox(width: 3.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      post.businessName,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13.5.sp,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    Text(
                      _formatTimeAgo(post.createdAt),
                      style: TextStyle(
                        fontSize: 11.5.sp,
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 0.5.h),
                Text(
                  post.text,
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.8),
                    height: 1.3,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCommentRow(BuildContext context, CommentModel comment, bool isOwn, ThemeData theme) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 4.5.w,
          backgroundImage: comment.userLogo != null && comment.userLogo!.isNotEmpty
              ? CachedNetworkImageProvider(comment.userLogo!)
              : const CachedNetworkImageProvider(AppImages.placeholderBusiness),
        ),
        SizedBox(width: 3.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    comment.userName,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13.sp,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  SizedBox(width: 2.w),
                  Text(
                    _formatTimeAgo(comment.createdAt),
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 0.5.h),
              Text(
                comment.text,
                style: TextStyle(
                  fontSize: 13.sp,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.85),
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
        if (isOwn)
          IconButton(
            icon: Icon(Icons.delete_outline_rounded, color: Colors.redAccent.withValues(alpha: 0.7), size: 16.sp),
            onPressed: () => _deleteComment(comment.id),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
      ],
    );
  }

  Widget _buildInputBar(ThemeData theme, bool isDark) {
    return Container(
      padding: EdgeInsets.only(
        left: 4.w,
        right: 4.w,
        top: 2.w,
        bottom: 2.w + MediaQuery.of(context).viewInsets.bottom,
      ),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          top: BorderSide(
            color: theme.colorScheme.outline.withValues(alpha: 0.5),
            width: 1.0,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF2C2C2C) : Colors.grey[100],
                borderRadius: BorderRadius.circular(24),
              ),
              child: TextField(
                controller: _commentController,
                style: TextStyle(fontSize: 13.5.sp, color: theme.colorScheme.onSurface),
                decoration: InputDecoration(
                  hintText: 'Add a comment...',
                  hintStyle: TextStyle(color: theme.colorScheme.onSurface.withValues(alpha: 0.4), fontSize: 13.5.sp),
                  contentPadding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.5.w),
                  border: InputBorder.none,
                ),
                maxLines: 3,
                minLines: 1,
              ),
            ),
          ),
          SizedBox(width: 2.w),
          _isSending
              ? SizedBox(
                  width: 6.w,
                  height: 6.w,
                  child: const CircularProgressIndicator(strokeWidth: 2),
                )
              : CircleAvatar(
                  radius: 5.w,
                  backgroundColor: theme.colorScheme.primary,
                  child: IconButton(
                    icon: const Icon(Icons.send_rounded, color: Colors.white, size: 16),
                    onPressed: _addComment,
                    padding: EdgeInsets.zero,
                  ),
                ),
        ],
      ),
    );
  }

  Widget _buildLoadingSkeleton() {
    return ListView.builder(
      padding: EdgeInsets.all(4.w),
      itemCount: 5,
      itemBuilder: (_, __) => Padding(
        padding: EdgeInsets.only(bottom: 2.h),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SkeletonLoader(
              child: Container(
                width: 9.w,
                height: 9.w,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
              ),
            ),
            SizedBox(width: 3.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SkeletonLoader(
                    child: Container(
                      width: 30.w,
                      height: 1.5.h,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 0.8.h),
                  SkeletonLoader(
                    child: Container(
                      width: double.infinity,
                      height: 1.2.h,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.chat_bubble_outline_rounded,
            size: 35.sp,
            color: theme.colorScheme.onSurface.withValues(alpha: 0.25),
          ),
          SizedBox(height: 1.5.h),
          Text(
            'No comments yet',
            style: TextStyle(
              fontSize: 14.5.sp,
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
            ),
          ),
          SizedBox(height: 0.5.h),
          Text(
            'Be the first to share your thoughts!',
            style: TextStyle(
              fontSize: 12.sp,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.35),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorWidget(ThemeData theme) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(6.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline_rounded, color: Colors.redAccent, size: 30.sp),
            SizedBox(height: 1.5.h),
            Text(
              _errorMessage ?? 'An error occurred',
              textAlign: TextAlign.center,
              style: TextStyle(color: theme.colorScheme.onSurface.withValues(alpha: 0.7), fontSize: 13.5.sp),
            ),
            SizedBox(height: 2.h),
            ElevatedButton(
              onPressed: _loadComments,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
