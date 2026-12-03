import 'package:flutter_test/flutter_test.dart';
import 'package:yk55_app/main.dart';

void main() {
  testWidgets('Yk55App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const Yk55App());
    expect(find.text('국제라이온스협회 355-A지구 55주년 기념지'), findsOneWidget);
  });
}
