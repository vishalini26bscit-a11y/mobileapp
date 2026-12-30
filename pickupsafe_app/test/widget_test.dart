import 'package:flutter_test/flutter_test.dart';
import 'package:pickupsafe/main.dart';

void main() {
  testWidgets('PickupSafe renders dashboard and navigation', (tester) async {
    await tester.pumpWidget(const PickupSafeApp());
    expect(find.text('PickupSafe'), findsOneWidget);
    expect(find.text('PICKED UP'), findsOneWidget);
    expect(find.text('ABSENT'), findsOneWidget);
  });
}
