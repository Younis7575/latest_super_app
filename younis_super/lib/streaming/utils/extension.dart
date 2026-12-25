import 'package:fuodz/streaming/utils/const_res.dart';

extension O on String {
  String get baseUrl {
    return '$itemBaseUrl$this';
  }
}

extension I on int {
  String get getContent {
    return this == 1 ? 'Movie' : 'Series';
  }
}
