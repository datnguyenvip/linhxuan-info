import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:linhxuan_smart_map/core/config/app_config.dart';
import 'package:linhxuan_smart_map/features/info/presentation/screens/information_screen.dart';
import 'package:linhxuan_smart_map/features/info/presentation/screens/ward_intro_screen.dart';
import 'package:linhxuan_smart_map/models/ward_info.dart';
import 'package:linhxuan_smart_map/models/ward_post.dart';
import 'package:linhxuan_smart_map/services/quarter_boundary_service.dart';
import 'package:linhxuan_smart_map/services/ward_post_moderation_service.dart';
import 'package:linhxuan_smart_map/services/ward_post_service.dart';

void main() {
  group('WardInfoData 63 -> 18 merger integrity', () {
    test('has exactly 18 new quarters covering 1..63 without duplicates', () {
      expect(WardInfoData.mergers.length, 18);

      final seen = <int>{};
      for (final merger in WardInfoData.mergers) {
        for (final oldNumber in merger.oldNumbers) {
          expect(
            seen.add(oldNumber),
            isTrue,
            reason: 'Khu phố cũ $oldNumber bị trùng lặp',
          );
        }
      }

      expect(seen.length, 63);
      for (var i = 1; i <= 63; i++) {
        expect(seen.contains(i), isTrue, reason: 'Thiếu Khu phố cũ $i');
      }
    });

    test('maps specific old quarters accurately', () {
      expect(WardInfoData.findByOldNumber(20)?.newNumber, 1);
      expect(WardInfoData.findByOldNumber(50)?.newNumber, 15);
      expect(WardInfoData.findByOldNumber(53)?.newNumber, 17);
      expect(WardInfoData.findByOldNumber(59)?.newNumber, 18);
      expect(WardInfoData.findByOldNumber(61)?.newNumber, 18);
      expect(WardInfoData.findByOldNumber(63)?.newNumber, 18);
    });

    test('parses Vietnamese old/new quarter queries', () {
      expect(WardInfoData.parseQuarterNumberQuery('50'), 50);
      expect(WardInfoData.parseQuarterNumberQuery('KP50'), 50);
      expect(WardInfoData.parseQuarterNumberQuery('khu phố 50'), 50);
      expect(WardInfoData.parseQuarterNumberQuery('50 cũ'), 50);
      expect(WardInfoData.parseQuarterNumberQuery('Khu 15 mới'), 15);
      expect(WardInfoData.parseQuarterNumberQuery('Nguyễn Văn A'), isNull);
    });

    test('headquarters address notes new Khu phố 15 and old Khu phố 50', () {
      expect(
        WardInfoData.headquartersAddress,
        contains('Khu phố 15 (Khu phố 50 cũ)'),
      );
    });
  });

  group('QuarterBoundary geometry', () {
    test('containsPoint accurately checks inside and outside points', () {
      const square = QuarterBoundary(
        id: 'KP-01',
        number: 1,
        name: 'Khu phố 1',
        center: LatLng(10.5, 106.5),
        polygon: [
          LatLng(10.0, 106.0),
          LatLng(10.0, 107.0),
          LatLng(11.0, 107.0),
          LatLng(11.0, 106.0),
        ],
      );

      expect(square.containsPoint(const LatLng(10.5, 106.5)), isTrue);
      expect(square.containsPoint(const LatLng(12.0, 106.5)), isFalse);
    });
  });

  testWidgets('WardIntroScreen renders ward info and filters old quarter 50', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: WardIntroScreen()),
    );
    await tester.pump();

    expect(find.text('Giới thiệu Phường Linh Xuân'), findsOneWidget);
    expect(find.textContaining('12,29 km²'), findsWidgets);
    expect(find.textContaining('158.334 người'), findsWidgets);

    final hqFinder = find.textContaining('Khu phố 15 (Khu phố 50 cũ)');
    await tester.scrollUntilVisible(
      hqFinder,
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(hqFinder, findsOneWidget);

    final searchField = find.byType(TextField);
    await tester.scrollUntilVisible(
      searchField,
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(searchField, '50');
    await tester.pump();

    expect(find.text('Khu phố 50 cũ → Khu phố 15 mới'), findsOneWidget);
  });

  group('Google Play policy compliance checks', () {
    test('official government sources use valid gov.vn or chinhphu.vn domains and exclude broken domains', () {
      expect(AppConfig.officialSources.length, 5);
      for (final source in AppConfig.officialSources) {
        expect(source.url, startsWith('https://'));
        expect(
          source.url.contains('.gov.vn') || source.url.contains('chinhphu.vn'),
          isTrue,
        );
        expect(source.url.contains('catphcm.bocongan.gov.vn'), isFalse);
        expect(source.url.contains('canhsatpccc.gov.vn'), isFalse);
      }
      expect(AppConfig.nonAffiliationFull, contains('KHÔNG đại diện'));
    });

    test('prohibited content filter catches abusive terms', () {
      expect(
        WardPostService.containsProhibitedContent('Cho vay tín dụng đen lãi thấp'),
        isTrue,
      );
      expect(
        WardPostService.containsProhibitedContent('Cho thuê phòng trọ sạch đẹp'),
        isFalse,
      );
    });

    test('moderation service hides posts, reviews, and blocks authors', () async {
      await WardPostModerationService.clearHiddenAndBlocked();
      const post1 = WardPost(
        id: 'p1',
        category: 'Cho thuê phòng trọ',
        content: 'Phòng trọ giá rẻ',
        authorName: 'Nguyễn Văn B',
        contactPhone: '0909123456',
      );
      const post2SameAuthor = WardPost(
        id: 'p2',
        category: 'Mua bán / Rao vặt',
        content: 'Bán bàn ghế cũ',
        authorName: 'Nguyễn Văn B',
        contactPhone: '0909123456',
      );

      var state = await WardPostModerationService.loadState();
      expect(WardPostModerationService.isVisible(post1, state), isTrue);

      state = await WardPostModerationService.hidePost('p1');
      expect(WardPostModerationService.isVisible(post1, state), isFalse);
      expect(WardPostModerationService.isVisible(post2SameAuthor, state), isTrue);

      state = await WardPostModerationService.blockAuthor(post1);
      expect(WardPostModerationService.isVisible(post2SameAuthor, state), isFalse);

      expect(
        WardPostModerationService.isReviewVisible(
          reviewId: 'r1',
          reviewerName: 'Trần Văn C',
          state: state,
        ),
        isTrue,
      );
      state = await WardPostModerationService.hideReview('r1');
      expect(
        WardPostModerationService.isReviewVisible(
          reviewId: 'r1',
          reviewerName: 'Trần Văn C',
          state: state,
        ),
        isFalse,
      );
      state = await WardPostModerationService.blockReviewer(
        reviewId: 'r2',
        reviewerName: 'Trần Văn C',
      );
      expect(
        WardPostModerationService.isReviewVisible(
          reviewId: 'r3',
          reviewerName: 'Trần Văn C',
          state: state,
        ),
        isFalse,
      );
    });

    testWidgets('InformationScreen displays disclaimer and privacy policy items', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(home: InformationScreen()),
      );
      await tester.pump();

      expect(find.textContaining('KHÔNG đại diện'), findsWidgets);
      expect(
        find.text('Chính sách quyền riêng tư & Xóa dữ liệu'),
        findsOneWidget,
      );
    });
  });
}
