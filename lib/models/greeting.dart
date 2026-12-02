class Greeting {
  final int docNo;
  final String docTitle;
  final String docContents;
  final String memberTitle;
  final String memberName;
  final String docType;
  final int? docEvent;
  final String regDate;
  final String? modDate;
  final String eventTitle;
  final String? photoUrl;

  Greeting({
    required this.docNo,
    required this.docTitle,
    required this.docContents,
    required this.memberTitle,
    required this.memberName,
    required this.docType,
    this.docEvent,
    required this.regDate,
    this.modDate,
    required this.eventTitle,
    this.photoUrl,
  });

  factory Greeting.fromJson(Map<String, dynamic> json) {
    return Greeting(
      docNo: json['docNo'] is int ? json['docNo'] : int.tryParse('${json['docNo']}') ?? 0,
      docTitle: json['docTitle'] ?? '',
      docContents: json['docContents'] ?? '',
      memberTitle: json['memberTitle'] ?? '',
      memberName: json['memberName'] ?? '',
      docType: json['docType'] ?? '',
      docEvent: json['docEvent'] != null ? int.tryParse('${json['docEvent']}') : null,
      regDate: json['regDate'] ?? '',
      modDate: json['modDate'],
      eventTitle: json['eventTitle'] ?? '',
      photoUrl: json['photoUrl'],
    );
  }

  String get authorFull => '$memberTitle $memberName'.trim();
}
