import 'package:spotify/features/auth/register/domain/entities/register_user_entity.dart';

typedef MapType = Map<String, dynamic>;

class RegisterUserModel extends RegisterUserEntity {
  RegisterUserModel({
    required super.fullName,
    required super.email,
    required super.password,
  });

  MapType toMap() {
    return {"full_name": fullName, "email": email};
  }
}
