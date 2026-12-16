import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lovy/core/theme/lovy_theme.dart';
import 'package:lovy/shared/widgets/ds/lovy_bottom_sheet.dart';

void main() {
  Future<void> open(WidgetTester tester, {int rows = 40}) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, _) => MaterialApp(
          theme: LovyTheme.light(),
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => LovyBottomSheet.show<void>(
                context: context,
                builder: (_) => LovyBottomSheet(
                  title: 'Title',
                  child: Column(
                    children: [
                      for (var i = 0; i < rows; i++)
                        SizedBox(height: 50, child: Text('row $i')),
                    ],
                  ),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('Title'), findsOneWidget);
  }

  /// A slow drag, so only the distance counts.
  Future<void> drag(WidgetTester tester, String from, double dy) async {
    await tester.timedDrag(
      find.text(from),
      Offset(0, dy),
      const Duration(seconds: 1),
    );
    await tester.pumpAndSettle();
  }

  for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
    final variant = TargetPlatformVariant.only(platform);

    testWidgets('pulling long content down dismisses', (tester) async {
      await open(tester);
      await drag(tester, 'row 2', 250);
      expect(find.text('Title'), findsNothing);
    }, variant: variant);

    testWidgets('a quick swipe down dismisses', (tester) async {
      await open(tester);
      await tester.fling(find.text('row 2'), const Offset(0, 80), 1500);
      await tester.pumpAndSettle();
      expect(find.text('Title'), findsNothing);
    }, variant: variant);

    testWidgets('a short pull springs back', (tester) async {
      await open(tester);
      final top = tester.getTopLeft(find.text('Title'));
      await drag(tester, 'row 2', 60);
      expect(tester.getTopLeft(find.text('Title')), top);
    }, variant: variant);

    testWidgets('scrolled content scrolls back without dismissing',
        (tester) async {
      await open(tester);
      final top = tester.getTopLeft(find.text('row 2'));
      await drag(tester, 'row 5', -250);
      expect(tester.getTopLeft(find.text('row 2')).dy, lessThan(top.dy - 200));
      await drag(tester, 'row 8', 150);
      expect(find.text('Title'), findsOneWidget);
    }, variant: variant);

    testWidgets('dragging the title dismisses', (tester) async {
      await open(tester);
      await drag(tester, 'Title', 500);
      expect(find.text('Title'), findsNothing);
    }, variant: variant);

    testWidgets('short content dismisses too', (tester) async {
      await open(tester, rows: 4);
      await drag(tester, 'row 0', 250);
      expect(find.text('Title'), findsNothing);
    }, variant: variant);
  }
}
