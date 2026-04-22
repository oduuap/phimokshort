import 'package:okshort/core/models/auth/user_info.dart';

class LoginData {
  final String accessToken;
  final String refreshToken;
  final UserInfo userInfo;

  const LoginData({
    required this.accessToken,
    required this.refreshToken,
    required this.userInfo,
  });

  factory LoginData.fromJson(Map<String, dynamic> j) => LoginData(
        accessToken: j['accessToken'] as String? ?? '',
        refreshToken: j['refreshToken'] as String? ?? '',
        userInfo: UserInfo.fromJson(j['userInfo'] as Map<String, dynamic>? ?? {}),
      );
}
