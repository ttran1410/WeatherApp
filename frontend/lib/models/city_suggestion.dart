class CitySuggestion {
  final int? id;
  final String name;
  final String? country;
  final String? admin1;
  final double latitude;
  final double longitude;

  const CitySuggestion({
    required this.id,
    required this.name,
    required this.country,
    required this.admin1,
    required this.latitude,
    required this.longitude,
  });

  factory CitySuggestion.fromJson(Map<String, dynamic> json) {
    return CitySuggestion(
      id: json["id"],
      name: json["name"] ?? "",
      country: json["country"],
      admin1: json["admin1"],
      latitude: (json["latitude"] as num).toDouble(),
      longitude: (json["longitude"] as num).toDouble(),
    );
  }
}
