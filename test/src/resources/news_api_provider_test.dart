import 'package:flutter_test/flutter_test.dart';
import 'package:news/src/resources/news_api_provider.dart';
import 'dart:convert';
import 'package:http/http.dart';
import 'package:http/testing.dart';

// This file validates that the NewsApiProvider behaves correctly
// without relying on real network calls. It ensures deterministic,
// fast, and future-proof testing via mocked HTTP responses.

void main() {
  test('FetchTopIds returns a list of ids', () async {
    // Arrange
    final newsApi = NewsApiProvider();

    newsApi.client = MockClient((request) async {
      return Response(json.encode([1, 2, 3, 4]), 200);
    });

    // Act
    final ids = await newsApi.fetchTopIds();

    // Assert
    expect(ids, [1, 2, 3, 4]);
  });

  test('fetchItem returns an ItemModel', () async {
    // Arrange
    final newsApi = NewsApiProvider();

    newsApi.client = MockClient((request) async {
      final jsonMap = {
        'id': 123,
        'type': 'story',
        'by': 'author',
        'time': 123456,
      };
      return Response(json.encode(jsonMap), 200);
    });

    // Act
    final item = await newsApi.fetchItem(999);

    // Assert
    expect(item?.id, 123);
  });
}
