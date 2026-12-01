import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/errors/exceptions.dart';
import '../../domain/entities/register_outcome.dart';
import '../models/user_model.dart';

/// Autentikasi memakai Supabase Auth; profil pengguna dibaca dari backend Go.
class AuthRemoteDatasource {
  final SupabaseClient supabase;
  final Dio dio;

  AuthRemoteDatasource(this.supabase, this.dio);

  Future<void> signIn({
    required String email,
    required String password,
    String? captchaToken,
  }) async {
    try {
      await supabase.auth.signInWithPassword(
        email: email,
        password: password,
        captchaToken: captchaToken,
      );
    } on AuthException catch (e) {
      throw ServerException(_authMessage(e));
    }
  }

  Future<RegisterOutcome> register({
    required String name,
    required String email,
    required String password,
    required String captchaToken,
  }) async {
    try {
      final response = await supabase.auth.signUp(
        email: email,
        password: password,
        captchaToken: captchaToken,
        emailRedirectTo: AppConfig.emailVerificationRedirect,
        data: {'name': name},
      );
      if (response.session == null) {
        return RegisterOutcome(email: email);
      }
      return RegisterOutcome(user: await _me(), email: email);
    } on AuthException catch (e) {
      throw ServerException(_authMessage(e));
    }
  }

  Future<void> verifyOtp({
    required String email,
    required String otpCode,
  }) async {
    try {
      await supabase.auth.verifyOTP(
        type: OtpType.signup,
        email: email,
        token: otpCode,
      );
    } on AuthException catch (e) {
      throw ServerException(_authMessage(e));
    }
  }

  Future<String> resendOtp({required String email}) async {
    try {
      await supabase.auth.resend(
        type: OtpType.signup,
        email: email,
        emailRedirectTo: AppConfig.emailVerificationRedirect,
      );
      return 'Tautan verifikasi baru telah dikirim';
    } on AuthException catch (e) {
      throw ServerException(_authMessage(e));
    }
  }

  Future<void> sendPasswordResetOtp({
    required String email,
    String? captchaToken,
  }) async {
    try {
      await supabase.auth.resetPasswordForEmail(
        email,
        captchaToken: captchaToken,
      );
    } on AuthException catch (e) {
      throw ServerException(_authMessage(e));
    }
  }

  Future<void> verifyPasswordResetOtp({
    required String email,
    required String otpCode,
  }) async {
    try {
      await supabase.auth.verifyOTP(
        type: OtpType.recovery,
        email: email,
        token: otpCode,
      );
    } on AuthException catch (e) {
      throw ServerException(_authMessage(e));
    }
  }

  Future<void> resetPassword({required String newPassword}) async {
    try {
      await supabase.auth.updateUser(UserAttributes(password: newPassword));
      await supabase.auth.signOut();
    } on AuthException catch (e) {
      throw ServerException(_authMessage(e));
    }
  }

  /// Memulai OAuth Google. Di web halaman dialihkan ke Google, jadi sesi baru
  /// tersedia setelah aplikasi dimuat ulang. Di platform lain sesi menyusul
  /// lewat deep link; kembalian `null` berarti belum ada sesi.
  Future<UserModel?> signInWithGoogle() async {
    try {
      await supabase.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: kIsWeb ? null : AppConfig.oauthRedirect,
      );
      if (supabase.auth.currentSession == null) return null;
      return await _me();
    } on AuthException catch (e) {
      throw ServerException(_authMessage(e));
    }
  }

  Future<UserModel> me() => _me();

  Future<UserModel> updateMe({required String name}) async {
    try {
      final response = await dio.put('/me', data: {'name': name});
      return UserModel.fromJson(response.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ServerException(_dioMessage(e));
    }
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final email = supabase.auth.currentUser?.email;
      if (email == null) {
        throw ServerException('Sesi tidak ditemukan, masuk ulang');
      }
      // Supabase tidak memverifikasi sandi lama, jadi dicek dengan masuk ulang.
      await supabase.auth.signInWithPassword(
        email: email,
        password: currentPassword,
      );
      await supabase.auth.updateUser(UserAttributes(password: newPassword));
    } on AuthException catch (e) {
      throw ServerException(_authMessage(e));
    }
  }

  Future<void> signOut() async {
    try {
      await supabase.auth.signOut();
    } on AuthException catch (e) {
      throw ServerException(_authMessage(e));
    }
  }

  Future<UserModel> _me() async {
    try {
      final response = await dio.get('/me');
      return UserModel.fromJson(response.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ServerException(_dioMessage(e));
    }
  }

  String _authMessage(AuthException e) {
    final message = e.message.trim();
    if (message.isEmpty) return 'Autentikasi gagal, silakan coba lagi.';
    final lower = message.toLowerCase();
    final code = (e.code ?? '').toLowerCase();

    if (code == 'otp_expired' ||
        lower.contains('token has expired') ||
        lower.contains('invalid token') ||
        lower.contains('token is invalid')) {
      return 'Kode OTP salah atau sudah kedaluwarsa. Silakan minta kode baru.';
    }
    if (code == 'same_password' ||
        lower.contains('different from the old password')) {
      return 'Kata sandi baru harus berbeda dari kata sandi sebelumnya.';
    }
    if (code == 'over_email_send_rate_limit' ||
        lower.contains('only request this once every') ||
        lower.contains('rate limit')) {
      return 'Terlalu banyak permintaan. Silakan tunggu sekitar 60 detik sebelum mencoba lagi.';
    }
    if (lower.contains('captcha')) {
      return 'Verifikasi keamanan (Captcha) gagal, silakan muat ulang captcha.';
    }
    if (code == 'invalid_credentials' ||
        lower.contains('invalid login credentials')) {
      return 'Email atau kata sandi yang dimasukkan salah.';
    }
    if (code == 'user_already_exists' ||
        lower.contains('already registered')) {
      return 'Email ini sudah terdaftar. Silakan langsung masuk.';
    }
    if (lower.contains('password should be at least')) {
      return 'Kata sandi minimal terdiri dari 8 karakter.';
    }
    return message;
  }

  String _dioMessage(DioException e) {
    final data = e.response?.data;
    if (data is Map && data['message'] != null) {
      return data['message'].toString();
    }
    if (data is Map && data['errors'] != null) {
      final errors = data['errors'] as Map;
      return errors.values.first[0].toString();
    }
    return 'Tidak bisa terhubung ke server';
  }
}
