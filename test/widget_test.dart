import 'package:flutter_test/flutter_test.dart';
import 'package:car_hunter/main.dart';

void main() {
  testWidgets('CAR HUNTER home screen renders', (tester) async {
    await tester.pumpWidget(const CarHunterApp());

    expect(find.text('CAR HUNTER'), findsOneWidget);
    expect(find.text('THE STREETS\nARE YOUR HUNT.'), findsOneWidget);
    expect(find.text('START SCANNING'), findsOneWidget);
  });
}
