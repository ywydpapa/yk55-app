class Period {
  final int periodNo;
  final String yearFr;
  final String yearTo;
  final String? periodTitle;
  final String? periodTitle2;
  final String? governorName;
  final String? governorClub;
  final String? governorSlogan;
  final bool hasGovernorField;

  Period({
    required this.periodNo,
    required this.yearFr,
    required this.yearTo,
    this.periodTitle,
    this.periodTitle2,
    this.governorName,
    this.governorClub,
    this.governorSlogan,
    this.hasGovernorField = false,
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
    final hasGovernorField = json.containsKey('governorName') ||
        json.containsKey('govName') ||
        json.containsKey('presidentName') ||
        json.containsKey('memberName');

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
        'serveTitle',
      ]),
      hasGovernorField: hasGovernorField,
    );
  }

  String get displayTitle => periodTitle ?? '제$periodNo대';
  String get yearRange => '$yearFr\n~$yearTo';
  String get yearRangeSingleLine => '$yearFr ~ $yearTo';

  String get yearSpan {
    final title2 = periodTitle2?.trim();
    if (title2 != null && title2.isNotEmpty) {
      return title2;
    }
    final startYear =
        yearFr.trim().length >= 4 ? yearFr.trim().substring(0, 4) : '';
    final endYear =
        yearTo.trim().length >= 4 ? yearTo.trim().substring(0, 4) : '';
    if (startYear.isNotEmpty && endYear.isNotEmpty) {
      return '$startYear-$endYear';
    }
    return displayTitle;
  }
}
