import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:okshort/core/api/api_client.dart';
import 'package:okshort/core/models/auth/login_body.dart';
import 'package:okshort/core/models/auth/signup_body.dart';
import 'package:okshort/core/services/auth_storage_service.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final ApiClient _api;
  late final StreamSubscription<void> _unauthorizedSub;

  AuthBloc(this._api) : super(const AuthState()) {
    // When the refresh-token call fails, force a logout automatically.
    _unauthorizedSub = _api.onUnauthorized.listen((_) {
      add(const LogoutEvent());
    });

    on<CheckAuthEvent>(_onCheckAuth);
    on<SignInEvent>(_onSignIn);
    on<SignUpEvent>(_onSignUp);
    on<LogoutEvent>(_onLogout);
  }

  @override
  Future<void> close() {
    _unauthorizedSub.cancel();
    return super.close();
  }

  Future<void> _onCheckAuth(
    CheckAuthEvent event,
    Emitter<AuthState> emit,
  ) async {
    final isLoggedIn = await AuthStorageService.isLoggedIn();
    if (!isLoggedIn) {
      emit(state.copyWith(status: AuthStatus.unauthenticated, clearUser: true));
      return;
    }

    final userInfo = await AuthStorageService.getUserInfo();
    final token = await AuthStorageService.getAccessToken();
    _api.setAuthToken(token);
    emit(state.copyWith(
      status: AuthStatus.authenticated,
      userInfo: userInfo,
    ));
  }

  Future<void> _onSignIn(
    SignInEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final res = await _api.login(
        LoginBody(username: event.username, password: event.password),
      );
      if (!res.isSuccess || res.data == null) {
        emit(state.copyWith(
          isLoading: false,
          error: res.message ?? 'Đăng nhập thất bại',
        ));
        return;
      }

      final data = res.data!;
      await AuthStorageService.saveTokens(
        accessToken: data.accessToken,
        refreshToken: data.refreshToken,
      );
      await AuthStorageService.saveUserInfo(data.userInfo);
      _api.setAuthToken(data.accessToken);

      emit(state.copyWith(
        status: AuthStatus.authenticated,
        userInfo: data.userInfo,
        isLoading: false,
        clearError: true,
      ));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        error: 'Có lỗi xảy ra, vui lòng thử lại',
      ));
    }
  }

  Future<void> _onSignUp(
    SignUpEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final res = await _api.register(
        SignupBody(
          username: event.username,
          password: event.password,
          fullName: event.fullName,
          email: event.email,
        ),
      );
      if (!res.isSuccess) {
        emit(state.copyWith(
          isLoading: false,
          error: res.message ?? 'Đăng ký thất bại',
        ));
        return;
      }

      // After sign up, auto login
      add(SignInEvent(username: event.username, password: event.password));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        error: 'Có lỗi xảy ra, vui lòng thử lại',
      ));
    }
  }

  Future<void> _onLogout(
    LogoutEvent event,
    Emitter<AuthState> emit,
  ) async {
    final token = await AuthStorageService.getAccessToken();
    if (token != null) {
      await _api.logout(token);
    }
    _api.setAuthToken(null);
    await AuthStorageService.clear();
    emit(state.copyWith(
      status: AuthStatus.unauthenticated,
      clearUser: true,
      clearError: true,
    ));
  }
}
