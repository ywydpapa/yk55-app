import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yk55_app/models/encyclopedia.dart';
import 'package:yk55_app/screens/encyclopedia_detail_screen.dart';

void main() {
  testWidgets(
      'EncyclopediaDetailScreen renders sections, tables, and section filter navigation',
      (WidgetTester tester) async {
    const summary = EncyclopediaDocSummary(
      docNo: 4,
      sortNo: 4,
      docCategory: '국제재단(LCIF)',
      docTitle: '국제라이온스 재단',
      currentVersionNo: 1,
      versionLabel: '2026-2027',
      revisionDate: '2026-12-05',
      hasContent: true,
      versionCount: 1,
    );

    const sampleHtml = '''
<div class="charter">
<dl>
<dt>개요 및 재단 임원</dt>
<dd class="rich-body">
  <div class="charter-article">
    <h3 class="article-title">국제라이온스재단 (LCIF) 소개</h3>
    <p>국제라이온스재단(LCIF)은 1968년에 설립되었다.</p>
  </div>
</dd>
<dt>국제재단 집행위원회 (2026-2027)</dt>
<dd class="rich-body">
  <div class="charter-article">
    <h3 class="article-title">2026-2027 국제재단 집행위원회</h3>
    <table>
      <thead><tr><th>구분</th><th>성명</th><th>직책</th></tr></thead>
      <tbody>
        <tr><td>위원장</td><td><strong>A.P. Singh</strong></td><td>국제재단 이사장</td></tr>
      </tbody>
    </table>
  </div>
</dd>
</dl>
</div>
''';

    final detail = EncyclopediaDocDetail(
      docNo: 4,
      sortNo: 4,
      docCategory: '국제재단(LCIF)',
      docTitle: '국제라이온스 재단',
      currentVersionNo: 1,
      activeVersion: const EncyclopediaVersionDetail(
        versionNo: 1,
        versionLabel: '2026-2027',
        revisionDate: '2026-12-05',
        revisionHistoryText: '출처: 한국연합회',
        revisionNote: 'LCIF 안내',
        contentHtml: sampleHtml,
        status: 'PUBLISHED',
        regDate: '2026-12-05 00:20',
      ),
      toc: const [
        EncyclopediaTocEntry(type: 'chapter', title: '개요 및 재단 임원'),
        EncyclopediaTocEntry(type: 'chapter', title: '국제재단 집행위원회 (2026-2027)'),
      ],
      versions: const [
        EncyclopediaVersionSummary(
          versionNo: 1,
          versionLabel: '2026-2027',
          revisionDate: '2026-12-05',
          revisionNote: 'LCIF 안내',
          status: 'PUBLISHED',
          isCurrent: true,
          regDate: '2026-12-05 00:20',
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: EncyclopediaDetailScreen(
          docSummary: summary,
          detailLoader: (docNo, {versionNo}) async => detail,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('국제라이온스 재단'), findsWidgets);
    expect(find.text('개요 및 재단 임원'), findsWidgets);
    expect(find.textContaining('A.P. Singh', findRichText: true), findsWidgets);

    // Filter chip click -> only selected section + next button shown
    await tester.tap(find.widgetWithText(ChoiceChip, '개요 및 재단 임원'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('국제라이온스재단 (LCIF) 소개', findRichText: true),
      findsOneWidget,
    );
    expect(
      find.textContaining('2026-2027 국제재단 집행위원회', findRichText: true),
      findsNothing,
    );

    await tester.tap(find.widgetWithText(ElevatedButton, '국제재단 집행위원회 (2026-2027)'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('2026-2027 국제재단 집행위원회', findRichText: true),
      findsOneWidget,
    );
  });

  testWidgets('EncyclopediaDetailScreen opens PDF links via urlLauncher callback',
      (WidgetTester tester) async {
    const summary = EncyclopediaDocSummary(
      docNo: 5,
      sortNo: 5,
      docCategory: '공식 간행물',
      docTitle: '공식어판 라이온지',
      currentVersionNo: 2,
      versionLabel: '2026년 12월호 기준',
      revisionDate: '2026-11-26',
      hasContent: true,
      versionCount: 1,
    );

    const sampleHtml = '''
<div class="charter">
<dl>
<dt>2026년 라이온지 (PDF)</dt>
<dd class="rich-body">
  <div class="charter-article">
    <h3 class="article-title">2026년 라이온지 (PDF) (1건)</h3>
    <table>
      <thead><tr><th>호수</th><th>발행일</th><th>PDF</th><th>E-BOOK</th></tr></thead>
      <tbody>
        <tr>
          <td><strong>2026년 12월호</strong></td>
          <td>2026-11-26</td>
          <td><a href="http://www.lionpress.co.kr/data_file/MIRAE_BOARD/1795675626.pdf" target="_blank">PDF 보기</a></td>
          <td>-</td>
        </tr>
      </tbody>
    </table>
  </div>
</dd>
</dl>
</div>
''';

    final detail = EncyclopediaDocDetail(
      docNo: 5,
      sortNo: 5,
      docCategory: '공식 간행물',
      docTitle: '공식어판 라이온지',
      currentVersionNo: 2,
      activeVersion: const EncyclopediaVersionDetail(
        versionNo: 2,
        versionLabel: '2026년 12월호 기준',
        revisionDate: '2026-11-26',
        revisionHistoryText: '출처: http://www.lionpress.co.kr/',
        revisionNote: '라이온지 월간 PDF',
        contentHtml: sampleHtml,
        status: 'PUBLISHED',
        regDate: '2026-12-05 00:32',
      ),
      toc: const [
        EncyclopediaTocEntry(type: 'chapter', title: '2026년 라이온지 (PDF)'),
      ],
      versions: const [],
    );

    final launchedUrls = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        home: EncyclopediaDetailScreen(
          docSummary: summary,
          detailLoader: (docNo, {versionNo}) async => detail,
          urlLauncher: (url) async {
            launchedUrls.add(url);
            return true;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    final pdfLinkFinder = find.textContaining('PDF 보기', findRichText: true);
    expect(pdfLinkFinder, findsOneWidget);
    await tester.tap(pdfLinkFinder);
    await tester.pumpAndSettle();

    expect(
      launchedUrls,
      ['http://www.lionpress.co.kr/data_file/MIRAE_BOARD/1795675626.pdf'],
    );
  });
}
