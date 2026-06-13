


class DholappModel {
  final String id;
  final String title;         // ← changed from 'birthday' to 'title'
  final String description;
  final String details;
  final String imageUrl;

  DholappModel({
    required this.id,
    required this.title,
    required this.description,
    required this.details,
    required this.imageUrl,
  });

  factory DholappModel.fromJson(Map<String, dynamic> json) {
    return DholappModel(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? json['birthday']?.toString() ?? '', // fallback support
      description: json['description']?.toString() ?? '',
      details: json['details']?.toString() ?? '',
      imageUrl: json['image_url']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'details': details,
      'image_url': imageUrl,
    };
  }

  bool get isValid =>
      id.isNotEmpty &&
      title.isNotEmpty &&
      description.isNotEmpty &&
      details.isNotEmpty &&
      imageUrl.isNotEmpty;
}

  