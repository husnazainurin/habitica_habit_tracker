import 'dart:convert';
import 'dart:typed_data';

class ProfileUpdate {
  const ProfileUpdate({
    this.nickname = 'User Nickname',
    this.fullName = 'User Full Name',
    this.bio = 'Wanna keep healthy and strong',
    this.gender = 'Male',
    this.heightCm = '180',
    this.weightKg = '75',
    this.age = '28',
    this.profileImageBytes,
  });

  final String nickname;
  final String fullName;
  final String bio;
  final String gender;
  final String heightCm;
  final String weightKg;
  final String age;
  final Uint8List? profileImageBytes;

  static const List<String> genderOptions = ['Female', 'Male'];

  Map<String, dynamic> toJson() => {
        'nickname': nickname,
        'fullName': fullName,
        'bio': bio,
        'gender': gender,
        'heightCm': heightCm,
        'weightKg': weightKg,
        'age': age,
        'profileImageBase64':
            profileImageBytes != null ? base64Encode(profileImageBytes!) : null,
      };

  factory ProfileUpdate.fromJson(Map<String, dynamic> json) {
    final rawImage = json['profileImageBase64'] as String?;
    return ProfileUpdate(
      nickname: json['nickname'] as String? ?? 'User Nickname',
      fullName: json['fullName'] as String? ?? 'User Full Name',
      bio: json['bio'] as String? ?? 'Wanna keep healthy and strong',
      gender: json['gender'] as String? ?? 'Male',
      heightCm: json['heightCm'] as String? ?? '180',
      weightKg: json['weightKg'] as String? ?? '75',
      age: json['age'] as String? ?? '28',
      profileImageBytes: (rawImage != null && rawImage.isNotEmpty)
          ? base64Decode(rawImage)
          : null,
    );
  }
}