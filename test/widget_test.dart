import 'package:flutter_test/flutter_test.dart';
import 'package:mold_s/main.dart';

void main() {
  testWidgets('menampilkan merek dan judul utama', (tester) async {
    await tester.pumpWidget(const MoldSApp());
    expect(find.text('MOLD-S'), findsWidgets);
    expect(find.textContaining('Siap memeriksa'), findsOneWidget);
  });
}
