import 'dart:convert';

class ItemModel {
  final int id;
  final bool? deleted;
  final String type;
  final String by;
  final int time;
  final String? text;
  final bool? dead;
  final int? parent;
  final int? poll;
  final List<dynamic>? kids;
  final String? url;
  final int? score;
  final String? title;
  final List<dynamic>? parts;
  final int? descendants;

  // Default constructor for creating objects in code
  ItemModel({
    required this.id,
    this.deleted,
    required this.type,
    required this.by,
    required this.time,
    this.text,
    this.dead,
    this.parent,
    this.poll,
    this.kids,
    this.url,
    this.score,
    this.title,
    this.parts,
    this.descendants,
  });

  // Named Constructor for converting API data into objects
  ItemModel.fromJson(Map<String, dynamic> parsedJson)
      : id = parsedJson['id'],
        deleted = parsedJson['deleted'] ?? false,
        type = parsedJson['type'] ?? '',
        by = parsedJson['by'] ?? '',
        time = parsedJson['time'] ?? 0,
        text = parsedJson['text'] ?? '',
        dead = parsedJson['dead'] ?? false,
        parent = parsedJson['parent'],
        poll = parsedJson['poll'],
        kids = parsedJson['kids'] ?? [],
        url = parsedJson['url'],
        score = parsedJson['score'],
        title = parsedJson['title'],
        parts = parsedJson['parts'],
        descendants = parsedJson['descendants'] ?? 0;

  // Named Constructor for converting Database data into objects
  ItemModel.fromDb(Map<String, dynamic> map)
      : id = map['id'],
        deleted = map['deleted'] == 1,
        type = map['type'] ?? '',
        by = map['by'] ?? '',
        time = map['time'] ?? 0,
        text = map['text'],
        dead = map['dead'] == 1,
        parent = map['parent'],
        poll = null, // Not stored in DB
        kids = map['kids'] != null && map['kids'].toString().isNotEmpty
            ? jsonDecode(map['kids'])
            : [],
        url = map['url'],
        score = map['score'],
        title = map['title'],
        parts = null, // Not stored in DB
        descendants = map['descendants'];

  // Converts the ItemModel into a Map for Database storage
  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      "id": id,
      "type": type,
      "by": by,
      "time": time,
      "text": text,
      "parent": parent,
      "url": url,
      "score": score,
      "title": title,
      "descendants": descendants,
      "dead": dead == true ? 1 : 0,
      "deleted": deleted == true ? 1 : 0,
      "kids": jsonEncode(kids ?? []),
    };
  }
}
