import 'package:flutter/material.dart';
import 'stories_bloc.dart';

class StoriesProvider extends InheritedWidget {
  final StoriesBloc bloc = StoriesBloc();

  StoriesProvider({
    super.key,
    required Widget child,
  }) : super(child: child);

  static StoriesBloc of(BuildContext context) {
    final provider =
    context.dependOnInheritedWidgetOfExactType<StoriesProvider>();
    assert(provider != null, 'StoriesProvider not found');
    return provider!.bloc;
  }

  @override
  bool updateShouldNotify(_) => false;
}
