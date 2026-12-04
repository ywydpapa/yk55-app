import 'package:flutter_test/flutter_test.dart';
import 'package:yk55_app/models/encyclopedia.dart';

void main() {
  test('EncyclopediaDocSummary and EncyclopediaDocDetail parse JSON cleanly', () {
    final summary = EncyclopediaDocSummary.fromJson({
      'docNo': 4,
      'sortNo': 4,
      'docCategory': '국제재단(LCIF)',
      'docTitle': '국제라이온스 재단',
      'currentVersionNo': 1,
      'versionLabel': '2026-2027',
      'revisionDate': '2026-12-05',
      'hasContent': true,
      'versionCount': 1,
    });

    expect(summary.docNo, 4);
    expect(summary.docTitle, '국제라이온스 재단');
    expect(summary.hasContent, isTrue);

    final detail = EncyclopediaDocDetail.fromJson({
      'docNo': 4,
      'sortNo': 4,
      'docCategory': '국제재단(LCIF)',
      'docTitle': '국제라이온스 재단',
      'currentVersionNo': 1,
      'activeVersion': {
        'versionNo': 1,
        'versionLabel': '2026-2027',
        'revisionDate': '2026-12-05',
        'revisionHistoryText': '출처: 국제라이온스협회 한국연합회',
        'revisionNote': 'LCIF 소개 반영',
        'contentHtml': '<div class="charter"><dl><dt>개요</dt><dd class="rich-body"><p>본문</p></dd></dl></div>',
        'status': 'PUBLISHED',
        'regDate': '2026-12-05 00:20',
      },
      'toc': [
        {'type': 'chapter', 'title': '개요'},
      ],
      'versions': [
        {
          'versionNo': 1,
          'versionLabel': '2026-2027',
          'revisionDate': '2026-12-05',
          'revisionNote': 'LCIF 소개 반영',
          'status': 'PUBLISHED',
          'isCurrent': true,
          'regDate': '2026-12-05 00:20',
        },
      ],
    });

    expect(detail.activeVersion?.versionLabel, '2026-2027');
    expect(detail.toc.length, 1);
    expect(detail.versions.first.isCurrent, isTrue);
  });
}
