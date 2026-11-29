class UserProfile {
  final String id;
  final String fullName;
  final String? university;
  final String? major;
  final int semester;
  final String? avatarUrl;

  UserProfile({
    required this.id,
    required this.fullName,
    this.university,
    this.major,
    this.semester = 1,
    this.avatarUrl,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as String,
      fullName: json['full_name'] as String? ?? 'Mahasiswa',
      university: json['university'] as String?,
      major: json['major'] as String?,
      semester: json['semester'] as int? ?? 1,
      avatarUrl: json['avatar_url'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': fullName,
      'university': university,
      'major': major,
      'semester': semester,
      'avatar_url': avatarUrl,
      'updated_at': DateTime.now().toIso8601String(),
    };
  }
}
