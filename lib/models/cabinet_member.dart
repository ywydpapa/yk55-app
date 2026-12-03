class CabinetMember {
  final int dstaffNo;
  final int periodNo;
  final int memberNo;
  final String memberName;
  final String clubName;
  final String rankTitle;
  final int rankNo;
  final int sortNo;
  final String? photoUrl;

  CabinetMember({
    required this.dstaffNo,
    required this.periodNo,
    required this.memberNo,
    required this.memberName,
    required this.clubName,
    required this.rankTitle,
    required this.rankNo,
    required this.sortNo,
    this.photoUrl,
  });

  factory CabinetMember.fromJson(Map<String, dynamic> json) {
    return CabinetMember(
      dstaffNo: json['dstaffNo'] is int ? json['dstaffNo'] : int.tryParse('${json['dstaffNo']}') ?? 0,
      periodNo: json['periodNo'] is int ? json['periodNo'] : int.tryParse('${json['periodNo']}') ?? 0,
      memberNo: json['memberNo'] is int ? json['memberNo'] : int.tryParse('${json['memberNo']}') ?? 0,
      memberName: json['memberName'] ?? '',
      clubName: json['clubName'] ?? '소속 없음',
      rankTitle: json['rankTitle'] ?? '',
      rankNo: json['rankNo'] is int ? json['rankNo'] : int.tryParse('${json['rankNo']}') ?? 0,
      sortNo: json['sortNo'] is int ? json['sortNo'] : int.tryParse('${json['sortNo']}') ?? 100,
      photoUrl: json['photoUrl'],
    );
  }

  /// Tier grouping weight for UI display matching web layout
  int get tierOrder {
    switch (rankTitle) {
      case '지구총재':
        return 1;
      case '직전지구총재':
        return 2;
      case '지구1부총재':
      case '지구2부총재':
      case '지구 제1부총재':
      case '지구 제2부총재':
        return 3;
      case '사무총장':
      case '재무총장':
      case '기획총장':
        return 4;
      case '수석부총장':
        return 5;
      case '사무부총장':
      case '재무부총장':
        return 6;
      default:
        return 7;
    }
  }

  /// Fine-grained display order within the same tier
  int get roleOrder {
    switch (rankTitle) {
      case '지구총재':
        return 1;
      case '직전지구총재':
        return 2;
      case '지구1부총재':
      case '지구 제1부총재':
        return 3;
      case '지구2부총재':
      case '지구 제2부총재':
        return 4;
      case '사무총장':
        return 5;
      case '재무총장':
        return 6;
      case '기획총장':
        return 7;
      case '수석부총장':
        return 8;
      case '사무부총장':
        return 9;
      case '재무부총장':
        return 10;
      default:
        return 100;
    }
  }

  /// Full district officer display order for Chapter 4
  int get districtOfficerOrder {
    switch (rankTitle) {
      case '지구총재':
        return 1;
      case '직전지구총재':
        return 2;
      case '지구1부총재':
      case '지구 제1부총재':
        return 3;
      case '지구2부총재':
      case '지구 제2부총재':
        return 4;
      case '전지구총재':
      case '전총재':
        return 5;
      case '지구감사':
        return 6;
      case '전총장':
        return 7;
      case '전감사':
        return 8;
      case '사무총장':
        return 9;
      case '재무총장':
        return 10;
      case '기획총장':
        return 11;
      case '총재대외홍보특임':
      case '국제재단부이사장책임비서/총재특보/총재대외홍보특임':
        return 12;
      case '총재상임고문':
        return 13;
      case '연수부원장':
        return 14;
      case '총재고문':
        return 15;
      case '지역위원장':
        return 16;
      case '기획위원장':
        return 17;
      case '수석부총장':
        return 18;
      case '사무부총장':
        return 19;
      case '재무부총장':
        return 20;
      case '공인가이딩':
        return 21;
      case '지대위원장':
        return 22;
      case '명예위원장':
        return 23;
      default:
        return 100;
    }
  }

  String get tierGroupName {
    switch (tierOrder) {
      case 1:
        return '지구총재';
      case 2:
        return '직전지구총재';
      case 3:
        return '부총재단';
      case 4:
        return '총장단';
      case 5:
        return '수석부총장';
      case 6:
        return '부총장단';
      default:
        return '기타 임원';
    }
  }
}
