import 'package:fuodz/utils/safe.dart';
class Astrology {
  final String luckyNumber;
  final String color;
  final String description;

  Astrology({
    required this.luckyNumber,
    required this.color,
    required this.description,
  });

  factory Astrology.fromAPI({required data}) {
    return Astrology(
      luckyNumber: Safe.str(data["number"] ?? ''),
      color: Safe.str(data["color"] ?? ''),
      description: Safe.str(data["prediction"] ?? ''),
    );
  }
}
