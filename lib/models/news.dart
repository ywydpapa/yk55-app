int _toInt(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString()) ?? 0;
}

bool _toBool(dynamic value) {
  if (value is bool) return value;
  if (value is num) return value != 0;
  final s = (value ?? '').toString().trim().toLowerCase();
  return s == 'true' || s == '1' || s == 'y';
}

String? _cleanNullableString(dynamic value) {
  if (value == null) return null;
  final s = value.toString().trim();
  if (s.isEmpty || s.toLowerCase() == 'none' || s.toLowerCase() == 'null') {
    return null;
  }
  return s;
}

class NewsItem {
  static const List<String> defaultCategories = [
    '전체',
    '지구소식',
    '클럽소식',
    '봉사활동',
    '국제본부',
    '행사안내',
    '언론보도',
  ];

  final int newsNo;
  final String category;
  final String title;
  final String? summary;
  final String? contentHtml;
  final String? thumbnailUrl;
  final String? sourceName;
  final String? sourceUrl;
  final String publishedDate;
  final bool isPinned;
  final String status;
  final int viewCount;
  final String? authorName;
  final String regDate;
  final String modDate;

  const NewsItem({
    required this.newsNo,
    required this.category,
    required this.title,
    this.summary,
    this.contentHtml,
    this.thumbnailUrl,
    this.sourceName,
    this.sourceUrl,
    required this.publishedDate,
    this.isPinned = false,
    this.status = 'PUBLISHED',
    this.viewCount = 0,
    this.authorName,
    this.regDate = '',
    this.modDate = '',
  });

  factory NewsItem.fromJson(Map<String, dynamic> json) {
    final category = _cleanNullableString(json['category']) ?? '지구소식';
    final title = _cleanNullableString(json['title']) ?? '';
    final publishedDate = _cleanNullableString(json['publishedDate']) ?? '';
    final status = _cleanNullableString(json['status']) ?? 'PUBLISHED';

    return NewsItem(
      newsNo: _toInt(json['newsNo']),
      category: category,
      title: title,
      summary: _cleanNullableString(json['summary']),
      contentHtml: _cleanNullableString(json['contentHtml']),
      thumbnailUrl: _cleanNullableString(json['thumbnailUrl']),
      sourceName: _cleanNullableString(json['sourceName']),
      sourceUrl: _cleanNullableString(json['sourceUrl']),
      publishedDate: publishedDate,
      isPinned: _toBool(json['isPinned']),
      status: status,
      viewCount: _toInt(json['viewCount']),
      authorName: _cleanNullableString(json['authorName']),
      regDate: _cleanNullableString(json['regDate']) ?? '',
      modDate: _cleanNullableString(json['modDate']) ?? '',
    );
  }
}
