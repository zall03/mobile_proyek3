import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';

import 'package:project3/core/errors/failures.dart';
import 'package:project3/features/auth/domain/repositories/auth_repository.dart';
import 'package:project3/features/auth/domain/usecases/google_sign_in_usecase.dart';
import 'package:project3/features/auth/domain/usecases/login_usecase.dart';
import 'package:project3/features/auth/domain/usecases/register_usecase.dart';
import 'package:project3/features/auth/domain/usecases/resend_otp_usecase.dart';
import 'package:project3/features/auth/domain/usecases/reset_password_usecase.dart';
import 'package:project3/features/auth/domain/usecases/send_password_reset_otp_usecase.dart';
import 'package:project3/features/auth/domain/usecases/verify_password_reset_otp_usecase.dart';
import 'package:project3/features/auth/domain/usecases/verify_register_otp_usecase.dart';
import 'package:project3/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:project3/features/auth/presentation/cubit/auth_state.dart';
import 'package:project3/features/auth/presentation/pages/forgot_password_otp_page.dart';
import 'package:project3/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:project3/features/auth/presentation/pages/reset_password_page.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repository;

  AuthCubit buildCubit() {
    return AuthCubit(
      loginUsecase: LoginUsecase(repository),
      registerUsecase: RegisterUsecase(repository),
      verifyOtpUsecase: VerifyRegisterOtpUsecase(repository),
      resendOtpUsecase: ResendOtpUsecase(repository),
      googleSignInUsecase: GoogleSignInUsecase(repository),
      sendPasswordResetOtpUsecase: SendPasswordResetOtpUsecase(repository),
      verifyPasswordResetOtpUsecase: VerifyPasswordResetOtpUsecase(repository),
      resetPasswordUsecase: ResetPasswordUsecase(repository),
    );
  }

  setUp(() {
    repository = MockAuthRepository();
    when(() => repository.logout()).thenAnswer((_) async {});
  });

  tearDown(() async {
    await GetIt.instance.reset();
  });

  group('SendPasswordResetOtpUsecase', () {
    test('returns Right and passes email + captchaToken', () async {
      when(
        () => repository.sendPasswordResetOtp(
          email: any(named: 'email'),
          captchaToken: any(named: 'captchaToken'),
        ),
      ).thenAnswer((_) async => const Right(null));

      final result = await SendPasswordResetOtpUsecase(repository)(
        email: 'bunda@email.com',
        captchaToken: 'tok-123',
      );

      expect(result.isRight(), isTrue);
      verify(
        () => repository.sendPasswordResetOtp(
          email: 'bunda@email.com',
          captchaToken: 'tok-123',
        ),
      ).called(1);
    });

    test('returns Left when the repository fails', () async {
      when(
        () => repository.sendPasswordResetOtp(
          email: any(named: 'email'),
          captchaToken: any(named: 'captchaToken'),
        ),
      ).thenAnswer(
        (_) async => const Left(ServerFailure('Email tidak dikenal')),
      );

      final result = await SendPasswordResetOtpUsecase(repository)(
        email: 'bunda@email.com',
      );

      expect(result, const Left(ServerFailure('Email tidak dikenal')));
    });
  });

  group('VerifyPasswordResetOtpUsecase', () {
    test('passes email and 6-digit OTP to repository', () async {
      when(
        () => repository.verifyPasswordResetOtp(
          email: any(named: 'email'),
          otpCode: any(named: 'otpCode'),
        ),
      ).thenAnswer((_) async => const Right(null));

      final result = await VerifyPasswordResetOtpUsecase(repository)(
        email: 'bunda@email.com',
        otpCode: '123456',
      );

      expect(result.isRight(), isTrue);
      verify(
        () => repository.verifyPasswordResetOtp(
          email: 'bunda@email.com',
          otpCode: '123456',
        ),
      ).called(1);
    });

    test('returns Left when OTP is invalid or expired', () async {
      when(
        () => repository.verifyPasswordResetOtp(
          email: any(named: 'email'),
          otpCode: any(named: 'otpCode'),
        ),
      ).thenAnswer(
        (_) async => const Left(
          ServerFailure('Kode OTP salah atau sudah kedaluwarsa.'),
        ),
      );

      final result = await VerifyPasswordResetOtpUsecase(repository)(
        email: 'bunda@email.com',
        otpCode: '000000',
      );

      expect(
        result,
        const Left(ServerFailure('Kode OTP salah atau sudah kedaluwarsa.')),
      );
    });
  });

  group('ResetPasswordUsecase', () {
    test('passes newPassword to the repository', () async {
      when(
        () => repository.resetPassword(newPassword: any(named: 'newPassword')),
      ).thenAnswer((_) async => const Right(null));

      final result = await ResetPasswordUsecase(repository)(
        newPassword: 'Rahasia123!',
      );

      expect(result.isRight(), isTrue);
      verify(
        () => repository.resetPassword(newPassword: 'Rahasia123!'),
      ).called(1);
    });
  });

  group('AuthCubit password reset 2-step flow', () {
    late AuthCubit cubit;

    setUp(() {
      cubit = buildCubit();
    });

    tearDown(() => cubit.close());

    test('emits loading then PasswordResetOtpSent', () async {
      when(
        () => repository.sendPasswordResetOtp(
          email: any(named: 'email'),
          captchaToken: any(named: 'captchaToken'),
        ),
      ).thenAnswer((_) async => const Right(null));

      final states = <AuthState>[];
      final subscription = cubit.stream.listen(states.add);

      await cubit.sendPasswordResetOtp(email: 'bunda@email.com');
      await Future.delayed(Duration.zero);

      expect(states.first, isA<AuthLoading>());
      expect(states.last, isA<PasswordResetOtpSent>());
      expect((states.last as PasswordResetOtpSent).email, 'bunda@email.com');

      await subscription.cancel();
    });

    test('emits loading then PasswordResetOtpVerified on valid OTP', () async {
      when(
        () => repository.verifyPasswordResetOtp(
          email: any(named: 'email'),
          otpCode: any(named: 'otpCode'),
        ),
      ).thenAnswer((_) async => const Right(null));

      final states = <AuthState>[];
      final subscription = cubit.stream.listen(states.add);

      await cubit.verifyPasswordResetOtp(
        email: 'bunda@email.com',
        otpCode: '123456',
      );
      await Future.delayed(Duration.zero);

      expect(states.first, isA<AuthLoading>());
      expect(states.last, isA<PasswordResetOtpVerified>());
      expect(
        (states.last as PasswordResetOtpVerified).email,
        'bunda@email.com',
      );

      await subscription.cancel();
    });

    test('emits loading then PasswordResetSuccess when password updated', () async {
      when(
        () => repository.resetPassword(newPassword: any(named: 'newPassword')),
      ).thenAnswer((_) async => const Right(null));

      final states = <AuthState>[];
      final subscription = cubit.stream.listen(states.add);

      await cubit.resetPassword(newPassword: 'Rahasia123!');
      await Future.delayed(Duration.zero);

      expect(states.first, isA<AuthLoading>());
      expect(states.last, isA<PasswordResetSuccess>());

      await subscription.cancel();
    });

    test('emits AuthFailure when resetting fails', () async {
      when(
        () => repository.resetPassword(newPassword: any(named: 'newPassword')),
      ).thenAnswer(
        (_) async => const Left(
          ServerFailure(
            'Kata sandi baru harus berbeda dari kata sandi sebelumnya.',
          ),
        ),
      );

      final states = <AuthState>[];
      final subscription = cubit.stream.listen(states.add);

      await cubit.resetPassword(newPassword: 'rahasia123');
      await Future.delayed(Duration.zero);

      expect(states.last, isA<AuthFailure>());
      expect(
        (states.last as AuthFailure).message,
        'Kata sandi baru harus berbeda dari kata sandi sebelumnya.',
      );

      await subscription.cancel();
    });
  });

  group('Responsive UI & Interaction Verification (R-03, R-35)', () {
    setUp(() {
      final sl = GetIt.instance;
      sl.registerSingleton<AuthRepository>(repository);
      sl.registerFactory<AuthCubit>(buildCubit);
    });

    for (final viewport in const [
      Size(360, 800), // Mobile narrow
      Size(700, 900), // Tablet medium
      Size(1024, 800), // Desktop wide 2-column
    ]) {
      testWidgets(
        'ForgotPasswordPage holds without overflow and validates email at ${viewport.width.toInt()}x${viewport.height.toInt()}',
        (tester) async {
          await tester.binding.setSurfaceSize(viewport);
          addTearDown(() => tester.binding.setSurfaceSize(null));

          await tester.pumpWidget(
            const MaterialApp(
              home: ForgotPasswordPage(
                initialEmail: '',
                enableCaptcha: false,
              ),
            ),
          );
          await tester.pump();

          expect(
            find.text('Langkah 1 dari 3: Konfirmasi Email'),
            findsOneWidget,
          );
          expect(find.text('Lupa Kata Sandi'), findsOneWidget);

          final sendButton = find.text('Kirim Kode OTP ke Email');
          await tester.ensureVisible(sendButton);
          await tester.tap(sendButton);
          await tester.pump();
          expect(find.text('Email wajib diisi'), findsOneWidget);

          expect(tester.takeException(), isNull);
        },
      );

      testWidgets(
        'ForgotPasswordOtpPage holds without overflow at ${viewport.width.toInt()}x${viewport.height.toInt()}',
        (tester) async {
          await tester.binding.setSurfaceSize(viewport);
          addTearDown(() => tester.binding.setSurfaceSize(null));

          await tester.pumpWidget(
            const MaterialApp(
              home: ForgotPasswordOtpPage(email: 'bunda@email.com'),
            ),
          );
          await tester.pump();

          expect(find.text('Langkah 2 dari 3: Verifikasi OTP'), findsOneWidget);
          expect(find.text('Cek Email Bunda'), findsOneWidget);
          expect(find.text('Ubah Alamat Email'), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );

      testWidgets(
        'ResetPasswordPage holds without overflow and updates strength meter at ${viewport.width.toInt()}x${viewport.height.toInt()}',
        (tester) async {
          await tester.binding.setSurfaceSize(viewport);
          addTearDown(() => tester.binding.setSurfaceSize(null));

          await tester.pumpWidget(
            const MaterialApp(
              home: ResetPasswordPage(email: 'bunda@email.com'),
            ),
          );
          await tester.pump();

          expect(find.text('Langkah 3 dari 3: Kata Sandi Baru'), findsOneWidget);
          expect(find.text('Belum diisi'), findsOneWidget);

          // Test empty form submit shows validation
          final submitButton = find.text('Simpan Kata Sandi Baru');
          await tester.ensureVisible(submitButton);
          await tester.tap(submitButton);
          await tester.pump();
          expect(find.text('Kata sandi minimal 8 karakter'), findsOneWidget);

          // Type strong password and verify strength meter updates to 'Kuat'
          final fields = find.byType(TextFormField);
          await tester.enterText(fields.first, 'DapurBunda2026!');
          await tester.pump();
          expect(find.text('Kuat'), findsOneWidget);

          expect(tester.takeException(), isNull);
        },
      );
    }
  });
}
