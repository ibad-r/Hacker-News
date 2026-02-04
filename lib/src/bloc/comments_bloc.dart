import 'package:rxdart/rxdart.dart';
import 'dart:async';
import '../models/items_model.dart';
import '../resources/repository.dart';

class CommentsBloc {
  final Repository _repository = Repository();

  // Map of item ID to its comments (kids)
  final _commentsController = BehaviorSubject<Map<int, Future<ItemModel>>>();
  final _commentsFetcher = PublishSubject<int>();

  // Observables    stream
  Stream<Map<int, Future<ItemModel>>> get itemWithComments =>
      _commentsController.stream;

  // Functions     sink
  Function(int) get fetchItemWithComments => _commentsFetcher.sink.add;

  CommentsBloc() {
    _commentsFetcher.stream
        .transform(_commentsTransformer())
        .pipe(_commentsController);
  }

  void fetchCommentsForStory(ItemModel item) {
    item.kids?.forEach((kidId) {
      fetchItemWithComments(kidId as int);
    });
  }

  /// Fetch comments for an item and their kids recursively
  _commentsTransformer() {
    return ScanStreamTransformer<int, Map<int, Future<ItemModel>>>(
      (cache, int id, index) {
        cache[id] = _repository.fetchItem(id);
        cache[id]!.then((ItemModel item) {
          item.kids?.forEach((kidId) => fetchItemWithComments(kidId as int));
        });
        return cache;
      },
      <int, Future<ItemModel>>{},
    );
  }

  void dispose() {
    _commentsFetcher.close();
    _commentsController.close();
  }
}
