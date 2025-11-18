import 'dart:convert';
import 'package:http/http.dart' as http;
import 'auth_service.dart';
import '../models/community_models.dart';

class CommunityService {
  CommunityService._();
  static final CommunityService instance = CommunityService._();

  // Same in the main
  static const String baseUrl = 'http://192.168.1.133/safezone/api';

  Future<List<PostModel>> getPosts() async {
    final url = Uri.parse('$baseUrl/posts_list.php');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);

      return data.map((postJson) => PostModel.fromJson(postJson)).toList();
    } else {
      throw ApiException('Failed to load posts');
    }
  }

  Future<void> createPost({
    required String text,
    required String category,
    String? username,
    String? location,
    int? appUserId, // MODIFICATION: Changed name to lowerCamelCase
  }) async {
    final url = Uri.parse('$baseUrl/posts_create.php');
    final response = await http.post(url, body: {
      'text': text,
      'category': category,
      'username': username ?? 'Anonymous',
      'location': location ?? '',
      // IMPORTANT: The key sent to PHP remains the same ('app_user_id')
      'app_user_id': appUserId?.toString() ?? '0',
    });
    //...

    final data = jsonDecode(response.body);
    if (data['ok'] != true) {
      throw ApiException(data['error'] ?? 'Failed to create post');
    }
  }

  Future<void> createComment({
    required int postId,
    required String text,
    String? username,
  }) async {
    final url = Uri.parse('$baseUrl/comments_create.php');
    final response = await http.post(url, body: {
      'post_id': postId.toString(),
      'text': text,
      'username': username ?? 'Anonymous',
    });

    final data = jsonDecode(response.body);
    if (data['ok'] != true) {
      throw ApiException(data['error'] ?? 'Failed to add comment');
    }
  }

  // Function to like/unlike a post
  Future<int> togglePostLike({
    required int postId,
    required int userId,
  }) async {
    final url = Uri.parse('$baseUrl/like_post.php');
    final response = await http.post(url, body: {
      'post_id': postId.toString(),
      'user_id': userId.toString(),
    });

    final data = jsonDecode(response.body);
    if (data['status'] == 'success') {
      return data['likes_count']; // Return the new likes count
    } else {
      throw ApiException(data['message'] ?? 'Failed to like post');
    }
  }

  // Function to report a post
  Future<void> reportPost({
    required int postId,
    required int userId,
  }) async {
    final url = Uri.parse('$baseUrl/report_post.php');
    final response = await http.post(url, body: {
      'post_id': postId.toString(),
      'user_id': userId.toString(),
    });

    final data = jsonDecode(response.body);
    if (data['status'] != 'success') {
      throw ApiException(data['message'] ?? 'Failed to report post');
    }
  }

  // Function to report a comment
  Future<void> reportComment({
    required int commentId,
    required int userId,
  }) async {
    final url = Uri.parse('$baseUrl/report_comment.php');
    final response = await http.post(url, body: {
      'comment_id': commentId.toString(),
      'user_id': userId.toString(),
    });
    final data = jsonDecode(response.body);
    if (data['status'] != 'success') {
      throw ApiException(data['message'] ?? 'Failed to report comment');
    }
  }
}
