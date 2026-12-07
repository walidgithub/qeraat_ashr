import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qiraat_ashr_app/main.dart';

void main() {
  testWidgets('Renders Mushaf with side margin and switches between Qiraat', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const QiraatAshrApp());
    await tester.pumpAndSettle();

    // Verify Surah header and Side Margin header
    expect(find.text('سورة الفاتحة'), findsWidgets);
    expect(find.text('هامش القراءات'), findsOneWidget);

    // Default Hafs reading displays مَالِكِ
    expect(find.text('مَالِكِ'), findsWidgets);

    // Switch via quick chip to قالون (Qaloon reads مَلِكِ)
    await tester.ensureVisible(find.text('قالون').first);
    await tester.tap(find.text('قالون').first);
    await tester.pumpAndSettle();

    expect(find.text('قالون عن نافع'), findsOneWidget);
    expect(find.text('مَلِكِ'), findsWidgets);

    // Switch to قنبل (Qunbul reads السِّرَاطَ)
    await tester.ensureVisible(find.text('قنبل').first);
    await tester.tap(find.text('قنبل').first);
    await tester.pumpAndSettle();

    expect(find.text('قنبل عن ابن كثير'), findsOneWidget);
    expect(find.text('السِّرَاطَ'), findsWidgets);

    // Navigate to Qira'at comparison tab
    await tester.tap(find.text('مقارنة القراء'));
    await tester.pumpAndSettle();
    expect(find.text('مقارنة الروايات والقراءات'), findsOneWidget);

    // Navigate to Usul explorer tab
    await tester.tap(find.text('أصول القراءات'));
    await tester.pumpAndSettle();
    expect(find.text('أصول القراءات العشر (الشاطبية والدرة)'), findsOneWidget);
  });

  testWidgets('Mobile layout renders Mushaf and slide-over side margin cleanly', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const QiraatAshrApp());
    await tester.pumpAndSettle();

    expect(find.text('سورة الفاتحة'), findsWidgets);
    expect(find.text('هامش القراءات'), findsOneWidget);
  });
}
