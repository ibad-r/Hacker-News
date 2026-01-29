import 'package:flutter/material.dart';
import '../bloc/stories_provider.dart';
import '../models/items_model.dart';

class NewsListTile extends StatefulWidget {
  final int itemId;

  const NewsListTile({super.key, required this.itemId});

  @override
  State<NewsListTile> createState() => _NewsListTileState();
}

class _NewsListTileState extends State<NewsListTile> {
  @override
  void initState() {
    super.initState();
    // Fetch item data when tile is created
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final bloc = StoriesProvider.of(context);
      bloc.fetchItem(widget.itemId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final bloc = StoriesProvider.of(context);

    return StreamBuilder<Map<int, ItemModel>>(
      stream: bloc.items,
      builder: (context, snapshot) {
        // Still loading
        if (!snapshot.hasData || !snapshot.data!.containsKey(widget.itemId)) {
          return const ListTile(
            leading: CircularProgressIndicator(),
            title: Text('Loading...'),
          );
        }

        final item = snapshot.data![widget.itemId]!;

        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: ListTile(
            contentPadding: const EdgeInsets.all(12),
            title: Text(
              item.title ?? 'No title',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                children: [
                  Icon(Icons.arrow_upward, size: 16, color: Colors.orange),
                  const SizedBox(width: 4),
                  Text('${item.score ?? 0}'),
                  const SizedBox(width: 16),
                  Icon(Icons.comment, size: 16, color: Colors.grey),
                  const SizedBox(width: 4),
                  Text('${item.descendants ?? 0}'),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      'by ${item.by}',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ),
                ],
              ),
            ),
            trailing: item.url != null
                ? const Icon(Icons.link, color: Colors.blue)
                : null,
            onTap: () {
              // TODO: Navigate to story detail or open URL
              if (item.url != null) {
                print('Open URL: ${item.url}');
              }
            },
          ),
        );
      },
    );
  }
}
