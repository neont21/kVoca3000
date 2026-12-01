import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:k_voca_3000/config/dependencies.dart';
import 'package:k_voca_3000/data/services/local/asset_bundle_loader_service.dart';
import 'package:k_voca_3000/data/services/local/database/app_database.dart';
import 'package:k_voca_3000/ui/core/themes/app_theme.dart';
import 'package:k_voca_3000/ui/grammar_track/widgets/grammar_track_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/fakes/fake_asset_bundle.dart';

void main() {
  testWidgets('끊어 읽기 토글과 어순 배열 퀴즈 정답 판정이 정상 동작한다', (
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

    await container.read(contentSyncRepositoryProvider).seedFromAssetsIfNeeded();

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.light(),
          home: const GrammarTrackScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // 첫 추천 문장(s_0001: Act now.) 및 끊어 읽기 범례 표시 확인
    expect(find.text('주어(S)'), findsOneWidget);
    expect(find.text('지금 행동하라.'), findsOneWidget);

    // 끊어 읽기 토글 OFF -> 범례 숨김
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(find.text('주어(S)'), findsNothing);

    // 어순 배열 퀴즈: 'Act' -> 'now.' 순서로 탭 후 정답 확인
    await tester.tap(find.widgetWithText(ChoiceChip, 'Act'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, 'now.'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('정답 확인'));
    await tester.pumpAndSettle();
    expect(find.text('정답입니다! 문장 구조를 정확히 배열했습니다.'), findsOneWidget);

    // Drift .watch() 스트림 구독을 먼저 해제한 뒤 DB 종료
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}
