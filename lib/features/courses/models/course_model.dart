class CourseModel {
  final String id;
  final String userId;
  final String name;
  final String? lecturer;
  final String? room;
  final String colorHex;
  final DateTime createdAt;

  CourseModel({
    required this.id,
    required this.userId,
    required this.name,
    this.lecturer,
    this.room,
    this.colorHex = '#8E7AB5',
    required this.createdAt,
  });

  factory CourseModel.fromJson(Map<String, dynamic> json) {
    return CourseModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      name: json['name'] as String,
      lecturer: json['lecturer'] as String?,
      room: json['room'] as String?,
      colorHex: json['color_hex'] as String? ?? '#8E7AB5',
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'lecturer': lecturer,
      'room': room,
      'color_hex': colorHex,
    };
  }
}
