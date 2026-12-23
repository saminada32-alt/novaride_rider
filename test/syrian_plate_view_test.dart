import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:novaride_rider/features/rider/home/widgets/syrian_plate_view.dart';

void main() {
  test('splits a 7-digit plate into province code and number', () {
    expect(SyrianPlateView.split('21-61293'), ('21', '61293'));
    expect(SyrianPlateView.split('٢١٦١٢٩٣'), ('21', '61293'));
  });

  test('free-text plates are not split', () {
    expect(SyrianPlateView.split('تكسي 4455'), isNull);
    expect(SyrianPlateView.split(''), isNull);
  });

  testWidgets('renders code and number, or the typed text', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(body: SyrianPlateView(plate: '21-61293')),
    ));
    expect(find.text('21'), findsOneWidget);
    expect(find.text('61293'), findsOneWidget);
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(body: SyrianPlateView(plate: 'دمشق 777')),
    ));
    expect(find.text('دمشق 777'), findsOneWidget);
  });
}
