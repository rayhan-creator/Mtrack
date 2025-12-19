class UserApiModel {
  final int id;
  final String firstName;
  final String lastName;
  final String email;
  final String image;
  final String specialization;

  UserApiModel({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.image,
    required this.specialization,
  });

  String get fullName => '$firstName $lastName';

  factory UserApiModel.fromJson(Map<String, dynamic> json) {
    return UserApiModel(
      id: json['id'],
      firstName: json['firstName'],
      lastName: json['lastName'],
      email: json['email'],
      image: json['image'],
      specialization: json['company']['title'],
    );
  }
}
