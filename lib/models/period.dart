class Period {
  final int periodNo;
  final String yearFr;
  final String yearTo;
  final String? periodTitle;
  final String? periodTitle2;
  final String? governorName;
  final String? governorClub;
  final String? governorSlogan;

  Period({
    required this.periodNo,
    required this.yearFr,
    required this.yearTo,
    this.periodTitle,
    this.periodTitle2,
    this.governorName,
    this.governorClub,
    this.governorSlogan,
  });

  static String? _readNonEmptyString(
    Map<String, dynamic> json,
    List<String> keys,
  ) {
    for (final key in keys) {
      final value = json[key];
      if (value != null) {
        final text = '$value'.trim();
        if (text.isNotEmpty) return text;
      }
    }
    return null;
  }

  factory Period.fromJson(Map<String, dynamic> json) {
    return Period(
      periodNo: json['periodNo'] is int
          ? json['periodNo']
          : int.tryParse('${json['periodNo']}') ?? 0,
      yearFr: '${json['yearFr'] ?? ''}',
      yearTo: '${json['yearTo'] ?? ''}',
      periodTitle: json['periodTitle'],
      periodTitle2: json['periodTitle2'],
      governorName: _readNonEmptyString(json, [
        'governorName',
        'govName',
        'presidentName',
        'memberName',
      ]),
      governorClub: _readNonEmptyString(json, [
        'governorClub',
        'clubName',
      ]),
      governorSlogan: _readNonEmptyString(json, [
        'governorSlogan',
        'slogan',
        'govSlogan',
        'periodSlogan',
        'motto',
        'theme',
      ]),
    );
  }

  String get displayTitle => periodTitle ?? '제$periodNo대';
  String get yearRange => '$yearFr\n~$yearTo';
  String get yearRangeSingleLine => '$yearFr ~ $yearTo';
}
