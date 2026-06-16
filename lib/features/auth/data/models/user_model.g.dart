// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$UserModelImpl _$$UserModelImplFromJson(Map<String, dynamic> json) =>
    _$UserModelImpl(
      id: json['id'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String,
      firstName: json['firstName'] as String,
      lastName: json['lastName'] as String,
      role: json['role'] as String,
      adminSubRole: json['adminSubRole'] as String?,
      canRequest: json['canRequest'] as bool? ?? true,
      canHelp: json['canHelp'] as bool? ?? false,
      bio: json['bio'] as String?,
      profilePhoto: json['profilePhoto'] as String?,
      verified: json['verified'] as bool? ?? false,
      emailVerified: json['emailVerified'] as bool? ?? false,
      phoneVerified: json['phoneVerified'] as bool? ?? false,
      idVerified: json['idVerified'] as bool? ?? false,
      adminTwoFactorEnabled: json['adminTwoFactorEnabled'] as bool? ?? false,
      active: json['active'] as bool? ?? true,
      onboardingCompleted: json['onboardingCompleted'] as bool? ?? false,
      createdAt: json['createdAt'] as String?,
      updatedAt: json['updatedAt'] as String?,
    );

Map<String, dynamic> _$$UserModelImplToJson(_$UserModelImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'email': instance.email,
      'phone': instance.phone,
      'firstName': instance.firstName,
      'lastName': instance.lastName,
      'role': instance.role,
      'adminSubRole': instance.adminSubRole,
      'canRequest': instance.canRequest,
      'canHelp': instance.canHelp,
      'bio': instance.bio,
      'profilePhoto': instance.profilePhoto,
      'verified': instance.verified,
      'emailVerified': instance.emailVerified,
      'phoneVerified': instance.phoneVerified,
      'idVerified': instance.idVerified,
      'adminTwoFactorEnabled': instance.adminTwoFactorEnabled,
      'active': instance.active,
      'onboardingCompleted': instance.onboardingCompleted,
      'createdAt': instance.createdAt,
      'updatedAt': instance.updatedAt,
    };
