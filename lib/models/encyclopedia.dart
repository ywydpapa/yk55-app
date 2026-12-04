int _toInt(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString()) ?? 0;
}

class EncyclopediaDocSummary {
  final int docNo;
  final int sortNo;
  final String docCategory;
  final String docTitle;
  final int? currentVersionNo;
  final String? versionLabel;
  final String? revisionDate;
  final bool hasContent;
  final int versionCount;

  const EncyclopediaDocSummary({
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

  factory EncyclopediaDocSummary.fromJson(Map<String, dynamic> json) {
    return EncyclopediaDocSummary(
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

class EncyclopediaVersionSummary {
  final int versionNo;
  final String versionLabel;
  final String? revisionDate;
  final String? revisionNote;
  final String status;
  final bool isCurrent;
  final String regDate;

  const EncyclopediaVersionSummary({
    required this.versionNo,
    required this.versionLabel,
    this.revisionDate,
    this.revisionNote,
    required this.status,
    required this.isCurrent,
    required this.regDate,
  });

  factory EncyclopediaVersionSummary.fromJson(Map<String, dynamic> json) {
    return EncyclopediaVersionSummary(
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

class EncyclopediaVersionDetail {
  final int versionNo;
  final String versionLabel;
  final String? revisionDate;
  final String? revisionHistoryText;
  final String? revisionNote;
  final String contentHtml;
  final String status;
  final String regDate;

  const EncyclopediaVersionDetail({
    required this.versionNo,
    required this.versionLabel,
    this.revisionDate,
    this.revisionHistoryText,
    this.revisionNote,
    required this.contentHtml,
    required this.status,
    required this.regDate,
  });

  factory EncyclopediaVersionDetail.fromJson(Map<String, dynamic> json) {
    return EncyclopediaVersionDetail(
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

class EncyclopediaTocEntry {
  final String type;
  final String title;

  const EncyclopediaTocEntry({
    required this.type,
    required this.title,
  });

  factory EncyclopediaTocEntry.fromJson(Map<String, dynamic> json) {
    return EncyclopediaTocEntry(
      type: (json['type'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
    );
  }
}

class EncyclopediaDocDetail {
  final int docNo;
  final int sortNo;
  final String docCategory;
  final String docTitle;
  final int? currentVersionNo;
  final EncyclopediaVersionDetail? activeVersion;
  final List<EncyclopediaTocEntry> toc;
  final List<EncyclopediaVersionSummary> versions;

  const EncyclopediaDocDetail({
    required this.docNo,
    required this.sortNo,
    required this.docCategory,
    required this.docTitle,
    this.currentVersionNo,
    this.activeVersion,
    required this.toc,
    required this.versions,
  });

  factory EncyclopediaDocDetail.fromJson(Map<String, dynamic> json) {
    final activeRaw = json['activeVersion'];
    final tocRaw = json['toc'] as List<dynamic>? ?? const [];
    final versRaw = json['versions'] as List<dynamic>? ?? const [];

    return EncyclopediaDocDetail(
      docNo: _toInt(json['docNo']),
      sortNo: _toInt(json['sortNo']),
      docCategory: (json['docCategory'] ?? '').toString(),
      docTitle: (json['docTitle'] ?? '').toString(),
      currentVersionNo: json['currentVersionNo'] != null
          ? _toInt(json['currentVersionNo'])
          : null,
      activeVersion: activeRaw is Map<String, dynamic>
          ? EncyclopediaVersionDetail.fromJson(activeRaw)
          : null,
      toc: tocRaw
          .map((e) => EncyclopediaTocEntry.fromJson(e as Map<String, dynamic>))
          .toList(),
      versions: versRaw
          .map((e) =>
              EncyclopediaVersionSummary.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
