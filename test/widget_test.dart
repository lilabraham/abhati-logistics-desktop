import 'package:flutter_test/flutter_test.dart';
import 'package:abhati_project/main.dart';

void main() {
  testWidgets('App rendering smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const AbhatiApp());

    expect(find.text('Menunggu Desain dari Mentor... 🚀'), findsOneWidget);
    
    expect(find.text('0'), findsNothing);
  });
}