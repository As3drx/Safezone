// This file now contains the data structures for Posts and Comments.

class CommentModel {
  final int id;
  final String username;
  final String text;
  final DateTime createdAt;

  CommentModel({
    required this.id,
    required this.username,
    required this.text,
    required this.createdAt,
  });

  factory CommentModel.fromJson(Map<String, dynamic> json) {
    return CommentModel(
      id: int.parse(json['id'].toString()),
      username: json['username'],
      text: json['text'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}

class PostModel {
  final int id;
  final String username;
  final String category;
  final String text;
  final String? location;
  final DateTime timestamp;
  List<CommentModel> comments;
  // These fields were added to hold the counts from the API.
  int likes_count;
  int comments_count;

  PostModel({
    required this.id,
    required this.username,
    required this.category,
    required this.text,
    required this.location,
    required this.timestamp,
    this.comments = const [],
    required this.likes_count,
    required this.comments_count,
  });

  factory PostModel.fromJson(Map<String, dynamic> json) {
    return PostModel(
      id: int.parse(json['id'].toString()),
      username: json['username'],
      category: json['category'],
      text: json['text'],
      location: json['location'],
      timestamp: DateTime.parse(json['created_at']),
      // Parse the new counts from the JSON response.
      likes_count: int.parse(json['likes_count'].toString()),
      comments_count: int.parse(json['comments_count'].toString()),
      // Parse the list of comments if it exists.
      comments: (json['comments'] as List<dynamic>?)
              ?.map((c) => CommentModel.fromJson(c))
              .toList() ??
          [],
    );
  }
}
