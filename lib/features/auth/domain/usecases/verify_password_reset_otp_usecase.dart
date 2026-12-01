import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../repositories/auth_repository.dart';

class VerifyPasswordResetOtpUsecase {
  final AuthRepository repository;
  VerifyPasswordResetOtpUsecase(this.repository);

  Future<Either<Failure, void>> call({
    required String email,
    required String otpCode,
  }) {
    return repository.verifyPasswordResetOtp(email: email, otpCode: otpCode);
  }
}
