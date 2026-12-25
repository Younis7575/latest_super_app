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
      luckyNumber: data["number"] ?? '',
      color: data["color"] ?? '',
      description: data["prediction"] ?? '',
    );
  }
}
