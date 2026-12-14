import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yk55_app/models/news.dart';
import 'package:yk55_app/screens/home_screen.dart';
import 'package:yk55_app/screens/news_detail_screen.dart';
import 'package:yk55_app/screens/news_list_screen.dart';

void main() {
  final sampleNews = [
    const NewsItem(
      newsNo: 1,
      category: '지구소식',
      title: '제55회 지구연차대회 성황리 개최',
      summary: '355-A지구 회원 2,000여 명이 참석해 55주년을 기념했습니다.',
      publishedDate: '2026-12-14',
      isPinned: true,
      sourceName: '지구본부',
      viewCount: 128,
    ),
    const NewsItem(
      newsNo: 2,
      category: '봉사활동',
      title: '겨울철 연탄 및 생필품 나눔 봉사',
      summary: '부산 지역 취약계층 가구에 온정을 전했습니다.',
      publishedDate: '2026-12-10',
      isPinned: false,
      sourceName: '부산라이온스클럽',
      viewCount: 54,
    ),
  ];

  const sampleDetail = NewsItem(
    newsNo: 1,
    category: '지구소식',
    title: '제55회 지구연차대회 성황리 개최',
    summary: '355-A지구 회원 2,000여 명이 참석해 55주년을 기념했습니다.',
    contentHtml:
        '<p>국제라이온스협회 355-A지구 제55회 지구연차대회가 열렸습니다.</p>'
        '<h3>주요 행사 내용</h3>'
        '<ul><li>55년사 기념 영상 상영</li><li>우수 봉사클럽 시상</li></ul>',
    sourceName: '지구본부',
    sourceUrl: 'https://www.lionsclubs.org/ko',
    publishedDate: '2026-12-14',
    isPinned: true,
    viewCount: 129,
  );

  testWidgets('NewsListScreen filters by category and search query and opens detail',
      (WidgetTester tester) async {
    String? launchedUrl;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: NewsListScreen(
            newsLoader: ({category, query}) async => sampleNews,
            detailLoader: (newsNo) async => sampleDetail,
            urlLauncher: (url) async {
              launchedUrl = url;
              return true;
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('최신뉴스'), findsOneWidget);
    expect(find.text('총 2건의 지구·라이온스 소식'), findsOneWidget);
    expect(find.text('주요'), findsOneWidget);
    expect(find.text('제55회 지구연차대회 성황리 개최'), findsOneWidget);
    expect(find.text('겨울철 연탄 및 생필품 나눔 봉사'), findsOneWidget);

    // Filter by category chip
    await tester.tap(find.widgetWithText(ChoiceChip, '봉사활동'));
    await tester.pumpAndSettle();

    expect(find.text('겨울철 연탄 및 생필품 나눔 봉사'), findsOneWidget);
    expect(find.text('제55회 지구연차대회 성황리 개최'), findsNothing);

    // Reset to 전체 and search
    await tester.tap(find.widgetWithText(ChoiceChip, '전체'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '연차대회');
    await tester.pumpAndSettle();

    expect(find.text('제55회 지구연차대회 성황리 개최'), findsOneWidget);
    expect(find.text('겨울철 연탄 및 생필품 나눔 봉사'), findsNothing);

    // Open detail screen
    await tester.tap(find.text('제55회 지구연차대회 성황리 개최'));
    await tester.pumpAndSettle();

    expect(find.byType(NewsDetailScreen), findsOneWidget);
    expect(
      find.textContaining('국제라이온스협회 355-A지구 제55회 지구연차대회', findRichText: true),
      findsWidgets,
    );
    expect(find.text('조회 129'), findsOneWidget);

    // Font size increase & decrease buttons work
    await tester.tap(find.byIcon(Icons.text_increase));
    await tester.pump();
    await tester.tap(find.byIcon(Icons.text_decrease));
    await tester.pump();

    // Tap external source button
    final sourceBtn = find.text('지구본부 원문 보기');
    await tester.ensureVisible(sourceBtn);
    await tester.pumpAndSettle();
    await tester.tap(sourceBtn);
    await tester.pumpAndSettle();

    expect(launchedUrl, 'https://www.lionsclubs.org/ko');
  });

  testWidgets('HomeScreen includes Chapter 9 News tab',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));
    await tester.pump();

    final ch9Finder = find.text('제9장 최신뉴스');
    expect(ch9Finder, findsOneWidget);

    await tester.ensureVisible(ch9Finder);
    await tester.pumpAndSettle();
    await tester.tap(ch9Finder);
    await tester.pumpAndSettle();

    expect(find.byType(NewsListScreen), findsOneWidget);
  });
}
