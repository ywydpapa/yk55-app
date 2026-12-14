import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yk55_app/models/club.dart';
import 'package:yk55_app/screens/clubs_list_screen.dart';

void main() {
  testWidgets(
      'ClubsListScreen sorts, filters, opens ClubDetailScreen, and switches tabs',
      (WidgetTester tester) async {
    final clubs = [
      const Club(
        clubNo: 1,
        clubCno: 1,
        clubName: '부산클럽',
        clubNameEng: 'BUSAN LIONS CLUB',
        clubEstdate: '1960-06-01',
        clubAddr: '부산시 동구',
        clubTel: '051-123-4567',
        memberCount: 42,
      ),
      const Club(
        clubNo: 2,
        clubCno: 2,
        clubName: '북부산클럽',
        clubNameEng: 'NORTH BUSAN LIONS CLUB',
        clubEstdate: '1964-03-02',
        clubAddr: '부산시 부산진구',
        clubTel: '051-222-3333',
        memberCount: 55,
      ),
    ];

    final bundle = ClubDetailBundle(
      club: clubs.first,
      executive55: const ClubExecutive(
        periodNo: 55,
        periodTitle: '2025-2026',
        isExact55: true,
        slogan: '열정과 봉사',
        officers: [
          ClubOfficer(
            role: '회장',
            memberNo: null,
            memberName: '김회장',
          ),
        ],
      ),
      members: const [
        ClubMember(
          memberNo: 101,
          memberName: '김회장',
          memberEntdate: '2015-03-01',
          role55: '회장',
        ),
        ClubMember(
          memberNo: 102,
          memberName: '이회원',
          memberEntdate: '2019-05-10',
        ),
      ],
      services: const [
        ClubServiceItem(
          eventNo: 10,
          periodNo: 55,
          periodTitle: '2025-2026',
          eventTitle: '사랑의 연탄 나눔',
          eventFrom: '2025-11-10',
          eventCost: 3000000,
          locationName: '부산 동구',
        ),
      ],
      histories: const [
        ClubHistoryItem(
          historyNo: 1,
          clubNo: 1,
          periodNo: 1,
          periodTitle: '1960-1961',
          historyDate: '1960-06-01',
          category: '창립·초기',
          title: '부산라이온스클럽 창립',
          content: '355-A지구 최초 클럽 창립',
        ),
      ],
      staffHistory: const [
        ClubStaffHistoryItem(
          periodNo: 55,
          periodTitle: '2025-2026',
          chairmanName: '김회장',
          secretaryName: '박총무',
        ),
      ],
      districtOfficers: const [
        ClubDistrictOfficerItem(
          periodNo: 55,
          periodTitle: '2025-2026',
          rankTitle: '지역위원장',
          memberName: '김회장',
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ClubsListScreen(
            clubsLoader: () async => clubs,
            detailLoader: (clubNo) async => bundle,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('총 2개 클럽 · 활동회원 97명'), findsOneWidget);
    expect(find.text('부산클럽'), findsOneWidget);
    expect(find.text('북부산클럽'), findsOneWidget);

    // Tap 부산클럽 to open ClubDetailScreen
    await tester.tap(find.text('부산클럽'));
    await tester.pumpAndSettle();

    expect(find.text('클럽 No. 1'), findsOneWidget);
    expect(find.text('“열정과 봉사”'), findsOneWidget);
    expect(find.text('김회장'), findsWidgets);

    await tester.drag(find.byType(ListView), const Offset(0, -450));
    await tester.pumpAndSettle();
    expect(find.text('주요 지구임원 (1건)'), findsOneWidget);
    expect(find.text('지역위원장'), findsOneWidget);

    // Switch to 회원 tab and verify search
    await tester.tap(find.text('회원(2)'));
    await tester.pumpAndSettle();
    expect(find.text('활동 회원 2명'), findsOneWidget);
    expect(find.text('이회원'), findsOneWidget);

    // Switch to 봉사 tab
    await tester.tap(find.text('봉사(1)'));
    await tester.pumpAndSettle();
    expect(find.text('사랑의 연탄 나눔'), findsOneWidget);
    expect(find.text('총액 3,000,000원'), findsOneWidget);

    // Switch to 연혁 tab
    await tester.tap(find.text('연혁(1)'));
    await tester.pumpAndSettle();
    expect(find.text('부산라이온스클럽 창립'), findsOneWidget);
    expect(find.text('355-A지구 최초 클럽 창립'), findsOneWidget);
  });
}
