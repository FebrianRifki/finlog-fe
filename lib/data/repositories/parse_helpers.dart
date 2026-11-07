import 'package:finlog_fe/data/models/json_utils.dart';

List<T> parseListOf<T>(
  dynamic data,
  T Function(Map<String, dynamic> json) fromJson,
) {
  return parseList(data)
      .whereType<Map>()
      .map((item) => fromJson(Map<String, dynamic>.from(item)))
      .toList();
}

T parseObjectOf<T>(
  dynamic data,
  T Function(Map<String, dynamic> json) fromJson,
) {
  final map = parseMap(data);
  if (map == null) {
    throw const FormatException('Respons data tidak berisi objek.');
  }
  return fromJson(map);
}
