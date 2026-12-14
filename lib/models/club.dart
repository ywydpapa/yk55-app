class Club {
  final int clubNo;
  final int clubCno;
  final String clubName;
  final String? clubNameEng;
  final String? clubNameCn;
  final String? clubEstdate;
  final String? clubAddr;
  final String? clubTel;
  final String? clubFax;
  final String? clubEmail;
  final String? clubSNS;
  final int? sponsorClubNo;
  final String? sponsorClubName;
  final int memberCount;

  const Club({
    required this.clubNo,
    required this.clubCno,
    required this.clubName,
    this.clubNameEng,
    this.clubNameCn,
    this.clubEstdate,
    this.clubAddr,
    this.clubTel,
    this.clubFax,
    this.clubEmail,
    this.clubSNS,
    this.sponsorClubNo,
    this.sponsorClubName,
    this.memberCount = 0,
  });

  static String? cleanText(dynamic value) {
    if (value == null) return null;
    final text = '$value'.trim();
    if (text.isEmpty || text.toLowerCase() == 'none') return null;
    return text;
  }

  static int parseInt(dynamic value, [int fallback = 0]) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse('${value ?? ''}') ?? fallback;
  }

  static int? parseNullableInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse('$value');
  }

  factory Club.fromJson(Map<String, dynamic> json) {
    return Club(
      clubNo: parseInt(json['clubNo']),
      clubCno: parseInt(json['clubCno']),
      clubName: '${json['clubName'] ?? ''}'.trim(),
      clubNameEng: cleanText(json['clubNameEng']),
      clubNameCn: cleanText(json['clubNameCn']),
      clubEstdate: cleanText(json['clubEstdate']),
      clubAddr: cleanText(json['clubAddr']),
      clubTel: cleanText(json['clubTel']),
      clubFax: cleanText(json['clubFax']),
      clubEmail: cleanText(json['clubEmail']),
      clubSNS: cleanText(json['clubSNS']),
      sponsorClubNo: parseNullableInt(json['sponsorClubNo']),
      sponsorClubName: cleanText(json['sponsorClubName']),
      memberCount: parseInt(json['memberCount']),
    );
  }

  int get displayNumber => clubCno > 0 ? clubCno : clubNo;
}

class ClubOfficer {
  final String role;
  final int? memberNo;
  final String memberName;
  final String? photoUrl;

  const ClubOfficer({
    required this.role,
    this.memberNo,
    required this.memberName,
    this.photoUrl,
  });

  factory ClubOfficer.fromJson(Map<String, dynamic> json) {
    return ClubOfficer(
      role: Club.cleanText(json['role']) ?? '',
      memberNo: Club.parseNullableInt(json['memberNo']),
      memberName: Club.cleanText(json['memberName']) ?? '',
      photoUrl: Club.cleanText(json['photoUrl']),
    );
  }
}

class ClubExecutive {
  final int periodNo;
  final String periodTitle;
  final bool isExact55;
  final String? slogan;
  final List<ClubOfficer> officers;

  const ClubExecutive({
    required this.periodNo,
    required this.periodTitle,
    required this.isExact55,
    this.slogan,
    this.officers = const [],
  });

