import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yk55_app/main.dart';

void main() {
  testWidgets('Yk55App smoke test and chapter swipe navigation',
      (WidgetTester tester) async {
    await tester.pumpWidget(const Yk55App());
    await tester.pump();

    expect(find.text('국제라이온스협회 355-A지구 55주년 기념지'), findsOneWidget);
    expect(find.text('좌우로 넘겨 제1장부터 차례로 볼 수 있습니다'), findsOneWidget);

    // 커버 홈 화면에서 좌측 스와이프로 제1장 진입 확인
    await tester.drag(find.byType(PageView), const Offset(-600, 0));
    await tester.pumpAndSettle();
    expect(find.text('좌우로 넘겨 제1장부터 차례로 볼 수 있습니다'), findsNothing);

    // 제6장 탭을 화면 안으로 스크롤 후 탭 -> 좌측 스와이프로 제7장 전환 확인
    final ch6Finder = find.text('제6장 라이온스 백과');
    await tester.ensureVisible(ch6Finder);
    await tester.pumpAndSettle();
    await tester.tap(ch6Finder);
    await tester.pumpAndSettle();
    expect(find.text('라이온스 백과'), findsOneWidget);

    await tester.drag(find.byType(PageView), const Offset(-600, 0));
    await tester.pumpAndSettle();
    expect(find.text('헌장, 정관, 규정명 검색...'), findsOneWidget);

    // 우측 스와이프로 다시 제6장으로 복귀 확인
    await tester.drag(find.byType(PageView), const Offset(600, 0));
    await tester.pumpAndSettle();
    expect(find.text('라이온스 백과'), findsOneWidget);

    // 상단 타이틀 탭으로 커버 홈 화면 복귀 확인
    await tester.tap(find.text('국제라이온스협회 355-A지구 55주년 기념지'));
    await tester.pumpAndSettle();
    expect(find.text('좌우로 넘겨 제1장부터 차례로 볼 수 있습니다'), findsOneWidget);
  });
}
