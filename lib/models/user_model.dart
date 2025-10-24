class UserModel {
  final String name;
  final String userName;
  final String email;

  UserModel({
    required this.name,
    required this.userName,
    required this.email,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      name: json['name'],
      userName: json['username'],
      email: json['email'],
    );
  }
}
