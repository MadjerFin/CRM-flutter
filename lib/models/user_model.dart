class UserModel {
  final String token;
  final String role;
  final String userId;
  final String name;

  UserModel({required this.token, required this.role, required this.userId, required this.name});

  factory UserModel.fromJson(Map<String, dynamic> j) => UserModel(
    token: j['token'],
    role: j['role'],
    userId: j['userId'].toString(),
    name: j['name'],
  );

  bool get isOperator => role == 'OPERATOR';
}
