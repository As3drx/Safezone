import 'package:flutter/material.dart';
//import '../l10n/app_localizations.dart';
import '../models/community_models.dart';
import '../services/auth_service.dart';
import '../services/community_service.dart';

class PostCard extends StatefulWidget {
  final PostModel post;
  final Function onCommentAdded;

  const PostCard({super.key, required this.post, required this.onCommentAdded});

  @override
  State<PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<PostCard> {
  bool _showComments = false;
  final _commentCtrl = TextEditingController();
  bool _isSendingComment = false;

  // --- LOGIC FUNCTIONS ---

  void _likePost() async {
    final currentUser = AuthService.instance.currentUser;
    if (currentUser == null) return;

    try {
      final newLikesCount = await CommunityService.instance.togglePostLike(
        postId: widget.post.id,
        userId: currentUser.id,
      );
      setState(() {
        widget.post.likes_count = newLikesCount;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  void _reportPost() async {
    final currentUser = AuthService.instance.currentUser;
    if (currentUser == null) return;
    try {
      await CommunityService.instance.reportPost(
        postId: widget.post.id,
        userId: currentUser.id,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Post reported successfully!')));
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  void _reportComment(int commentId) async {
    final currentUser = AuthService.instance.currentUser;
    if (currentUser == null) return;
    try {
      await CommunityService.instance.reportComment(
        commentId: commentId,
        userId: currentUser.id,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Comment reported successfully!')));
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _sendComment() async {
    if (_commentCtrl.text.trim().isEmpty) return;
    if (_commentCtrl.text.length > 150) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Comment is too long! Max 150 characters.')),
      );
      return;
    }

    setState(() => _isSendingComment = true);

    try {
      final currentUser = AuthService.instance.currentUser;
      await CommunityService.instance.createComment(
        postId: widget.post.id,
        text: _commentCtrl.text.trim(),
        username: currentUser?.username ?? 'Anonymous',
      );
      _commentCtrl.clear();
      widget.onCommentAdded();
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: ${e.message}')));
    } finally {
      if (mounted) setState(() => _isSendingComment = false);
    }
  }

  // --- UI & BUILD METHOD ---

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 1,
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: theme.colorScheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: theme.colorScheme.primaryContainer,
                  child: Text(
                    widget.post.username.isNotEmpty
                        ? widget.post.username[0].toUpperCase()
                        : 'A',
                    style: TextStyle(
                        color: theme.colorScheme.onPrimaryContainer,
                        fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.post.username,
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      if (widget.post.location != null &&
                          widget.post.location!.isNotEmpty)
                        Text(widget.post.location!,
                            style: TextStyle(
                                color: theme.colorScheme.onSurfaceVariant,
                                fontSize: 12)),
                    ],
                  ),
                ),
                Chip(
                  label: Text(
                    widget.post.category,
                    style: TextStyle(
                        color: _catColor(widget.post.category),
                        fontWeight: FontWeight.bold,
                        fontSize: 12),
                  ),
                  backgroundColor:
                      _catColor(widget.post.category).withOpacity(0.1),
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  side: BorderSide.none,
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Post Text
            Text(widget.post.text,
                style: const TextStyle(fontSize: 15, height: 1.5)),
            const SizedBox(height: 16),
            // Actions
            Row(
              children: [
                _buildActionButton(
                    context: context,
                    icon: Icons.thumb_up_outlined,
                    label: widget.post.likes_count.toString(),
                    onTap: _likePost),
                const SizedBox(width: 20),
                _buildActionButton(
                    context: context,
                    icon: Icons.comment_outlined,
                    label: widget.post.comments_count.toString(),
                    onTap: () =>
                        setState(() => _showComments = !_showComments)),
                const SizedBox(width: 20),
                _buildActionButton(
                    context: context,
                    icon: Icons.flag_outlined,
                    label: "Flag",
                    onTap: _reportPost),
                const Spacer(),
                Text(_fmt(widget.post.timestamp),
                    style: TextStyle(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontSize: 12)),
              ],
            ),
            // Comments Section
            if (_showComments)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Column(
                  children: [
                    const Divider(height: 20),
                    if (widget.post.comments.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16.0),
                        child: Text('No comments yet.',
                            style: TextStyle(
                                color: theme.colorScheme.onSurfaceVariant)),
                      ),
                    ...widget.post.comments.map((comment) => ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            radius: 15,
                            backgroundColor: theme.colorScheme.surfaceContainer,
                            child: Text(comment.username.isNotEmpty
                                ? comment.username[0].toUpperCase()
                                : 'A'),
                          ),
                          title: Text(comment.username,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 14)),
                          subtitle: Text(comment.text,
                              style: const TextStyle(fontSize: 14)),
                          trailing: IconButton(
                            icon: const Icon(Icons.flag_outlined, size: 18),
                            onPressed: () => _reportComment(comment.id),
                            tooltip: 'Report Comment',
                          ),
                        )),
                    // Add new comment field
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _commentCtrl,
                            maxLength: 150,
                            decoration: const InputDecoration(
                              hintText: 'Add a comment...',
                              counterText: "",
                              isDense: true,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: _isSendingComment
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child:
                                      CircularProgressIndicator(strokeWidth: 2))
                              : const Icon(Icons.send),
                          onPressed: _isSendingComment ? null : _sendComment,
                        ),
                      ],
                    ),
                  ],
                ),
              )
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(
      {required BuildContext context,
      required IconData icon,
      required String label,
      required VoidCallback onTap}) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 2.0),
        child: Row(
          children: [
            Icon(icon, size: 20, color: theme.colorScheme.onSurfaceVariant),
            const SizedBox(width: 6),
            Text(label,
                style: TextStyle(
                    color: theme.colorScheme.onSurface,
                    fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }

  String _fmt(DateTime d) {
    final now = DateTime.now();
    final difference = now.difference(d);
    if (difference.inDays > 0) {
      return '${d.month}/${d.day}/${d.year}';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }

  Color _catColor(String c) {
    switch (c) {
      case 'warning':
        return Colors.red.shade700;
      case 'help':
        return Colors.orange.shade700;
      case 'general':
        return Colors.blueGrey.shade500;
      default:
        return Colors.grey.shade600;
    }
  }
}
