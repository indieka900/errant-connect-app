// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

UserModel _$UserModelFromJson(Map<String, dynamic> json) {
  return _UserModel.fromJson(json);
}

/// @nodoc
mixin _$UserModel {
  String get id => throw _privateConstructorUsedError;
  String get email => throw _privateConstructorUsedError;
  String get phone => throw _privateConstructorUsedError;
  String get firstName => throw _privateConstructorUsedError;
  String get lastName => throw _privateConstructorUsedError;
  String get role => throw _privateConstructorUsedError;
  String? get adminSubRole => throw _privateConstructorUsedError;
  bool get canRequest => throw _privateConstructorUsedError;
  bool get canHelp => throw _privateConstructorUsedError;
  String? get bio => throw _privateConstructorUsedError;
  String? get profilePhoto => throw _privateConstructorUsedError;
  bool get verified => throw _privateConstructorUsedError;
  bool get emailVerified => throw _privateConstructorUsedError;
  bool get phoneVerified => throw _privateConstructorUsedError;
  bool get idVerified => throw _privateConstructorUsedError;
  bool get adminTwoFactorEnabled => throw _privateConstructorUsedError;
  bool get active => throw _privateConstructorUsedError;
  bool get onboardingCompleted => throw _privateConstructorUsedError;
  String? get createdAt => throw _privateConstructorUsedError;
  String? get updatedAt => throw _privateConstructorUsedError;

  /// Serializes this UserModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of UserModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $UserModelCopyWith<UserModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $UserModelCopyWith<$Res> {
  factory $UserModelCopyWith(UserModel value, $Res Function(UserModel) then) =
      _$UserModelCopyWithImpl<$Res, UserModel>;
  @useResult
  $Res call(
      {String id,
      String email,
      String phone,
      String firstName,
      String lastName,
      String role,
      String? adminSubRole,
      bool canRequest,
      bool canHelp,
      String? bio,
      String? profilePhoto,
      bool verified,
      bool emailVerified,
      bool phoneVerified,
      bool idVerified,
      bool adminTwoFactorEnabled,
      bool active,
      bool onboardingCompleted,
      String? createdAt,
      String? updatedAt});
}

/// @nodoc
class _$UserModelCopyWithImpl<$Res, $Val extends UserModel>
    implements $UserModelCopyWith<$Res> {
  _$UserModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of UserModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? email = null,
    Object? phone = null,
    Object? firstName = null,
    Object? lastName = null,
    Object? role = null,
    Object? adminSubRole = freezed,
    Object? canRequest = null,
    Object? canHelp = null,
    Object? bio = freezed,
    Object? profilePhoto = freezed,
    Object? verified = null,
    Object? emailVerified = null,
    Object? phoneVerified = null,
    Object? idVerified = null,
    Object? adminTwoFactorEnabled = null,
    Object? active = null,
    Object? onboardingCompleted = null,
    Object? createdAt = freezed,
    Object? updatedAt = freezed,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      email: null == email
          ? _value.email
          : email // ignore: cast_nullable_to_non_nullable
              as String,
      phone: null == phone
          ? _value.phone
          : phone // ignore: cast_nullable_to_non_nullable
              as String,
      firstName: null == firstName
          ? _value.firstName
          : firstName // ignore: cast_nullable_to_non_nullable
              as String,
      lastName: null == lastName
          ? _value.lastName
          : lastName // ignore: cast_nullable_to_non_nullable
              as String,
      role: null == role
          ? _value.role
          : role // ignore: cast_nullable_to_non_nullable
              as String,
      adminSubRole: freezed == adminSubRole
          ? _value.adminSubRole
          : adminSubRole // ignore: cast_nullable_to_non_nullable
              as String?,
      canRequest: null == canRequest
          ? _value.canRequest
          : canRequest // ignore: cast_nullable_to_non_nullable
              as bool,
      canHelp: null == canHelp
          ? _value.canHelp
          : canHelp // ignore: cast_nullable_to_non_nullable
              as bool,
      bio: freezed == bio
          ? _value.bio
          : bio // ignore: cast_nullable_to_non_nullable
              as String?,
      profilePhoto: freezed == profilePhoto
          ? _value.profilePhoto
          : profilePhoto // ignore: cast_nullable_to_non_nullable
              as String?,
      verified: null == verified
          ? _value.verified
          : verified // ignore: cast_nullable_to_non_nullable
              as bool,
      emailVerified: null == emailVerified
          ? _value.emailVerified
          : emailVerified // ignore: cast_nullable_to_non_nullable
              as bool,
      phoneVerified: null == phoneVerified
          ? _value.phoneVerified
          : phoneVerified // ignore: cast_nullable_to_non_nullable
              as bool,
      idVerified: null == idVerified
          ? _value.idVerified
          : idVerified // ignore: cast_nullable_to_non_nullable
              as bool,
      adminTwoFactorEnabled: null == adminTwoFactorEnabled
          ? _value.adminTwoFactorEnabled
          : adminTwoFactorEnabled // ignore: cast_nullable_to_non_nullable
              as bool,
      active: null == active
          ? _value.active
          : active // ignore: cast_nullable_to_non_nullable
              as bool,
      onboardingCompleted: null == onboardingCompleted
          ? _value.onboardingCompleted
          : onboardingCompleted // ignore: cast_nullable_to_non_nullable
              as bool,
      createdAt: freezed == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as String?,
      updatedAt: freezed == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$UserModelImplCopyWith<$Res>
    implements $UserModelCopyWith<$Res> {
  factory _$$UserModelImplCopyWith(
          _$UserModelImpl value, $Res Function(_$UserModelImpl) then) =
      __$$UserModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String email,
      String phone,
      String firstName,
      String lastName,
      String role,
      String? adminSubRole,
      bool canRequest,
      bool canHelp,
      String? bio,
      String? profilePhoto,
      bool verified,
      bool emailVerified,
      bool phoneVerified,
      bool idVerified,
      bool adminTwoFactorEnabled,
      bool active,
      bool onboardingCompleted,
      String? createdAt,
      String? updatedAt});
}

