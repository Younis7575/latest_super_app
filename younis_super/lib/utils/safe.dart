import 'package:flutter/foundation.dart';

/// Reads values the server sent. A missing or odd value becomes an empty one, so one gap in the
/// data can never stop a whole page. Values of the right type come back exactly as they are.
class Safe {
  Safe._();

  static String str(dynamic v) => v is String ? v : (v == null ? '' : '$v');

  static num? numberOrNull(dynamic v) => v is num ? v : (v is bool ? (v ? 1 : 0) : num.tryParse('$v'.trim()));
  static num number(dynamic v) => numberOrNull(v) ?? 0;

  static int? integerOrNull(dynamic v) {
    final n = numberOrNull(v);
    return n == null || !n.isFinite ? null : n.toInt();
  }

  static int integer(dynamic v) => integerOrNull(v) ?? 0;
  static double? dblOrNull(dynamic v) => numberOrNull(v)?.toDouble();
  static double dbl(dynamic v) => dblOrNull(v) ?? 0;

  static bool flag(dynamic v) => v is bool ? v : (v is num ? v != 0 : (v == '1' || v == 'true'));

  static DateTime? dateOrNull(dynamic v) => v is DateTime ? v : DateTime.tryParse('$v');

  /// A missing date is long past, so an offer without an end never looks open.
  static DateTime date(dynamic v) => dateOrNull(v) ?? DateTime(1970);

  static List<dynamic> list(dynamic v) => v is List ? v : (v is Iterable ? v.toList() : <dynamic>[]);
  static List<T> listOf<T>(dynamic v) => v is List<T> ? v : list(v).whereType<T>().toList();

  /// PHP sends an empty object as an empty list, so that counts as empty too.
  static Map<String, dynamic> map(dynamic v) =>
      v is Map<String, dynamic> ? v : (v is Map ? v.map((k, x) => MapEntry('$k', x)) : <String, dynamic>{});

  static final _technical = RegExp(
      r"is not a subtype of|Null check operator|NoSuchMethodError|FormatException|RangeError|Bad state:|LateInitializationError|DioError|DioException|SocketException|Instance of '");

  /// What a person may read: messages meant for programmers go to the log instead.
  static String message(String text) {
    if (!_technical.hasMatch(text)) return text;
    debugPrint('Hidden error: $text');
    return 'Something went wrong. Please try again.';
  }
}
