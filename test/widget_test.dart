import 'package:flutter_test/flutter_test.dart';
import 'package:mold_s/main.dart';

void main() {
  testWidgets('menampilkan merek dan ringkasan', (tester) async {
    await tester.pumpWidget(const MoldSApp());
    expect(find.text('MOLD-S'), findsWidgets);
    expect(find.text('Ringkasan dinding'), findsOneWidget);
  });
}
