class SignupBody {
  final String username;
  final String password;
  final String fullName;
  final String email;

  const SignupBody({
    required this.username,
    required this.password,
    required this.fullName,
    required this.email,
  });

  Map<String, dynamic> toJson() => {
        'userName': username,
        'password': password,
        'fullName': fullName,
        'email': email,
      };
}
