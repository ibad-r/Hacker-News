import 'package:flutter/material.dart';
import '../bloc/stories_provider.dart';

class LoadingContainer extends StatelessWidget {
  const LoadingContainer({super.key});

  @override
  Widget build(BuildContext context) {
    final bloc = StoriesProvider.of(context);

    return StreamBuilder<bool>(
      stream: bloc.isLoading,
      builder: (context, snapshot) {
        if (snapshot.hasData && snapshot.data!) {
          return Container(
            height: 3,
            child: const LinearProgressIndicator(),
          );
        }
        return Container();
      },
    );
  }
}
