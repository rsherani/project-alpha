class NewsModel {
  final String title;
  final String description;
  final String imageUrl;
  final String source;
  final String publishedAt;
  final String articleUrl;

  const NewsModel({
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.source,
    required this.publishedAt,
    required this.articleUrl,
  });

  factory NewsModel.fromJson(Map<String, dynamic> json) {
    return NewsModel(
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      imageUrl: json['imageUrl']?.toString() ?? '',
      source: json['source']?.toString() ?? '',
      publishedAt: json['publishedAt']?.toString() ?? '',
      articleUrl: json['articleUrl']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'imageUrl': imageUrl,
      'source': source,
      'publishedAt': publishedAt,
      'articleUrl': articleUrl,
    };
  }

  NewsModel copyWith({
    String? title,
    String? description,
    String? imageUrl,
    String? source,
    String? publishedAt,
    String? articleUrl,
  }) {
    return NewsModel(
      title: title ?? this.title,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      source: source ?? this.source,
      publishedAt: publishedAt ?? this.publishedAt,
      articleUrl: articleUrl ?? this.articleUrl,
    );
  }
}
