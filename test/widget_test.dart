import 'package:flutter_test/flutter_test.dart';
import 'package:muroqib/main.dart';

void main() {
  testWidgets('Muroqib opens with four primary sections', (tester) async {
    await tester.pumpWidget(const MuroqibApp());
    expect(find.text('Beranda'), findsWidgets);
    expect(find.text('Mushaf'), findsWidgets);
    expect(find.text('Setoran'), findsWidgets);
    expect(find.text("Muraja'ah"), findsWidgets);
    await tester.tap(find.text('Mushaf').last);
    await tester.pumpAndSettle();
    expect(find.text('Halaman 1 dari 604'), findsOneWidget);
    expect(find.text('سُورَةُ الْفَاتِحَةِ'), findsOneWidget);
  });
}
