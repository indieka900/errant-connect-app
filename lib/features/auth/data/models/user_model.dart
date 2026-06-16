import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_model.freezed.dart';
part 'user_model.g.dart';

@freezed
class UserModel with _$UserModel {
  const factory UserModel({
    required String id,
    required String email,
    required String phone,
    required String firstName,
    required String lastName,
    required String role,
    String? adminSubRole,
    @Default(true) bool canRequest,
    @Default(false) bool canHelp,
    String? bio,
    String? profilePhoto,
    @Default(false) bool verified,
    @Default(false) bool emailVerified,
    @Default(false) bool phoneVerified,
    @Default(false) bool idVerified,
    @Default(false) bool adminTwoFactorEnabled,
    @Default(true) bool active,
    @Default(false) bool onboardingCompleted,
    String? createdAt,
    String? updatedAt,
  }) = _UserModel;

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);
}

extension UserModelX on UserModel {
  String get fullName => '$firstName $lastName'.trim();

  String get homeRoute {
    if (role == 'ADMIN') return '/admin/dashboard';
    if (canRequest && !canHelp) return '/requester/dashboard';
    if (canHelp && !canRequest) return '/helper/dashboard';
    if (role == 'HELPER' || canHelp) return '/helper/dashboard';
    return '/requester/dashboard';
  }

  bool get needsOnboarding => !onboardingCompleted;
}
