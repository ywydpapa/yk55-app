class Period {
  final int periodNo;
  final String yearFr;
  final String yearTo;
  final String? periodTitle;
  final String? periodTitle2;

  Period({
    required this.periodNo,
    required this.yearFr,
    required this.yearTo,
    this.periodTitle,
    this.periodTitle2,
  });

  factory Period.fromJson(Map<String, dynamic> json) {
    return Period(
      periodNo: json['periodNo'] is int ? json['periodNo'] : int.tryParse('${json['periodNo']}') ?? 0,
      yearFr: '${json['yearFr'] ?? ''}',
      yearTo: '${json['yearTo'] ?? ''}',
      periodTitle: json['periodTitle'],
      periodTitle2: json['periodTitle2'],
    );
  }

  String get displayTitle => periodTitle ?? '제$periodNo대';
  String get yearRange => '$yearFr\n~$yearTo';
}
