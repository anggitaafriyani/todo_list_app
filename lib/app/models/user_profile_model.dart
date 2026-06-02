class UserProfileModel {
  final String uid;
  final String displayName;
  final String address;
  final String phone;
  final String photoUrl;

  UserProfileModel({
    required this.uid,
    required this.displayName,
    required this.address,
    required this.phone,
    required this.photoUrl,
  });

  factory UserProfileModel.fromMap(Map<String, dynamic> map, String uid) {
    return UserProfileModel(
      uid: uid,
      displayName: (map['display_name'] as String?) ?? '',
      address: (map['address'] as String?) ?? '',
      phone: (map['phone'] as String?) ?? '',
      photoUrl: (map['photo_url'] as String?) ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'display_name': displayName,
      'address': address,
      'phone': phone,
      'photo_url': photoUrl,
      'updated_at': DateTime.now().toIso8601String(),
    };
  }
}
