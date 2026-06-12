import 'package:flutter_test/flutter_test.dart';
import 'package:parcel_mate/main.dart';

void main() {
  testWidgets('Splash screen loads smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const ParcelMateApp());

    // Verify that splash screen loads and contains Parcel Mate title
    expect(find.text('Parcel Mate'), findsOneWidget);
  });
}
