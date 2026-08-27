class PromptModel {
  final String id;
  final String title;
  final String description;
  final String category;
  final List<String> tags;
  final String image;
  int likes;
  int copies;
  final String prompt;

  PromptModel({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.tags,
    required this.image,
    required this.likes,
    required this.copies,
    required this.prompt,
  });

  factory PromptModel.fromJson(Map<String, dynamic> json) {
    return PromptModel(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      category: json['category'] as String,
      tags: List<String>.from(json['tags'] as List),
      image: json['image'] as String,
      likes: json['likes'] as int,
      copies: json['copies'] as int,
      prompt: json['prompt'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'tags': tags,
      'image': image,
      'likes': likes,
      'copies': copies,
      'prompt': prompt,
    };
  }

  PromptModel copyWith({
    String? id,
    String? title,
    String? description,
    String? category,
    List<String>? tags,
    String? image,
    int? likes,
    int? copies,
    String? prompt,
  }) {
    return PromptModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      tags: tags ?? this.tags,
      image: image ?? this.image,
      likes: likes ?? this.likes,
      copies: copies ?? this.copies,
      prompt: prompt ?? this.prompt,
    );
  }
}
