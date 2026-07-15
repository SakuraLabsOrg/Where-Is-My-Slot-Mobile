import '../../domain/entities/comment_entity.dart';

class CommentModel extends CommentEntity {
  const CommentModel({
    required super.id,
    required super.postId,
    required super.userId,
    required super.text,
    required super.createdAt,
    super.userName,
    super.userLogo,
  });

  factory CommentModel.fromJson(Map<String, dynamic> json) {
    final userJson = json['user'] as Map<String, dynamic>?;
    final fName = userJson?['firstName']?.toString() ?? '';
    final lName = userJson?['lastName']?.toString() ?? '';
    final uName = userJson?['username']?.toString() ?? '';
    final displayName = fName.isNotEmpty 
        ? '$fName $lName' 
        : (uName.isNotEmpty ? uName : 'User');
    final avatar = userJson?['logo']?.toString() ?? userJson?['avatar']?.toString();

    return CommentModel(
      id: json['id']?.toString() ?? '',
      postId: json['postId']?.toString() ?? '',
      userId: json['userId']?.toString() ?? '',
      text: json['text']?.toString() ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
      userName: displayName.isNotEmpty ? displayName : 'User',
      userLogo: avatar,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'postId': postId,
        'userId': userId,
        'text': text,
        'createdAt': createdAt.toIso8601String(),
        'userName': userName,
        'userLogo': userLogo,
      };
}
