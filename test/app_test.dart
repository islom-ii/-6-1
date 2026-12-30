import "package:material_ui/material_ui.dart";
import "package:kr1_abdukazhirov/board.dart";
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
  test('Сообщения упорядочены по времени сервера', () {
    expect(
      parseMessages({
        'a': {'text': 'Новое', 'createdAt': 2},
        'b': {'text': 'Первое', 'createdAt': 1},
        'c': null,
      }).map((m) => m.text),
      ['Первое', 'Новое'],
    );
  });
  testWidgets('Чат и возврат к секундомеру', (tester) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final start = tester.binding.clock.now();
    await tester.pumpWidget(const MainApp());
    await tester.pump(const Duration(seconds: 3));
    await tester.tap(find.text('Открыть чат'));
    await tester.pumpAndSettle();
    expect(find.text('Сообщений пока нет'), findsOneWidget);
    final field = find.byType(TextField);
    await tester.enterText(field, '   ');
    await tester.pump();
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
    for (final text in ['Первое', 'Второе']) {
      await tester.enterText(field, ' $text ');
      await tester.pump();
      await tester.tap(find.text('Отправить'));
      await tester.pumpAndSettle();
      expect(tester.widget<TextField>(field).controller!.text, isEmpty);
    }
    expect(
      tester.getTopLeft(find.text('Первое')).dy,
      lessThan(tester.getTopLeft(find.text('Второе')).dy),
    );
    await tester.pump(const Duration(seconds: 4));
    await tester.pageBack();
    await tester.pumpAndSettle();
    final elapsed = tester.binding.clock.now().difference(start).inSeconds;
    expect(find.text(elapsed.toString()), findsOneWidget);
  });
}
