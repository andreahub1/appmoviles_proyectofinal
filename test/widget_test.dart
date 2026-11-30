
import 'package:flutter_test/flutter_test.dart';
import 'package:cosmiview_vr/main.dart';
import 'package:cosmiview_vr/screens/space_screen.dart';

void main() {
  testWidgets('CosmoView inicia correctamente', (WidgetTester tester) async {
    await tester.pumpWidget(const CosmoViewApp());

    expect(find.byType(CosmoViewApp), findsOneWidget);
    expect(find.byType(SpaceScreen), findsOneWidget);
  });
}
