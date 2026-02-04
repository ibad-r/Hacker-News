import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:go_router/go_router.dart';
import '../models/items_model.dart';
import '../bloc/comments_provider.dart';

/// NEWS DETAIL SCREEN
/// Shows story details and nested comments
class NewsDetail extends StatefulWidget {
  final ItemModel item; // The story item to display

  const NewsDetail({super.key, required this.item});

  @override
  State<NewsDetail> createState() => _NewsDetailState();
}

class _NewsDetailState extends State<NewsDetail> {
  @override
  void initState() {
    super.initState();

    /// FETCH COMMENTS WHEN SCREEN OPENS
    /// This runs after the widget is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final commentsBloc = CommentsProvider.of(context);

      // Fetch the main story item
      commentsBloc.fetchItemWithComments(widget.item.id);

      // Fetch all top-level comments (kids of the story)
      if (widget.item.kids != null) {
        for (final kidId in widget.item.kids!) {
          commentsBloc.fetchItemWithComments(kidId);
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // Get comments BLoC to access the stream
    final commentsBloc = CommentsProvider.of(context);

    return Scaffold(
      /// APP BAR with back button and title
      appBar: AppBar(
        title: const Text(
            'Story Details',
                style: TextStyle(
                  color: Colors.white,
                  fontFamily: 'Arial',
                  fontWeight: FontWeight.bold,
                ),
        ),
        backgroundColor: Colors.deepOrange,
        // Optional: Add share button or other actions
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () {
              // TODO: Implement share functionality
              print('Share story: ${widget.item.title}');
            },
          ),
        ],
      ),

      body: Column(
        children: [
          /// ========================================
          /// STORY INFO SECTION (Top part)
          /// Shows title, author, score, and comments count
          /// ========================================
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// STORY TITLE
                Text(
                  widget.item.title ?? 'No title',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),

                /// AUTHOR AND SCORE ROW
                Row(
                  children: [
                    const Icon(Icons.person, size: 16),
                    const SizedBox(width: 4),
                    Text('by ${widget.item.by}'),
                    const SizedBox(width: 16),
                    const Icon(Icons.arrow_upward, size: 16, color: Colors.orange),
                    const SizedBox(width: 4),
                    Text('${widget.item.score ?? 0} points'),
                  ],
                ),
                const SizedBox(height: 8),

                /// TOTAL COMMENTS COUNT
                Row(
                  children: [
                    const Icon(Icons.comment, size: 16, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text('${widget.item.descendants ?? 0} comments'),
                  ],
                ),

                /// STORY URL (if exists)
                if (widget.item.url != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: ElevatedButton.icon(
                      onPressed: () {
                        // TODO: Open URL in browser
                        print('Open: ${widget.item.url}');
                      },
                      icon: const Icon(Icons.open_in_browser, size: 16),
                      label: const Text('Open Link'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),

          /// DIVIDER between story info and comments
          const Divider(),

          /// ========================================
          /// COMMENTS SECTION (Bottom part - scrollable)
          /// Shows all comments in a nested tree structure
          /// ========================================
          Expanded(
            child: StreamBuilder<Map<int, Future<ItemModel>>>(
              // Listen to comments stream from BLoC
              stream: commentsBloc.itemWithComments,
              builder: (context, snapshot) {
                /// LOADING STATE - No data yet
                if (!snapshot.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                // Get list of top-level comment IDs
                final topLevelComments = widget.item.kids ?? [];

                /// EMPTY STATE - No comments on this story
                if (topLevelComments.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.comment_outlined, size: 64, color: Colors.grey),
                        SizedBox(height: 16),
                        Text(
                          'No comments yet',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Be the first to comment!',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                /// SUCCESS STATE - Show comments list
                return ListView.builder(
                  padding: const EdgeInsets.all(8),
                  itemCount: topLevelComments.length,
                  itemBuilder: (context, index) {
                    final commentId = topLevelComments[index];

                    // Render each top-level comment
                    // (CommentTile will recursively render nested replies)
                    return CommentTile(
                      commentId: commentId,
                      depth: 0, // Top-level = depth 0
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// ========================================
/// COMMENT TILE WIDGET
/// Displays a single comment with:
/// - Author and score
/// - HTML-parsed text content
/// - Nested replies (recursive)
/// ========================================
class CommentTile extends StatelessWidget {
  final int commentId;   // ID of this comment
  final int depth;       // Nesting level (0 = top, 1 = reply, 2 = reply to reply, etc.)

  const CommentTile({
    super.key,
    required this.commentId,
    required this.depth,
  });

  @override
  Widget build(BuildContext context) {
    // Get comments BLoC to access the stream
    final commentsBloc = CommentsProvider.of(context);

    return StreamBuilder<Map<int, Future<ItemModel>>>(
      stream: commentsBloc.itemWithComments,
      builder: (context, snapshot) {
        /// NO DATA - Show loading
        if (!snapshot.hasData) {
          return _buildLoadingTile();
        }

        // Get the Future for this specific comment
        final commentFuture = snapshot.data![commentId];

        /// COMMENT NOT FETCHED YET - Show loading
        if (commentFuture == null) {
          return _buildLoadingTile();
        }

        /// WAIT FOR COMMENT DATA - Use FutureBuilder
        return FutureBuilder<ItemModel>(
          future: commentFuture,
          builder: (context, commentSnapshot) {
            /// STILL LOADING - Show loading
            if (!commentSnapshot.hasData) {
              return _buildLoadingTile();
            }

            // Comment data is ready!
            final comment = commentSnapshot.data!;

            /// BUILD COMMENT UI
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// ========================================
                /// COMMENT CARD
                /// Shows author, score, and text content
                /// ========================================
                Container(
                  // Indent based on depth (nested comments are indented more)
                  margin: EdgeInsets.only(
                    left: depth * 16.0,  // 0px, 16px, 32px, 48px, etc.
                    top: 8,
                    right: 8,
                    bottom: 4,
                  ),
                  decoration: BoxDecoration(
                    // Alternate background colors for readability
                    color: depth.isEven ? Colors.white : Colors.grey[50],

                    // Colored left border shows nesting level
                    border: Border(
                      left: BorderSide(
                        color: _getColorForDepth(depth),
                        width: 3,
                      ),
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        /// HEADER: Author name and score
                        Row(
                          children: [
                            Icon(
                              Icons.person,
                              size: 14,
                              color: Colors.blue[700],
                            ),
                            const SizedBox(width: 4),
                            Text(
                              comment.by,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.blue[700],
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Icon(
                              Icons.arrow_upward,
                              size: 12,
                              color: Colors.grey[600],
                            ),
                            const SizedBox(width: 2),
                            Text(
                              '${comment.score ?? 0}',
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),

                        /// COMMENT TEXT (HTML parsed)
                        /// API returns HTML like: <p>Hello <b>world</b></p>
                        /// flutter_html converts it to proper Flutter widgets
                        if (comment.text != null && comment.text!.isNotEmpty)
                          Html(
                            data: comment.text!,
                            style: {
                              // Remove default margins
                              "body": Style(
                                margin: Margins.zero,
                                padding: HtmlPaddings.zero,
                                fontSize: FontSize(14),
                              ),
                              // Paragraph spacing
                              "p": Style(
                                margin: Margins.only(bottom: 8),
                              ),
                              // Link styling
                              "a": Style(
                                color: Colors.blue,
                                textDecoration: TextDecoration.underline,
                              ),
                              // Inline code styling
                              "code": Style(
                                backgroundColor: Colors.grey[200],
                                fontFamily: 'monospace',
                                padding: HtmlPaddings.all(4),
                              ),
                              // Code block styling
                              "pre": Style(
                                backgroundColor: Colors.grey[200],
                                padding: HtmlPaddings.all(8),
                                margin: Margins.symmetric(vertical: 8),
                              ),
                            },
                          )
                        else
                        // If comment was deleted or has no text
                          Text(
                            '[deleted]',
                            style: TextStyle(
                              fontStyle: FontStyle.italic,
                              color: Colors.grey[600],
                            ),
                          ),

                        /// REPLY COUNT indicator
                        if (comment.kids != null && comment.kids!.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.subdirectory_arrow_right,
                                  size: 12,
                                  color: Colors.grey[600],
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${comment.kids!.length} ${comment.kids!.length == 1 ? 'reply' : 'replies'}',
                                  style: TextStyle(
                                    color: Colors.grey[600],
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),

                /// ========================================
                /// NESTED REPLIES (Recursive)
                /// Each reply is also a CommentTile with depth + 1
                /// This creates the nested tree structure
                /// ========================================
                if (comment.kids != null && comment.kids!.isNotEmpty)
                  ...comment.kids!.map((kidId) {
                    return CommentTile(
                      commentId: kidId,
                      depth: depth + 1, // Increase depth for indentation
                    );
                  }),
              ],
            );
          },
        );
      },
    );
  }

  /// ========================================
  /// LOADING TILE
  /// Shows while comment is being fetched
  /// ========================================
  Widget _buildLoadingTile() {
    return Container(
      margin: EdgeInsets.only(
        left: depth * 16.0,
        top: 8,
        right: 8,
        bottom: 4,
      ),
      child: const Card(
        child: Padding(
          padding: EdgeInsets.all(12),
          child: Row(
            children: [
              SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              SizedBox(width: 12),
              Text('Loading comment...'),
            ],
          ),
        ),
      ),
    );
  }

  /// ========================================
  /// COLOR FOR DEPTH
  /// Returns different color for each nesting level
  /// Helps visually distinguish comment depth
  /// ========================================
  Color _getColorForDepth(int depth) {
    final colors = [
      Colors.blue,      // Level 0 (top-level)
      Colors.green,     // Level 1 (replies)
      Colors.orange,    // Level 2 (replies to replies)
      Colors.purple,    // Level 3
      Colors.red,       // Level 4
      Colors.teal,      // Level 5
    ];

    // Use modulo to cycle through colors if depth > 5
    return colors[depth % colors.length];
  }
}