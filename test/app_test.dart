import 'package:flutter_test/flutter_test.dart';
import 'package:kr1_abdukazhirov/main.dart';

void main() {
  testWidgets('Секундомер запускается сам', (tester) async {
    await tester.pumpWidget(const MainApp());
    expect(find.text('Запуск...'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('1'), findsOneWidget);
    await tester.pump(const Duration(seconds: 10));
    expect(find.text('11'), findsOneWidget);
    expect(find.text('секунд'), findsOneWidget);
  });
}
