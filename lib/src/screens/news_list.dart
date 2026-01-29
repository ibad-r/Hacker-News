import 'package:flutter/material.dart';
import '../bloc/stories_provider.dart';
import '../widgets/news_list_tile.dart';
import '../widgets/refresh.dart';

class NewsList extends StatefulWidget {
  const NewsList({super.key});

  @override
  State<NewsList> createState() => _NewsListState();
}

class _NewsListState extends State<NewsList> {
  @override
  void initState() {
    super.initState();

    // Fetch data after the widget is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final bloc = StoriesProvider.of(context);
      bloc.fetchTopIds();
    });
  }

  @override
  Widget build(BuildContext context) {
    final bloc = StoriesProvider.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
            'Hacker News',
            style: TextStyle(color: Colors.white, fontFamily: 'Arial', fontWeight: FontWeight.bold),

        ),
        backgroundColor: Colors.deepOrange,
        actions: [
          Refresh(),
        ],
      ),
      body: StreamBuilder<List<int>>(
        stream: bloc.topIds,
        builder: (context, snapshot) {
          // Show loading indicator
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          // Handle errors
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(
                    'Error: ${snapshot.error}',
                    style: const TextStyle(color: Colors.red),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => bloc.fetchTopIds(),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          // Show empty state
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inbox, size: 48, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('No stories available'),
                ],
              ),
            );
          }

          // Show the list
          return RefreshIndicator(
            onRefresh: () => bloc.clearCache(),
            child: ListView.builder(
              itemCount: snapshot.data!.length,
              itemBuilder: (context, index) {
                final itemId = snapshot.data![index];
                return NewsListTile(itemId: itemId);
              },
            ),
          );
        },
      ),
    );
  }
}
