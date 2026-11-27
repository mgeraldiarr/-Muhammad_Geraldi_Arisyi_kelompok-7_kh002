/// Model User dengan properti: id, name, email, city.
class User {
  final int id;
  final String name;
  final String email;
  final String city;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.city,
  });

  /// Mengonversi data JSON menjadi objek User.
  /// Mendukung format JSONPlaceholder (`address.city`) maupun `city` langsung.
  factory User.fromJson(Map<String, dynamic> json) {
    String parsedCity = '';
    if (json['address'] != null && json['address'] is Map) {
      parsedCity = json['address']['city']?.toString() ?? '';
    } else if (json['city'] != null) {
      parsedCity = json['city'].toString();
    }

    return User(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id'].toString()) ?? 0,
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      city: parsedCity,
    );
  }

  /// Mengonversi objek User menjadi JSON.
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'city': city,
  };
}
