import 'package:flutter/material.dart';
import '../bloc/stories_provider.dart';
import '../models/items_model.dart';

class NewsListTile extends StatelessWidget {
  final int itemId;

  const NewsListTile({super.key, required this.itemId});

  @override
  Widget build(BuildContext context) {
    final bloc = StoriesProvider.of(context);

    // Fetch item ONCE
    bloc.fetchItem(itemId);

    return StreamBuilder<Map<int, ItemModel>>(
      stream: bloc.items,
      builder: (context, snapshot) {
        if (!snapshot.hasData || !snapshot.data!.containsKey(itemId)) {
          return const ListTile(
            title: Text('Loading...'),
          );
        }

        final item = snapshot.data![itemId]!;

        return ListTile(
          title: Text(item.title ?? 'No title'),
          subtitle: Text('${item.score ?? 0} points'),
          trailing: Text('${item.descendants ?? 0}'),
        );
      },
    );
  }
}
