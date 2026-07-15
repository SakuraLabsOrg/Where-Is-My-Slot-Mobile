import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_constants.dart';
import '../../../../core/network/network_result.dart';

/// Remote datasource for all post-related API calls.
class PostsRemoteDataSource {
  final ApiClient _apiClient;

  PostsRemoteDataSource(this._apiClient);

  /// GET /posts — no auth required
  Future<NetworkResult<Map<String, dynamic>>> getPosts() =>
      _apiClient.get<Map<String, dynamic>>(ApiConstants.posts);

  /// POST /posts — requires BUSINESS Bearer token
  Future<NetworkResult<Map<String, dynamic>>> createPost({
    required String text,
    String? image,
    List<String> tags = const [],
    String? location,
  }) =>
      _apiClient.post<Map<String, dynamic>>(
        ApiConstants.posts,
        data: {
          'text': text,
          if (image != null) 'image': image,
          if (tags.isNotEmpty) 'tags': tags,
          if (location != null) 'location': location,
        },
      );

  /// POST /posts/:id — update
  Future<NetworkResult<Map<String, dynamic>>> updatePost(
    String id, {
    String? text,
    String? image,
    List<String>? tags,
    String? location,
  }) {
    final body = <String, dynamic>{};
    if (text != null) body['text'] = text;
    if (image != null) body['image'] = image;
    if (tags != null) body['tags'] = tags;
    if (location != null) body['location'] = location;
    return _apiClient.post<Map<String, dynamic>>(
      ApiConstants.postById(id),
      data: body,
    );
  }

  /// DELETE /posts/:id
  Future<NetworkResult<Map<String, dynamic>>> deletePost(String id) =>
      _apiClient.delete<Map<String, dynamic>>(ApiConstants.postById(id));

  /// POST /posts/:id/like — toggle like
  Future<NetworkResult<Map<String, dynamic>>> toggleLike(String id) =>
      _apiClient.post<Map<String, dynamic>>(ApiConstants.postLike(id));

  /// POST /posts/:id/comments
  Future<NetworkResult<Map<String, dynamic>>> addComment(
          String id, String text) =>
      _apiClient.post<Map<String, dynamic>>(
        ApiConstants.postComments(id),
        data: {'text': text},
      );

  /// GET /posts/:id/comments — no auth required
  Future<NetworkResult<Map<String, dynamic>>> getComments(String id) =>
      _apiClient.get<Map<String, dynamic>>(ApiConstants.postComments(id));

  /// DELETE /posts/comments/:id
  Future<NetworkResult<Map<String, dynamic>>> deleteComment(String id) =>
      _apiClient.delete<Map<String, dynamic>>(ApiConstants.commentById(id));
}
