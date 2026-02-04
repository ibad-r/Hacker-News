import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'screens/news_list.dart';
import 'screens/news_detail.dart';
import 'bloc/stories_provider.dart';
import 'bloc/comments_provider.dart';

// Define routes
final GoRouter _router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const NewsList(),
    ),
    GoRoute(
      path: '/item/:id',
      builder: (context, state) {
        final id = int.parse(state.pathParameters['id']!);
        final bloc = StoriesProvider.of(context);

        return StreamBuilder(
          stream: bloc.items,
          builder: (context, snapshot) {
            if (snapshot.hasData && snapshot.data!.containsKey(id)) {
              return NewsDetail(item: snapshot.data![id]!);
            }
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          },
        );
      },
    ),
  ],
);

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return CommentsProvider(
      child: StoriesProvider(
        child: MaterialApp.router(
          title: 'News App',
          theme: ThemeData(
            primarySwatch: Colors.grey,
          ),
          routerConfig: _router,
        ),
      ),
    );
  }
}