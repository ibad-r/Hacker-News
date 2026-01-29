import 'package:flutter/material.dart';
import '../bloc/stories_provider.dart';
import '../widgets/news_list_tile.dart';

class NewsList extends StatefulWidget {
  const NewsList({super.key});

  @override
  State<NewsList> createState() => _NewsListState();
}

class _NewsListState extends State<NewsList> {

  @override
  void initState() {
    super.initState();

    // 🔑 THIS WAS MISSING BEFORE
    Future.microtask(() {
      StoriesProvider.of(context).fetchTopIds();
    });
  }

  @override
  Widget build(BuildContext context) {
    final bloc = StoriesProvider.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('News'),
        backgroundColor: Colors.deepOrange,
      ),
      body: StreamBuilder<List<int>>(
        stream: bloc.topIds,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          return ListView.builder(
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {
              return NewsListTile(itemId: snapshot.data![index]);
            },
          );
        },
      ),
    );
  }
}
