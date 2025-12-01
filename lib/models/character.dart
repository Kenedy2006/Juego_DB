class Character {
  final int id;
  final String name;
  final String ki;
  final String race;
  final String gender;
  final String description;
  final String image;
  final String affiliation;
  final String originPlanet;

  Character({
    required this.id,
    required this.name,
    required this.ki,
    required this.race,
    required this.gender,
    required this.description,
    required this.image,
    required this.affiliation,
    required this.originPlanet,
  });

  factory Character.fromJson(Map<String, dynamic> json) {
    // Manejo seguro de originPlanet que a veces viene como objeto o null
    String planet = 'Desconocido';
    if (json['originPlanet'] != null && json['originPlanet'] is Map) {
      planet = json['originPlanet']['name'] ?? 'Desconocido';
    }

    return Character(
      id: json['id'],
      name: json['name'],
      ki: json['ki'],
      race: json['race'],
      gender: json['gender'],
      description: json['description'],
      image: json['image'],
      affiliation: json['affiliation'],
      originPlanet: planet,
    );
  }
}
