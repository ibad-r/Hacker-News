import 'dart:async';
import 'package:rxdart/rxdart.dart';
import '../models/items_model.dart';
import '../resources/repository.dart';

class StoriesBloc {
  final Repository _repository = Repository();

  final _topIdsController = BehaviorSubject<List<int>>();
  final _itemsController = BehaviorSubject<Map<int, ItemModel>>();

  Stream<List<int>> get topIds => _topIdsController.stream;
  Stream<Map<int, ItemModel>> get items => _itemsController.stream;

  final Map<int, ItemModel> _itemsCache = {};

  /// MUST be called once when screen opens
  Future<void> fetchTopIds() async {
    final ids = await _repository.fetchTopIds();
    _topIdsController.add(ids);

    // preload first 15 items
    for (final id in ids.take(15)) {
      fetchItem(id);
    }
  }

  Future<void> fetchItem(int id) async {
    if (_itemsCache.containsKey(id)) return;

    final item = await _repository.fetchItem(id);
    _itemsCache[id] = item;
    _itemsController.add(_itemsCache);
  }

  Future<void> clearCache() async {
    _itemsCache.clear();
    _itemsController.add({});
    await _repository.clearCache();
    await fetchTopIds();
  }

  void dispose() {
    _topIdsController.close();
    _itemsController.close();
  }
}