/// @nodoc
class __$$UserModelImplCopyWithImpl<$Res>
    extends _$UserModelCopyWithImpl<$Res, _$UserModelImpl>
    implements _$$UserModelImplCopyWith<$Res> {
  __$$UserModelImplCopyWithImpl(
      _$UserModelImpl _value, $Res Function(_$UserModelImpl) _then)
      : super(_value, _then);

  /// Create a copy of UserModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? email = null,
    Object? phone = null,
    Object? firstName = null,
    Object? lastName = null,
    Object? role = null,
    Object? adminSubRole = freezed,
    Object? canRequest = null,
    Object? canHelp = null,
    Object? bio = freezed,
    Object? profilePhoto = freezed,
    Object? verified = null,
    Object? emailVerified = null,
    Object? phoneVerified = null,
    Object? idVerified = null,
    Object? adminTwoFactorEnabled = null,
    Object? active = null,
    Object? onboardingCompleted = null,
    Object? createdAt = freezed,
    Object? updatedAt = freezed,
  }) {
    return _then(_$UserModelImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      email: null == email
          ? _value.email
          : email // ignore: cast_nullable_to_non_nullable
              as String,
      phone: null == phone
          ? _value.phone
          : phone // ignore: cast_nullable_to_non_nullable
              as String,
      firstName: null == firstName
          ? _value.firstName
          : firstName // ignore: cast_nullable_to_non_nullable
              as String,
      lastName: null == lastName
          ? _value.lastName
          : lastName // ignore: cast_nullable_to_non_nullable
              as String,
      role: null == role
          ? _value.role
          : role // ignore: cast_nullable_to_non_nullable
              as String,
      adminSubRole: freezed == adminSubRole
          ? _value.adminSubRole
          : adminSubRole // ignore: cast_nullable_to_non_nullable
              as String?,
      canRequest: null == canRequest
          ? _value.canRequest
          : canRequest // ignore: cast_nullable_to_non_nullable
              as bool,
      canHelp: null == canHelp
          ? _value.canHelp
          : canHelp // ignore: cast_nullable_to_non_nullable
              as bool,
      bio: freezed == bio
          ? _value.bio
          : bio // ignore: cast_nullable_to_non_nullable
              as String?,
      profilePhoto: freezed == profilePhoto
          ? _value.profilePhoto
          : profilePhoto // ignore: cast_nullable_to_non_nullable
              as String?,
      verified: null == verified
          ? _value.verified
          : verified // ignore: cast_nullable_to_non_nullable
              as bool,
      emailVerified: null == emailVerified
          ? _value.emailVerified
          : emailVerified // ignore: cast_nullable_to_non_nullable
              as bool,
      phoneVerified: null == phoneVerified
          ? _value.phoneVerified
          : phoneVerified // ignore: cast_nullable_to_non_nullable
              as bool,
      idVerified: null == idVerified
          ? _value.idVerified
          : idVerified // ignore: cast_nullable_to_non_nullable
              as bool,
      adminTwoFactorEnabled: null == adminTwoFactorEnabled
          ? _value.adminTwoFactorEnabled
          : adminTwoFactorEnabled // ignore: cast_nullable_to_non_nullable
              as bool,
      active: null == active
          ? _value.active
          : active // ignore: cast_nullable_to_non_nullable
              as bool,
      onboardingCompleted: null == onboardingCompleted
          ? _value.onboardingCompleted
          : onboardingCompleted // ignore: cast_nullable_to_non_nullable
              as bool,
      createdAt: freezed == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as String?,
      updatedAt: freezed == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$UserModelImpl implements _UserModel {
  const _$UserModelImpl(
      {required this.id,
      required this.email,
      required this.phone,
      required this.firstName,
      required this.lastName,
      required this.role,
      this.adminSubRole,
      this.canRequest = true,
      this.canHelp = false,
      this.bio,
      this.profilePhoto,
      this.verified = false,
      this.emailVerified = false,
      this.phoneVerified = false,
      this.idVerified = false,
      this.adminTwoFactorEnabled = false,
      this.active = true,
      this.onboardingCompleted = false,
      this.createdAt,
      this.updatedAt});

  factory _$UserModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$UserModelImplFromJson(json);

  @override
  final String id;
  @override
  final String email;
  @override
  final String phone;
  @override
  final String firstName;
  @override
  final String lastName;
  @override
  final String role;
  @override
  final String? adminSubRole;
  @override
  @JsonKey()
  final bool canRequest;
  @override
  @JsonKey()
  final bool canHelp;
  @override
  final String? bio;
  @override
  final String? profilePhoto;
  @override
  @JsonKey()
  final bool verified;
  @override
  @JsonKey()
  final bool emailVerified;
  @override
  @JsonKey()
  final bool phoneVerified;
  @override
  @JsonKey()
  final bool idVerified;
  @override
  @JsonKey()
  final bool adminTwoFactorEnabled;
  @override
  @JsonKey()
  final bool active;
  @override
  @JsonKey()
  final bool onboardingCompleted;
  @override
  final String? createdAt;
  @override
  final String? updatedAt;

  @override
  String toString() {
    return 'UserModel(id: $id, email: $email, phone: $phone, firstName: $firstName, lastName: $lastName, role: $role, adminSubRole: $adminSubRole, canRequest: $canRequest, canHelp: $canHelp, bio: $bio, profilePhoto: $profilePhoto, verified: $verified, emailVerified: $emailVerified, phoneVerified: $phoneVerified, idVerified: $idVerified, adminTwoFactorEnabled: $adminTwoFactorEnabled, active: $active, onboardingCompleted: $onboardingCompleted, createdAt: $createdAt, updatedAt: $updatedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$UserModelImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.email, email) || other.email == email) &&
            (identical(other.phone, phone) || other.phone == phone) &&
            (identical(other.firstName, firstName) ||
                other.firstName == firstName) &&
            (identical(other.lastName, lastName) ||
                other.lastName == lastName) &&
            (identical(other.role, role) || other.role == role) &&
            (identical(other.adminSubRole, adminSubRole) ||
                other.adminSubRole == adminSubRole) &&
            (identical(other.canRequest, canRequest) ||
                other.canRequest == canRequest) &&
            (identical(other.canHelp, canHelp) || other.canHelp == canHelp) &&
            (identical(other.bio, bio) || other.bio == bio) &&
            (identical(other.profilePhoto, profilePhoto) ||
                other.profilePhoto == profilePhoto) &&
            (identical(other.verified, verified) ||
                other.verified == verified) &&
            (identical(other.emailVerified, emailVerified) ||
                other.emailVerified == emailVerified) &&
            (identical(other.phoneVerified, phoneVerified) ||
                other.phoneVerified == phoneVerified) &&
            (identical(other.idVerified, idVerified) ||
                other.idVerified == idVerified) &&
            (identical(other.adminTwoFactorEnabled, adminTwoFactorEnabled) ||
                other.adminTwoFactorEnabled == adminTwoFactorEnabled) &&
            (identical(other.active, active) || other.active == active) &&
            (identical(other.onboardingCompleted, onboardingCompleted) ||
                other.onboardingCompleted == onboardingCompleted) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hashAll([
        runtimeType,
        id,
        email,
        phone,
        firstName,
        lastName,
        role,
        adminSubRole,
        canRequest,
        canHelp,
        bio,
        profilePhoto,
        verified,
        emailVerified,
        phoneVerified,
        idVerified,
        adminTwoFactorEnabled,
        active,
        onboardingCompleted,
        createdAt,
        updatedAt
      ]);

  /// Create a copy of UserModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$UserModelImplCopyWith<_$UserModelImpl> get copyWith =>
      __$$UserModelImplCopyWithImpl<_$UserModelImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$UserModelImplToJson(
      this,
    );
  }
}

abstract class _UserModel implements UserModel {
  const factory _UserModel(
      {required final String id,
      required final String email,
      required final String phone,
      required final String firstName,
      required final String lastName,
      required final String role,
      final String? adminSubRole,
      final bool canRequest,
      final bool canHelp,
      final String? bio,
      final String? profilePhoto,
      final bool verified,
      final bool emailVerified,
      final bool phoneVerified,
      final bool idVerified,
      final bool adminTwoFactorEnabled,
      final bool active,
      final bool onboardingCompleted,
      final String? createdAt,
      final String? updatedAt}) = _$UserModelImpl;

  factory _UserModel.fromJson(Map<String, dynamic> json) =
      _$UserModelImpl.fromJson;

  @override
  String get id;
  @override
  String get email;
  @override
  String get phone;
  @override
  String get firstName;
  @override
  String get lastName;
  @override
  String get role;
  @override
  String? get adminSubRole;
  @override
  bool get canRequest;
  @override
  bool get canHelp;
  @override
  String? get bio;
  @override
  String? get profilePhoto;
  @override
  bool get verified;
  @override
  bool get emailVerified;
  @override
  bool get phoneVerified;
  @override
  bool get idVerified;
  @override
  bool get adminTwoFactorEnabled;
  @override
  bool get active;
  @override
  bool get onboardingCompleted;
  @override
  String? get createdAt;
  @override
  String? get updatedAt;

  /// Create a copy of UserModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$UserModelImplCopyWith<_$UserModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
