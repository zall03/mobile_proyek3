import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/usecases/google_sign_in_usecase.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/register_usecase.dart';
import '../../domain/usecases/resend_otp_usecase.dart';
import '../../domain/usecases/reset_password_usecase.dart';
import '../../domain/usecases/send_password_reset_otp_usecase.dart';
import '../../domain/usecases/verify_password_reset_otp_usecase.dart';
import '../../domain/usecases/verify_register_otp_usecase.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final LoginUsecase loginUsecase;
  final RegisterUsecase registerUsecase;
  final VerifyRegisterOtpUsecase verifyOtpUsecase;
  final ResendOtpUsecase resendOtpUsecase;
  final GoogleSignInUsecase googleSignInUsecase;
  final SendPasswordResetOtpUsecase sendPasswordResetOtpUsecase;
  final VerifyPasswordResetOtpUsecase verifyPasswordResetOtpUsecase;
  final ResetPasswordUsecase resetPasswordUsecase;

  AuthCubit({
    required this.loginUsecase,
    required this.registerUsecase,
    required this.verifyOtpUsecase,
    required this.resendOtpUsecase,
    required this.googleSignInUsecase,
    required this.sendPasswordResetOtpUsecase,
    required this.verifyPasswordResetOtpUsecase,
    required this.resetPasswordUsecase,
  }) : super(AuthInitial());

  Future<void> login({
    required String email,
    required String password,
    String? captchaToken,
  }) async {
    emit(AuthLoading());
    final result = await loginUsecase(
      email: email,
      password: password,
      captchaToken: captchaToken,
    );
    result.fold(
      (failure) => emit(AuthFailure(failure.message)),
      (user) => emit(AuthSuccess(user)),
    );
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
    required String captchaToken,
  }) async {
    emit(AuthLoading());
    final result = await registerUsecase(
      name: name,
      email: email,
      password: password,
      captchaToken: captchaToken,
    );
    result.fold(
      (failure) => emit(AuthFailure(failure.message)),
      (outcome) => outcome.needsVerification
          ? emit(OtpSent(outcome.email))
          : emit(AuthSuccess(outcome.user!)),
    );
  }

  Future<void> verifyOtp({
    required String email,
    required String otpCode,
  }) async {
    emit(AuthLoading());
    final result = await verifyOtpUsecase(email: email, otpCode: otpCode);
    result.fold(
      (failure) => emit(AuthFailure(failure.message)),
      (user) => emit(OtpVerified(user)),
    );
  }

  Future<void> resendOtp({required String email}) async {
    emit(AuthLoading());
    final result = await resendOtpUsecase(email: email);
    result.fold(
      (failure) => emit(AuthFailure(failure.message)),
      (_) => emit(const OtpResent()),
    );
  }

  Future<void> googleSignIn() async {
    emit(AuthLoading());
    final result = await googleSignInUsecase();
    result.fold(
      (failure) => emit(AuthFailure(failure.message)),
      // null: halaman dialihkan ke Google, sesi menunggu setelah redirect.
      (user) => user == null ? emit(AuthInitial()) : emit(AuthSuccess(user)),
    );
  }

  Future<void> sendPasswordResetOtp({
    required String email,
    String? captchaToken,
  }) async {
    emit(AuthLoading());
    final result = await sendPasswordResetOtpUsecase(
      email: email,
      captchaToken: captchaToken,
    );
    result.fold(
      (failure) => emit(AuthFailure(failure.message)),
      (_) => emit(PasswordResetOtpSent(email)),
    );
  }

  Future<void> resendPasswordResetOtp({required String email}) async {
    emit(AuthLoading());
    final result = await sendPasswordResetOtpUsecase(email: email);
    result.fold(
      (failure) => emit(AuthFailure(failure.message)),
      (_) => emit(const PasswordResetOtpResent()),
    );
  }

  Future<void> verifyPasswordResetOtp({
    required String email,
    required String otpCode,
  }) async {
    emit(AuthLoading());
    final result = await verifyPasswordResetOtpUsecase(
      email: email,
      otpCode: otpCode,
    );
    result.fold(
      (failure) => emit(AuthFailure(failure.message)),
      (_) => emit(PasswordResetOtpVerified(email)),
    );
  }

  Future<void> resetPassword({required String newPassword}) async {
    emit(AuthLoading());
    final result = await resetPasswordUsecase(newPassword: newPassword);
    result.fold(
      (failure) => emit(AuthFailure(failure.message)),
      (_) => emit(const PasswordResetSuccess()),
    );
  }
}
