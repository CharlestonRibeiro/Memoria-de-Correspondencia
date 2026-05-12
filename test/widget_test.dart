import 'package:flutter_test/flutter_test.dart';
import 'package:jogo_da_memoria/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const MemoryApp());
    expect(find.text('Memória'), findsOneWidget);
  });
}
