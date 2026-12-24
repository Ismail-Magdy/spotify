import 'package:spotify/features/auth/domain/entities/user_entity.dart';
import 'package:spotify/features/auth/domain/repository/auth_repository.dart';

/// Returns the persisted session's user, or null when there is no session or
/// its email isn't verified (such users must go through Sign In again).
class GetSignedInUserUsecase {
  final AuthRepository authRepository;
  GetSignedInUserUsecase(this.authRepository);

  Future<UserEntity?> call() async {
    final user = await authRepository.getCurrentUser();
    return (user != null && user.isEmailVerified) ? user : null;
  }
}
