class Feature {
  final String name;
  final String description;
  final List<String> availableIn;

  Feature({
    required this.name,
    required this.description,
    required this.availableIn,
  });

  factory Feature.fromJson(Map<String, dynamic> json) {
    return Feature(
      name: json['name'] as String,
      description: json['description'] as String,
      availableIn: List<String>.from(json['availableIn'] as List),
    );
  }
}
