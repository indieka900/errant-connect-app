import 'package:errantconnect_mobile/app/app.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  testWidgets('App boots to splash', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: ErrandConnectApp()));
    await tester.pump();
    expect(find.text('ErrandConnect'), findsOneWidget);
  });
}