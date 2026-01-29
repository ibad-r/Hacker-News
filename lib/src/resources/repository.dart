import 'dart:async';
import 'news_api_provider.dart';
import 'news_db_provider.dart';
import '../models/items_model.dart';

class Repository {
  final List<Source> sources = <Source>[
    newsDbProvider,
    NewsApiProvider(),
  ];

  final List<Cache> caches = <Cache>[
    newsDbProvider,
  ];

  Future<List<int>> fetchTopIds() {
    // Top IDs are always fetched from the API
    return sources[1].fetchTopIds();
  }

  Future<ItemModel> fetchItem(int id) async {
    ItemModel? item;

    for (final source in sources) {
      item = await source.fetchItem(id);
      if (item != null) {
        break;
      }
    }

    if (item == null) {
      throw Exception('Item not found in any source');
    }

    // Write-through caching strategy
    for (final cache in caches) {
      await cache.addItem(item);
    }

    return item;
  }

  Future<void> clearCache() async {
    for (final cache in caches) {
      await cache.clear();
    }
  }
}

abstract class Source {
  Future<List<int>> fetchTopIds();
  Future<ItemModel?> fetchItem(int id);
}

abstract class Cache {
  Future<int> addItem(ItemModel item);
  Future<int> clear();
}
