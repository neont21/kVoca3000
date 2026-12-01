import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:k_voca_3000/config/dependencies.dart';
import 'package:k_voca_3000/data/services/local/asset_bundle_loader_service.dart';
import 'package:k_voca_3000/data/services/local/database/app_database.dart';
import 'package:k_voca_3000/ui/core/themes/app_theme.dart';
import 'package:k_voca_3000/ui/vocab_track/widgets/vocab_track_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/fakes/fake_asset_bundle.dart';

void main() {
  testWidgets('플래시카드 공개 후 FSRS 평점 제출 시 다음 카드로 전환된다', (
    WidgetTester tester,
  ) async {
    final testDatabase = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(testDatabase.close);

    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(testDatabase),
        assetBundleLoaderServiceProvider.overrideWithValue(
          AssetBundleLoaderService(
            assetBundle: FakeAssetBundle.sampleCoreBundle(),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);

    // 샘플 2개 단어(act, compose) 시딩
    await container.read(contentSyncRepositoryProvider).seedFromAssetsIfNeeded();

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.light(),
          home: const VocabTrackScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // 첫 카드 앞면(act) 표시, 뜻은 아직 숨김
    expect(find.text('act'), findsOneWidget);
    expect(find.text('행동하다'), findsNothing);

    // 뜻과 예문 보기 탭 -> 뒷면 및 FSRS 4단계 버튼 노출
    await tester.tap(find.text('뜻과 예문 보기'));
    await tester.pumpAndSettle();
    expect(find.text('행동하다'), findsOneWidget);
    expect(find.text('Act now.'), findsOneWidget);
    expect(find.text('알맞음'), findsOneWidget);

    // '알맞음(Good)' 평점 제출 -> 다음 카드(compose)로 전환
    await tester.tap(find.text('알맞음'));
    await tester.pumpAndSettle();
    expect(find.text('compose'), findsOneWidget);
  });
}
