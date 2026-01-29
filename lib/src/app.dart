import 'package:flutter/material.dart';
import 'screens/news_list.dart';
import 'bloc/stories_provider.dart';

class MyApp extends StatelessWidget{
  const MyApp({super.key});

  @override
  Widget build(BuildContext context){
    return StoriesProvider(
      child: MaterialApp(
        title: 'News App',
        theme: ThemeData(
          primarySwatch: Colors.grey,
        ),
        home: const NewsList(),
      ),
    );

  }

}