import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yk55_app/models/charter.dart';
import 'package:yk55_app/screens/charter_detail_screen.dart';

void main() {
  testWidgets(
      'CharterDetailScreen renders international charter tables and prev/next chapter navigation',
      (WidgetTester tester) async {
    const summary = CharterDocSummary(
      docNo: 1,
      sortNo: 1,
      docCategory: '국제·표준헌장',
      docTitle: '국제라이온스협회 헌장 및 부칙',
      currentVersionNo: 2,
      versionLabel: '2026.07.07 발효 (LA-1.KO 7-26)',
      revisionDate: '2026-07-07',
      hasContent: true,
      versionCount: 1,
    );

    const sampleHtml = '''
<div class="charter">
<dl>
<dt>제1부 국제 헌장 (제1조~제9조)</dt>
<dd class="rich-body">
  <div class="charter-article">
    <h3 class="article-title">제1조 - 명칭</h3>
    <p>본 협회의 명칭은 국제라이온스협회이다.</p>
  </div>
</dd>
<dt>제2부 부칙 (제8조~제14조)</dt>
<dd class="rich-body">
  <div class="charter-article">
    <h3 class="article-title">제12조 - 회비</h3>
    <div class="table-wrapper">
      <table>
        <thead>
          <tr><th>적용 시기</th><th>반기분 국제회비</th><th>비고</th></tr>
        </thead>
        <tbody>
          <tr><td>현행 (2026년 7월 7일 기준)</td><td><strong>US\$25.00</strong></td><td>기본 정회원 기준</td></tr>
          <tr><td>2032년 7월 1일부터 시행</td><td><strong>US\$30.00</strong></td><td>단계적 인상 반영</td></tr>
        </tbody>
      </table>
    </div>
  </div>
</dd>
<dt>첨부 A · B (회원분류)</dt>
<dd class="rich-body">
  <div class="charter-article">
    <h3 class="article-title">첨부 B - 회원분류 표</h3>
    <div class="table-wrapper">
      <table>
        <thead>
          <tr>
            <th>분류</th><th>회비</th><th>활동</th><th>언행</th><th>임원</th><th>투표</th><th>대의원</th>
          </tr>
        </thead>
        <tbody>
          <tr><td>정회원</td><td>예</td><td>예</td><td>예</td><td>예</td><td>예</td><td>예</td></tr>
        </tbody>
      </table>
    </div>
  </div>
</dd>
</dl>
</div>
''';

    final detail = CharterDocDetail(
      docNo: 1,
      sortNo: 1,
      docCategory: '국제·표준헌장',
      docTitle: '국제라이온스협회 헌장 및 부칙',
      currentVersionNo: 2,
      activeVersion: const CharterVersionDetail(
        versionNo: 2,
        versionLabel: '2026.07.07 발효 (LA-1.KO 7-26)',
        revisionDate: '2026-07-07',
        revisionHistoryText: '2026년 7월 7일 발효 기준 (LA-1.KO 7-26)',
        revisionNote: '공식 번역판',
        contentHtml: sampleHtml,
        status: 'PUBLISHED',
        regDate: '2026-12-04 23:40',
      ),
      toc: const [],
      versions: const [
        CharterVersionSummary(
          versionNo: 2,
          versionLabel: '2026.07.07 발효 (LA-1.KO 7-26)',
          revisionDate: '2026-07-07',
          status: 'PUBLISHED',
          isCurrent: true,
          regDate: '2026-12-04 23:40',
        ),
      ],
    );

    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        home: CharterDetailScreen(
          docSummary: summary,
          detailLoader: (_, {int? versionNo}) async => detail,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('국제라이온스협회 헌장 및 부칙'), findsNWidgets(2));
    expect(find.text('전체 보기'), findsOneWidget);
    expect(find.text('제1부 국제 헌장 (제1조~제9조)'), findsNWidgets(2));

    // 첫 장 칩 선택 -> 하단 '다음 장' 버튼으로 제2부 부칙 (제8조~제14조) 이동
    await tester.tap(find.text('제1부 국제 헌장 (제1조~제9조)').first);
    await tester.pumpAndSettle();

    final nextButton = find.widgetWithText(ElevatedButton, '제2부 부칙 (제8조~제14조)');
    expect(nextButton, findsOneWidget);
    await tester.ensureVisible(nextButton);
    await tester.tap(nextButton);
    await tester.pumpAndSettle();

    expect(
      find.textContaining('US\$25.00', findRichText: true),
      findsOneWidget,
    );
    expect(
      find.textContaining('US\$30.00', findRichText: true),
      findsOneWidget,
    );

    // 다음 장 ('첨부 A · B (회원분류)') 이동
    final appendixButton = find.widgetWithText(ElevatedButton, '첨부 A · B (회원분류)');
    await tester.ensureVisible(appendixButton);
    await tester.tap(appendixButton);
    await tester.pumpAndSettle();

    expect(
      find.textContaining('정회원', findRichText: true),
      findsOneWidget,
    );
  });
}
