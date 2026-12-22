import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linhxuan_smart_map/features/info/presentation/screens/information_screen.dart';
import 'package:linhxuan_smart_map/services/app_review_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('AppReviewService', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('triggers review only starting from 3rd positive action and respects 90-day cooldown', () async {
      var promptCalls = 0;
      final day0 = DateTime(2026, 12, 22);

      // Action 1 & 2: below threshold
      expect(
        await AppReviewService.recordPositiveAction(
          now: day0,
          isAvailableOverride: () async => true,
          requestReviewOverride: () async => promptCalls++,
        ),
        isFalse,
      );
      expect(
        await AppReviewService.recordPositiveAction(
          now: day0,
          isAvailableOverride: () async => true,
          requestReviewOverride: () async => promptCalls++,
        ),
        isFalse,
      );
      expect(promptCalls, 0);

      // Action 3: reaches threshold and prompts
      expect(
        await AppReviewService.recordPositiveAction(
          now: day0,
          isAvailableOverride: () async => true,
          requestReviewOverride: () async => promptCalls++,
        ),
        isTrue,
      );
      expect(promptCalls, 1);

      // Action 4 within cooldown (day + 30): should NOT prompt
      expect(
        await AppReviewService.recordPositiveAction(
          now: day0.add(const Duration(days: 30)),
          isAvailableOverride: () async => true,
          requestReviewOverride: () async => promptCalls++,
        ),
        isFalse,
      );
      expect(promptCalls, 1);

      // Action 5 after 90-day cooldown (day + 91): prompts again
      expect(
        await AppReviewService.recordPositiveAction(
          now: day0.add(const Duration(days: 91)),
          isAvailableOverride: () async => true,
          requestReviewOverride: () async => promptCalls++,
        ),
        isTrue,
      );
      expect(promptCalls, 2);
    });
  });

  testWidgets('InformationScreen displays Rate and Share actions', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: InformationScreen()),
    );
    await tester.pump();

    final rateFinder = find.text('Đánh giá ứng dụng');
    await tester.scrollUntilVisible(
      rateFinder,
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(rateFinder, findsOneWidget);

    final shareFinder = find.text('Chia sẻ Linh Xuân Info');
    await tester.scrollUntilVisible(
      shareFinder,
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(shareFinder, findsOneWidget);
  });
}
