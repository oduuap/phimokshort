class UserInfo {
  final String id;
  final String username;
  final String fullName;
  final String email;
  final String? avatarUrl;

  const UserInfo({
    required this.id,
    required this.username,
    required this.fullName,
    required this.email,
    this.avatarUrl,
  });

  factory UserInfo.fromJson(Map<String, dynamic> j) => UserInfo(
        id: j['id'] as String? ?? '',
        username: j['userName'] as String? ?? j['username'] as String? ?? '',
        fullName: j['fullName'] as String? ?? '',
        email: j['email'] as String? ?? '',
        avatarUrl: j['avatarUrl'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'userName': username,
        'fullName': fullName,
        'email': email,
        if (avatarUrl != null) 'avatarUrl': avatarUrl,
      };
}