  factory ClubExecutive.fromJson(Map<String, dynamic> json) {
    final rawOfficers = json['officers'] as List<dynamic>? ?? const [];
    return ClubExecutive(
      periodNo: Club.parseInt(json['periodNo']),
      periodTitle: Club.cleanText(json['periodTitle']) ?? '',
      isExact55: json['isExact55'] == true,
      slogan: Club.cleanText(json['slogan']),
      officers: rawOfficers
          .map((e) => ClubOfficer.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class ClubMember {
  final int memberNo;
  final String memberName;
  final String? memberNameEng;
  final String? memberNameCn;
  final String? memberEntdate;
  final String memberStatus;
  final String? role55;
  final String? photoUrl;

  const ClubMember({
    required this.memberNo,
    required this.memberName,
    this.memberNameEng,
    this.memberNameCn,
    this.memberEntdate,
    this.memberStatus = 'ACTIV',
    this.role55,
    this.photoUrl,
  });

  factory ClubMember.fromJson(Map<String, dynamic> json) {
    final memberNo = Club.parseInt(json['memberNo']);
    final rawPhotoUrl = Club.cleanText(json['photoUrl']);
    return ClubMember(
      memberNo: memberNo,
      memberName: Club.cleanText(json['memberName']) ?? '',
      memberNameEng: Club.cleanText(json['memberNameEng']),
      memberNameCn: Club.cleanText(json['memberNameCn']),
      memberEntdate: Club.cleanText(json['memberEntdate']),
      memberStatus: Club.cleanText(json['memberStatus']) ?? 'ACTIV',
      role55: Club.cleanText(json['role55']),
      photoUrl:
          rawPhotoUrl ?? (memberNo > 0 ? '/api/member_photo/$memberNo/56' : null),
    );
  }
}

class ClubServiceItem {
  final int eventNo;
  final int? periodNo;
  final String? periodTitle;
  final String eventTitle;
  final String? eventTitleEng;
  final String eventType;
  final String? eventFrom;
  final String? eventTo;
  final int eventCost;
  final String? locationName;

  const ClubServiceItem({
    required this.eventNo,
    this.periodNo,
    this.periodTitle,
    required this.eventTitle,
    this.eventTitleEng,
    this.eventType = 'CLUBE',
    this.eventFrom,
    this.eventTo,
    this.eventCost = 0,
    this.locationName,
  });

  factory ClubServiceItem.fromJson(Map<String, dynamic> json) {
    return ClubServiceItem(
      eventNo: Club.parseInt(json['eventNo']),
      periodNo: Club.parseNullableInt(json['periodNo']),
      periodTitle: Club.cleanText(json['periodTitle']),
      eventTitle: Club.cleanText(json['eventTitle']) ?? '',
      eventTitleEng: Club.cleanText(json['eventTitleEng']),
      eventType: Club.cleanText(json['eventType']) ?? 'CLUBE',
      eventFrom: Club.cleanText(json['eventFrom']),
      eventTo: Club.cleanText(json['eventTo']),
      eventCost: Club.parseInt(json['eventCost']),
      locationName: Club.cleanText(json['locationName']),
    );
  }
}

class ClubHistoryItem {
  final int historyNo;
  final int clubNo;
  final int? periodNo;
  final String? periodTitle;
  final String? historyDate;
  final String category;
  final String title;
  final String? content;

  const ClubHistoryItem({
    required this.historyNo,
    required this.clubNo,
    this.periodNo,
    this.periodTitle,
    this.historyDate,
    this.category = '주요이력',
    required this.title,
    this.content,
  });

  factory ClubHistoryItem.fromJson(Map<String, dynamic> json) {
    return ClubHistoryItem(
      historyNo: Club.parseInt(json['historyNo']),
      clubNo: Club.parseInt(json['clubNo']),
      periodNo: Club.parseNullableInt(json['periodNo']),
      periodTitle: Club.cleanText(json['periodTitle']),
      historyDate: Club.cleanText(json['historyDate']),
      category: Club.cleanText(json['category']) ?? '주요이력',
      title: Club.cleanText(json['title']) ?? '',
      content: Club.cleanText(json['content']),
    );
  }
}

class ClubStaffHistoryItem {
  final int periodNo;
  final String periodTitle;
  final String? slogan;
  final String? chairmanName;
  final String? vice1stName;
  final String? vice2ndName;
  final String? vice3rdName;
  final String? secretaryName;
  final String? treasureName;
  final String? lionsteamerName;
  final String? tailtName;

  const ClubStaffHistoryItem({
    required this.periodNo,
    required this.periodTitle,
    this.slogan,
    this.chairmanName,
    this.vice1stName,
    this.vice2ndName,
    this.vice3rdName,
    this.secretaryName,
    this.treasureName,
    this.lionsteamerName,
    this.tailtName,
  });

  factory ClubStaffHistoryItem.fromJson(Map<String, dynamic> json) {
    return ClubStaffHistoryItem(
      periodNo: Club.parseInt(json['periodNo']),
      periodTitle: Club.cleanText(json['periodTitle']) ?? '',
      slogan: Club.cleanText(json['slogan']),
      chairmanName: Club.cleanText(json['chairmanName']),
      vice1stName: Club.cleanText(json['vice1stName']),
      vice2ndName: Club.cleanText(json['vice2ndName']),
      vice3rdName: Club.cleanText(json['vice3rdName']),
      secretaryName: Club.cleanText(json['secretaryName']),
      treasureName: Club.cleanText(json['treasureName']),
      lionsteamerName: Club.cleanText(json['lionsteamerName']),
      tailtName: Club.cleanText(json['tailtName']),
    );
  }
}

class ClubDistrictOfficerItem {
  static const Set<String> excludedPastRankTitles = {
    '전지구총재',
    '전총재',
    '직전지구총재',
    '직전총재',
    '전총장',
    '전감사',
    '전국제회장',
  };

  static bool isExcludedPastRank(String rankTitle) {
    return excludedPastRankTitles.contains(rankTitle.trim());
  }

  final int periodNo;
  final String periodTitle;
  final String rankTitle;
  final int? memberNo;
  final String memberName;
  final String? photoUrl;

  const ClubDistrictOfficerItem({
    required this.periodNo,
    required this.periodTitle,
    required this.rankTitle,
    this.memberNo,
    required this.memberName,
    this.photoUrl,
  });

  factory ClubDistrictOfficerItem.fromJson(Map<String, dynamic> json) {
    final periodNo = Club.parseInt(json['periodNo']);
    final memberNo = Club.parseNullableInt(json['memberNo']);
    final rawPhotoUrl = Club.cleanText(json['photoUrl']);
    final fallbackPeriod = periodNo > 0 ? periodNo : 56;
    return ClubDistrictOfficerItem(
      periodNo: periodNo,
      periodTitle: Club.cleanText(json['periodTitle']) ?? '',
      rankTitle: Club.cleanText(json['rankTitle']) ?? '',
      memberNo: memberNo,
      memberName: Club.cleanText(json['memberName']) ?? '',
      photoUrl: rawPhotoUrl ??
          (memberNo != null && memberNo > 0
              ? '/api/member_photo/$memberNo/$fallbackPeriod'
              : null),
    );
  }
}

class ClubDetailBundle {
  final Club club;
  final ClubExecutive? executive55;
  final List<ClubMember> members;
  final List<ClubServiceItem> services;
  final List<ClubHistoryItem> histories;
  final List<ClubStaffHistoryItem> staffHistory;
  final List<ClubDistrictOfficerItem> districtOfficers;

  const ClubDetailBundle({
    required this.club,
    this.executive55,
    this.members = const [],
    this.services = const [],
    this.histories = const [],
    this.staffHistory = const [],
    this.districtOfficers = const [],
  });

  factory ClubDetailBundle.fromJson(Map<String, dynamic> json) {
    final execRaw = json['executive55'] as Map<String, dynamic>?;
    final membersRaw = json['members'] as List<dynamic>? ?? const [];
    final servicesRaw = json['services'] as List<dynamic>? ?? const [];
    final historiesRaw = json['histories'] as List<dynamic>? ?? const [];
    final staffRaw = json['staffHistory'] as List<dynamic>? ?? const [];
    final distRaw = json['districtOfficers'] as List<dynamic>? ?? const [];

    return ClubDetailBundle(
      club: Club.fromJson((json['club'] as Map<String, dynamic>?) ?? const {}),
      executive55: execRaw != null ? ClubExecutive.fromJson(execRaw) : null,
      members: membersRaw
          .map((e) => ClubMember.fromJson(e as Map<String, dynamic>))
          .toList(),
      services: servicesRaw
          .map((e) => ClubServiceItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      histories: historiesRaw
          .map((e) => ClubHistoryItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      staffHistory: staffRaw
          .map((e) => ClubStaffHistoryItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      districtOfficers: distRaw
          .map((e) =>
              ClubDistrictOfficerItem.fromJson(e as Map<String, dynamic>))
          .where((item) =>
              !ClubDistrictOfficerItem.isExcludedPastRank(item.rankTitle))
          .toList(),
    );
  }
}

String formatClubKrw(int amount) {
  final str = amount.toString();
  final formatted = str.replaceAllMapped(
    RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
    (m) => '${m[1]},',
  );
  return '$formatted원';
}
