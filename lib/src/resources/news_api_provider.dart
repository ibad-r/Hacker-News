import 'dart:convert';
import 'package:http/http.dart' show Client;
import '../models/items_model.dart';
import 'dart:async';
import 'repository.dart';

final _root = 'https://hacker-news.firebaseio.com/v0';

class NewsApiProvider implements Source {
  Client client = Client();

  @override
  Future<List<int>> fetchTopIds() async {
    try {
      final response = await client.get(Uri.parse('$_root/topstories.json'));
      if (response.statusCode != 200) {
        throw Exception('Failed to load top stories: ${response.statusCode}');
      }
      final ids = json.decode(response.body);
      return ids.cast<int>();
    } catch (e) {
      print('Error fetching top IDs: $e');
      rethrow;
    }
  }

  @override
  Future<ItemModel?> fetchItem(int id) async {
    try {
      final response = await client.get(Uri.parse('$_root/item/$id.json'));
      if (response.statusCode != 200) {
        print('Failed to load item $id: ${response.statusCode}');
        return null;
      }
      
      final parsedJson = json.decode(response.body);
      
      // Handle null response from API (deleted/missing items)
      if (parsedJson == null) {
        print('Item $id returned null from API');
        return null;
      }
      
      return ItemModel.fromJson(parsedJson);
    } catch (e) {
      print('Error fetching item $id: $e');
      return null;
    }
  }
}
