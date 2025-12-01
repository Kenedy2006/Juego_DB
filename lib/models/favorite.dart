class Favorite {
  final int id;
  final String name;
  final String image;
  final String race;
  final String originPlanet;
  final String comment;

  Favorite({
    required this.id,
    required this.name,
    required this.image,
    required this.race,
    required this.originPlanet,
    this.comment = '',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'image': image,
      'race': race,
      'originPlanet': originPlanet,
      'comment': comment,
    };
  }

  factory Favorite.fromMap(Map<String, dynamic> map) {
    return Favorite(
      id: map['id'],
      name: map['name'],
      image: map['image'],
      race: map['race'],
      originPlanet: map['originPlanet'],
      comment: map['comment'],
    );
  }
}
