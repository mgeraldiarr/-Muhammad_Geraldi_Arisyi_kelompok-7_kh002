/// Model Admin dengan properti: id, name, email, department.
class Admin {
  final int id;
  final String name;
  final String email;
  final String department;

  Admin({
    required this.id,
    required this.name,
    required this.email,
    required this.department,
  });

  /// Mengonversi data JSON menjadi objek Admin.
  factory Admin.fromJson(Map<String, dynamic> json) {
    return Admin(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id'].toString()) ?? 0,
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      department: json['department']?.toString() ?? '',
    );
  }

  /// Mengonversi objek Admin menjadi JSON.
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'department': department,
  };
}
