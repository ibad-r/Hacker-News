import 'dart:async';
import 'package:rxdart/rxdart.dart';
import '../models/items_model.dart';
import '../resources/repository.dart';

class StoriesBloc {
  final Repository _repository = Repository();

  // Initialize with empty lists to avoid null states
  final _topIdsController = BehaviorSubject<List<int>>.seeded([]);
  final _itemsController = BehaviorSubject<Map<int, ItemModel>>.seeded({});
  final _isLoadingController = BehaviorSubject<bool>.seeded(false);

  Stream<List<int>> get topIds => _topIdsController.stream;
  Stream<Map<int, ItemModel>> get items => _itemsController.stream;
  Stream<bool> get isLoading => _isLoadingController.stream;

  final Map<int, ItemModel> _itemsCache = {};
  bool _isInitialized = false;

  /// MUST be called once when screen opens
  Future<void> fetchTopIds() async {
    if (_isInitialized) return; // Prevent double fetch
    _isInitialized = true;
    
    try {
      _isLoadingController.add(true);
      final ids = await _repository.fetchTopIds();
      _topIdsController.add(ids);

      // preload first 15 items
      for (final id in ids.take(15)) {
        await fetchItem(id);
      }
    } catch (e) {
      print('Error fetching top IDs: $e');
      _topIdsController.addError(e);
    } finally {
      _isLoadingController.add(false);
    }
  }

  Future<void> fetchItem(int id) async {
    if (_itemsCache.containsKey(id)) return;

    try {
      final item = await _repository.fetchItem(id);
      if (item != null) {
        _itemsCache[id] = item;
        _itemsController.add(Map.from(_itemsCache)); // Create new map to trigger stream update
      }
    } catch (e) {
      print('Error fetching item $id: $e');
    }
  }

  Future<void> clearCache() async {
    try {
      _itemsCache.clear();
      _itemsController.add({});
      await _repository.clearCache();
      _isInitialized = false;
      await fetchTopIds();
    } catch (e) {
      print('Error clearing cache: $e');
    }
  }

  void dispose() {
    _topIdsController.close();
    _itemsController.close();
    _isLoadingController.close();
  }
}
