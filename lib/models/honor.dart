String formatWithCommas(int value) {
  final isNegative = value < 0;
  final digits = value.abs().toString();
  final formatted = digits.replaceAllMapped(
    RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
    (match) => '${match[1]},',
  );
  return isNegative ? '-$formatted' : formatted;
}

String formatHonorAmount(int amount, String currency) {
  final formatted = formatWithCommas(amount);
  if (currency.toUpperCase() == 'USD') {
    return '\$$formatted';
  }
  return '$formatted원';
}

int _parseInt(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString()) ?? 0;
}

class HonorDonor {
  final int donorNo;
  final String clubName;
  final String memberName;
  final int amount;
  final String currency;
  final String memo;
  final int sortNo;

  const HonorDonor({
    required this.donorNo,
    required this.clubName,
    required this.memberName,
    required this.amount,
    required this.currency,
    required this.memo,
    required this.sortNo,
  });

  factory HonorDonor.fromJson(Map<String, dynamic> json) {
    return HonorDonor(
      donorNo: _parseInt(json['donorNo']),
      clubName: (json['clubName'] ?? '').toString(),
      memberName: (json['memberName'] ?? '').toString(),
      amount: _parseInt(json['amount']),
      currency: (json['currency'] ?? 'KRW').toString(),
      memo: (json['memo'] ?? '').toString(),
      sortNo: _parseInt(json['sortNo']),
    );
  }
}

class HonorClubGroup {
  final String clubName;
  final int memberCount;
  final int totalAmount;
  final List<HonorDonor> members;

  const HonorClubGroup({
    required this.clubName,
    required this.memberCount,
    required this.totalAmount,
    required this.members,
  });

  factory HonorClubGroup.fromJson(Map<String, dynamic> json) {
    final rawMembers = json['members'] as List<dynamic>? ?? const [];
    return HonorClubGroup(
      clubName: (json['clubName'] ?? '미지정').toString(),
      memberCount: _parseInt(json['memberCount']),
      totalAmount: _parseInt(json['totalAmount']),
      members: rawMembers
          .map((e) => HonorDonor.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class HonorDonorResponse {
  final String donorType;
  final String title;
  final String currency;
  final bool hasAmount;
  final int totalMembers;
  final int totalClubs;
  final int totalAmount;
  final List<HonorClubGroup> clubs;

  const HonorDonorResponse({
    required this.donorType,
    required this.title,
    required this.currency,
    required this.hasAmount,
    required this.totalMembers,
    required this.totalClubs,
    required this.totalAmount,
    required this.clubs,
  });

  factory HonorDonorResponse.fromJson(Map<String, dynamic> json) {
    final rawClubs = json['clubs'] as List<dynamic>? ?? const [];
    return HonorDonorResponse(
      donorType: (json['donorType'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      currency: (json['currency'] ?? 'KRW').toString(),
      hasAmount: json['hasAmount'] == true,
      totalMembers: _parseInt(json['totalMembers']),
      totalClubs: _parseInt(json['totalClubs']),
      totalAmount: _parseInt(json['totalAmount']),
      clubs: rawClubs
          .map((e) => HonorClubGroup.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class ConventionSummary {
  final int convNo;
  final String convType;
  final int roundNo;
  final String roundTitle;
  final String? eventYear;
  final String? location;
  final String? sketchContent;
  final int memberCount;
  final int photoCount;
  final String? thumbnailUrl;

  const ConventionSummary({
    required this.convNo,
    required this.convType,
    required this.roundNo,
    required this.roundTitle,
    this.eventYear,
    this.location,
    this.sketchContent,
    required this.memberCount,
    required this.photoCount,
    this.thumbnailUrl,
  });

  factory ConventionSummary.fromJson(Map<String, dynamic> json) {
    return ConventionSummary(
      convNo: _parseInt(json['convNo']),
      convType: (json['convType'] ?? '').toString(),
      roundNo: _parseInt(json['roundNo']),
      roundTitle: (json['roundTitle'] ?? '').toString(),
      eventYear: json['eventYear']?.toString(),
      location: json['location']?.toString(),
      sketchContent: json['sketchContent']?.toString(),
      memberCount: _parseInt(json['memberCount']),
      photoCount: _parseInt(json['photoCount']),
      thumbnailUrl: json['thumbnailUrl']?.toString(),
    );
  }
}

class ConventionPhoto {
  final int photoNo;
  final String url;
  final String? caption;
  final int sortNo;

  const ConventionPhoto({
    required this.photoNo,
    required this.url,
    this.caption,
    required this.sortNo,
  });

  factory ConventionPhoto.fromJson(Map<String, dynamic> json) {
    return ConventionPhoto(
      photoNo: _parseInt(json['photoNo']),
      url: (json['url'] ?? '').toString(),
      caption: json['caption']?.toString(),
      sortNo: _parseInt(json['sortNo']),
    );
  }
}

class ConventionMember {
  final int cmNo;
  final String clubName;
  final String memberName;
  final String? roleTitle;
  final int sortNo;

  const ConventionMember({
    required this.cmNo,
    required this.clubName,
    required this.memberName,
    this.roleTitle,
    required this.sortNo,
  });

  factory ConventionMember.fromJson(Map<String, dynamic> json) {
    return ConventionMember(
      cmNo: _parseInt(json['cmNo']),
      clubName: (json['clubName'] ?? '').toString(),
      memberName: (json['memberName'] ?? '').toString(),
      roleTitle: json['roleTitle']?.toString(),
      sortNo: _parseInt(json['sortNo']),
    );
  }
}

class ConventionDetail {
  final int convNo;
  final String convType;
  final int roundNo;
  final String roundTitle;
  final String? eventYear;
  final String? location;
  final String? sketchContent;
  final List<ConventionPhoto> photos;
  final List<ConventionMember> members;

  const ConventionDetail({
    required this.convNo,
    required this.convType,
    required this.roundNo,
    required this.roundTitle,
    this.eventYear,
    this.location,
    this.sketchContent,
    required this.photos,
    required this.members,
  });

  factory ConventionDetail.fromJson(Map<String, dynamic> json) {
    final rawPhotos = json['photos'] as List<dynamic>? ?? const [];
    final rawMembers = json['members'] as List<dynamic>? ?? const [];
    return ConventionDetail(
      convNo: _parseInt(json['convNo']),
      convType: (json['convType'] ?? '').toString(),
      roundNo: _parseInt(json['roundNo']),
      roundTitle: (json['roundTitle'] ?? '').toString(),
      eventYear: json['eventYear']?.toString(),
      location: json['location']?.toString(),
      sketchContent: json['sketchContent']?.toString(),
      photos: rawPhotos
          .map((e) => ConventionPhoto.fromJson(e as Map<String, dynamic>))
          .toList(),
      members: rawMembers
          .map((e) => ConventionMember.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
