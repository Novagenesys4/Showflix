import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:showflix/core/app_theme.dart';
import 'package:showflix/widgets/app_buttons.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('compact action buttons keep their labels within the button', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 164,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PrimaryActionButton(
                    label: 'Avatar',
                    icon: Icons.photo_camera_outlined,
                    height: 40,
                    onPressed: () {},
                  ),
                  SecondaryActionButton(
                    label: 'Partager',
                    icon: Icons.ios_share_rounded,
                    height: 40,
                    onPressed: () {},
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final primaryRect = tester.getRect(find.byType(ElevatedButton));
    final primaryLabelRect = tester.getRect(find.text('Avatar'));
    final secondaryRect = tester.getRect(find.byType(OutlinedButton));
    final secondaryLabelRect = tester.getRect(find.text('Partager'));
    final primaryStyle = tester
        .widget<ElevatedButton>(find.byType(ElevatedButton))
        .style!;
    final secondaryStyle = tester
        .widget<OutlinedButton>(find.byType(OutlinedButton))
        .style!;

    expect(primaryRect.height, 40);
    expect(primaryStyle.padding!.resolve({})!.vertical, lessThanOrEqualTo(16));
    expect(primaryLabelRect.top, greaterThanOrEqualTo(primaryRect.top));
    expect(primaryLabelRect.bottom, lessThanOrEqualTo(primaryRect.bottom));
    expect(secondaryRect.height, 40);
    expect(
      secondaryStyle.padding!.resolve({})!.vertical,
      lessThanOrEqualTo(16),
    );
    expect(secondaryLabelRect.top, greaterThanOrEqualTo(secondaryRect.top));
    expect(secondaryLabelRect.bottom, lessThanOrEqualTo(secondaryRect.bottom));
    expect(tester.takeException(), isNull);
  });
}
