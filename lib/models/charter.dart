int _toInt(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString()) ?? 0;
}

class CharterDocSummary {
  final int docNo;
  final int sortNo;
  final String docCategory;
  final String docTitle;
  final int? currentVersionNo;
  final String? versionLabel;
  final String? revisionDate;
  final bool hasContent;
  final int versionCount;

  const CharterDocSummary({
    required this.docNo,
    required this.sortNo,
    required this.docCategory,
    required this.docTitle,
    this.currentVersionNo,
    this.versionLabel,
    this.revisionDate,
    this.hasContent = false,
    this.versionCount = 0,
  });

  factory CharterDocSummary.fromJson(Map<String, dynamic> json) {
    return CharterDocSummary(
      docNo: _toInt(json['docNo']),
      sortNo: _toInt(json['sortNo']),
      docCategory: (json['docCategory'] ?? '').toString(),
      docTitle: (json['docTitle'] ?? '').toString(),
      currentVersionNo: json['currentVersionNo'] != null
          ? _toInt(json['currentVersionNo'])
          : null,
      versionLabel: json['versionLabel']?.toString(),
      revisionDate: json['revisionDate']?.toString(),
      hasContent: json['hasContent'] == true,
      versionCount: _toInt(json['versionCount']),
    );
  }
}

class CharterVersionSummary {
  final int versionNo;
  final String versionLabel;
  final String? revisionDate;
  final String? revisionNote;
  final String status;
  final bool isCurrent;
  final String regDate;

  const CharterVersionSummary({
    required this.versionNo,
    required this.versionLabel,
    this.revisionDate,
    this.revisionNote,
    required this.status,
    required this.isCurrent,
    required this.regDate,
  });

  factory CharterVersionSummary.fromJson(Map<String, dynamic> json) {
    return CharterVersionSummary(
      versionNo: _toInt(json['versionNo']),
      versionLabel: (json['versionLabel'] ?? '').toString(),
      revisionDate: json['revisionDate']?.toString(),
      revisionNote: json['revisionNote']?.toString(),
      status: (json['status'] ?? 'PUBLISHED').toString(),
      isCurrent: json['isCurrent'] == true,
      regDate: (json['regDate'] ?? '').toString(),
    );
  }
}

class CharterVersionDetail {
  final int versionNo;
  final String versionLabel;
  final String? revisionDate;
  final String? revisionHistoryText;
  final String? revisionNote;
  final String contentHtml;
  final String status;
  final String regDate;

  const CharterVersionDetail({
    required this.versionNo,
    required this.versionLabel,
    this.revisionDate,
    this.revisionHistoryText,
    this.revisionNote,
    required this.contentHtml,
    required this.status,
    required this.regDate,
  });

  factory CharterVersionDetail.fromJson(Map<String, dynamic> json) {
    return CharterVersionDetail(
      versionNo: _toInt(json['versionNo']),
      versionLabel: (json['versionLabel'] ?? '').toString(),
      revisionDate: json['revisionDate']?.toString(),
      revisionHistoryText: json['revisionHistoryText']?.toString(),
      revisionNote: json['revisionNote']?.toString(),
      contentHtml: (json['contentHtml'] ?? '').toString(),
      status: (json['status'] ?? 'PUBLISHED').toString(),
      regDate: (json['regDate'] ?? '').toString(),
    );
  }
}

class CharterTocEntry {
  final String type;
  final String title;

  const CharterTocEntry({
    required this.type,
    required this.title,
  });

  factory CharterTocEntry.fromJson(Map<String, dynamic> json) {
    return CharterTocEntry(
      type: (json['type'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
    );
  }
}

class CharterDocDetail {
  final int docNo;
  final int sortNo;
  final String docCategory;
  final String docTitle;
  final int? currentVersionNo;
  final CharterVersionDetail? activeVersion;
  final List<CharterTocEntry> toc;
  final List<CharterVersionSummary> versions;

  const CharterDocDetail({
    required this.docNo,
    required this.sortNo,
    required this.docCategory,
    required this.docTitle,
    this.currentVersionNo,
    this.activeVersion,
    required this.toc,
    required this.versions,
  });

  factory CharterDocDetail.fromJson(Map<String, dynamic> json) {
    final activeRaw = json['activeVersion'];
    final tocRaw = json['toc'] as List<dynamic>? ?? const [];
    final versRaw = json['versions'] as List<dynamic>? ?? const [];

    return CharterDocDetail(
      docNo: _toInt(json['docNo']),
      sortNo: _toInt(json['sortNo']),
      docCategory: (json['docCategory'] ?? '').toString(),
      docTitle: (json['docTitle'] ?? '').toString(),
      currentVersionNo: json['currentVersionNo'] != null
          ? _toInt(json['currentVersionNo'])
          : null,
      activeVersion: activeRaw is Map<String, dynamic>
          ? CharterVersionDetail.fromJson(activeRaw)
          : null,
      toc: tocRaw
          .map((e) => CharterTocEntry.fromJson(e as Map<String, dynamic>))
          .toList(),
      versions: versRaw
          .map((e) => CharterVersionSummary.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
