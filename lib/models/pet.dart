class Pet {
  String id;
  String name;
  String species;
  String breed;
  String dob; // ISO date string
  String? photoUrl;

  Pet({
    required this.id,
    required this.name,
    required this.species,
    required this.breed,
    required this.dob,
    this.photoUrl,
  });

  factory Pet.fromJson(Map<String, dynamic> j) => Pet(
        id: j['id'] as String,
        name: j['name'] as String,
        species: j['species'] as String,
        breed: j['breed'] as String,
        dob: j['dob'] as String,
        photoUrl: j['photoUrl'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'species': species,
        'breed': breed,
        'dob': dob,
        'photoUrl': photoUrl,
      };
}
