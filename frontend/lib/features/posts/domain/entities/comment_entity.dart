import 'package:equatable/equatable.dart';

class CommentEntity extends Equatable {
  final String id;
  final String postId;
  final String userId;
  final String text;
  final DateTime createdAt;
  final String userName;
  final String? userLogo;

  const CommentEntity({
    required this.id,
    required this.postId,
    required this.userId,
    required this.text,
    required this.createdAt,
    this.userName = 'User',
    this.userLogo,
  });

  @override
  List<Object?> get props => [
        id,
        postId,
        userId,
        text,
        createdAt,
        userName,
        userLogo,
      ];
}
