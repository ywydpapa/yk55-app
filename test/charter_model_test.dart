import 'package:flutter_test/flutter_test.dart';
import 'package:yk55_app/models/charter.dart';

void main() {
  test('CharterDocSummary parses version metadata and hasContent', () {
    final summary = CharterDocSummary.fromJson({
      'docNo': 9,
      'sortNo': 9,
      'docCategory': '355-A지구 헌장',
      'docTitle': '355-A지구 헌장 및 부칙',
      'currentVersionNo': 1,
      'versionLabel': '2022.03.26 개정',
      'revisionDate': '2022-03-26',
      'hasContent': true,
      'versionCount': 2,
    });

    expect(summary.docNo, 9);
    expect(summary.docTitle, '355-A지구 헌장 및 부칙');
    expect(summary.versionLabel, '2022.03.26 개정');
    expect(summary.hasContent, isTrue);
    expect(summary.versionCount, 2);
  });

  test('CharterDocDetail parses activeVersion, toc, and versions', () {
    final detail = CharterDocDetail.fromJson({
      'docNo': 9,
      'sortNo': 9,
      'docCategory': '355-A지구 헌장',
      'docTitle': '355-A지구 헌장 및 부칙',
      'currentVersionNo': 2,
      'activeVersion': {
        'versionNo': 2,
        'versionLabel': '2026.03.28 개정',
        'revisionDate': '2026-03-28',
        'revisionHistoryText': '1982년 4월 14일 개정\n2026년 3월 28일 개정',
        'revisionNote': '연차대회 개정',
        'contentHtml': '<dl><dt>제 1 장 총칙</dt><dd><p>제1조 명칭</p>본문</dd></dl>',
        'status': 'PUBLISHED',
        'regDate': '2026-03-28 10:00',
      },
      'toc': [
        {'type': 'chapter', 'title': '제 1 장 총칙'},
        {'type': 'article', 'title': '제1조 명칭'},
      ],
      'versions': [
        {
          'versionNo': 2,
          'versionLabel': '2026.03.28 개정',
          'revisionDate': '2026-03-28',
          'revisionNote': '연차대회 개정',
          'status': 'PUBLISHED',
          'isCurrent': true,
          'regDate': '2026-03-28 10:00',
        },
        {
          'versionNo': 1,
          'versionLabel': '2022.03.26 개정',
          'revisionDate': '2022-03-26',
          'revisionNote': '초기 등록',
          'status': 'ARCHIVED',
          'isCurrent': false,
          'regDate': '2022-03-26 09:00',
        },
      ],
    });

    expect(detail.activeVersion?.versionNo, 2);
    expect(detail.toc.length, 2);
    expect(detail.versions.length, 2);
    expect(detail.versions.first.isCurrent, isTrue);
    expect(detail.versions.last.status, 'ARCHIVED');
  });
}
