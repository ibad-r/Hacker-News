import 'package:flutter/material.dart';
import 'comments_bloc.dart';
export 'comments_bloc.dart';

class CommentsProvider extends InheritedWidget {
  final CommentsBloc commentsBloc = CommentsBloc();

  CommentsProvider({
    super.key,
    required Widget child,
  }) : super(child: child);

  static CommentsBloc of(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<CommentsProvider>()!
        .commentsBloc;
  }

  @override
  bool updateShouldNotify(CommentsProvider oldWidget) => false;
}