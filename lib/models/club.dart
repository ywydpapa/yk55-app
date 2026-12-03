class Club {
  final int clubNo;
  final int clubCno;
  final String clubName;
  final String? clubNameEng;
  final String? clubEstdate;
  final String? clubAddr;
  final String? clubTel;
  final int memberCount;

  Club({
    required this.clubNo,
    required this.clubCno,
    required this.clubName,
    this.clubNameEng,
    this.clubEstdate,
    this.clubAddr,
    this.clubTel,
    this.memberCount = 0,
  });

  static String? _cleanText(dynamic value) {
    if (value == null) return null;
    final text = '$value'.trim();
    if (text.isEmpty || text.toLowerCase() == 'none') return null;
    return text;
  }

  factory Club.fromJson(Map<String, dynamic> json) {
    return Club(
      clubNo: json['clubNo'] is int
          ? json['clubNo']
          : int.tryParse('${json['clubNo']}') ?? 0,
      clubCno: json['clubCno'] is int
          ? json['clubCno']
          : int.tryParse('${json['clubCno']}') ?? 0,
      clubName: '${json['clubName'] ?? ''}'.trim(),
      clubNameEng: _cleanText(json['clubNameEng']),
      clubEstdate: _cleanText(json['clubEstdate']),
      clubAddr: _cleanText(json['clubAddr']),
      clubTel: _cleanText(json['clubTel']),
      memberCount: json['memberCount'] is int
          ? json['memberCount']
          : int.tryParse('${json['memberCount']}') ?? 0,
    );
  }

  int get displayNumber => clubCno > 0 ? clubCno : clubNo;
}
