import 'package:flutter_test/flutter_test.dart';
import 'package:money_tracker/main.dart';

void main() {
  testWidgets('Dashboard tampil', (tester) async {
    await tester.pumpWidget(const MoneyTrackerApp());
    expect(find.text('Saldo Saat Ini'), findsOneWidget);
    expect(find.text('Transaksi Terbaru'), findsOneWidget);
  });
}
