/// A person using Campus Carpool, either as a driver or as a passenger.
class AppUser {
  AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    this.isDriver = false,
  });

  final String id;
  final String name;
  final String email;
  final String phone;
  final bool isDriver;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'phone': phone,
    'isDriver': isDriver,
  };

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
    id: json['id'] as String,
    name: json['name'] as String,
    email: json['email'] as String,
    phone: json['phone'] as String,
    isDriver: json['isDriver'] as bool? ?? false,
  );
}
