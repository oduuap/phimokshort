class LoginBody {
  final String username;
  final String password;

  const LoginBody({required this.username, required this.password});

  Map<String, dynamic> toJson() => {
        'userName': username,
        'password': password,
      };
}
