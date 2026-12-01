import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/user.dart';
import '../repositories/auth_repository.dart';

class LoginUsecase {
  final AuthRepository repository;
  LoginUsecase(this.repository);

  Future<Either<Failure, User>> call({
    required String email,
    required String password,
    String? captchaToken,
  }) {
    return repository.login(
      email: email,
      password: password,
      captchaToken: captchaToken,
    );
  }
}
