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

    // 첫 카드 앞면 표시 (전체 셔플이므로 act 또는 compose 중 하나), 뜻은 아직 숨김
    final isActFirst = find.text('act').evaluate().isNotEmpty;
    final firstHeadword = isActFirst ? 'act' : 'compose';
    final firstMeaning = isActFirst ? '행동하다' : '구성하다';
    final firstExample = isActFirst ? 'Act now.' : 'She composed a song.';
    final secondHeadword = isActFirst ? 'compose' : 'act';

    expect(find.text(firstHeadword), findsOneWidget);
    expect(find.text(firstMeaning), findsNothing);

    // 뜻과 예문 보기 탭 -> 뒷면 및 FSRS 4단계 버튼 노출
    await tester.tap(find.text('뜻과 예문 보기'));
    await tester.pumpAndSettle();
    expect(find.text(firstMeaning), findsOneWidget);
    expect(find.text(firstExample), findsOneWidget);
    expect(find.text('보통'), findsOneWidget);

    // '보통(Good)' 평점 제출 -> 다음 카드로 전환
    await tester.tap(find.text('보통'));
    await tester.pumpAndSettle();
    expect(find.text(secondHeadword), findsOneWidget);
  });

  testWidgets('4지선다 퀴즈 모드 채점 후 세션 완료 시 추가 학습을 계속할 수 있다', (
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
          home: const VocabTrackScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // 4지선다 퀴즈 모드로 전환
    await tester.tap(find.text('4지선다 퀴즈'));
    await tester.pumpAndSettle();

    final isActFirst = find.text('act').evaluate().isNotEmpty;
    final firstMeaning = isActFirst ? '행동하다' : '구성하다';
    final secondHeadword = isActFirst ? 'compose' : 'act';
    final wrongMeaningForSecond = firstMeaning;

    // 정답 보기 탭 -> 확신도 선택 버튼(긴가민가/보통/확실함) 노출
    await tester.tap(find.text(firstMeaning));
    await tester.pumpAndSettle();
    expect(find.text('정답입니다! 아래에서 확신도를 선택해 주세요.'), findsOneWidget);
    expect(find.text('긴가민가'), findsOneWidget);
    expect(find.text('확실함'), findsOneWidget);

    // '긴가민가(Hard)' 선택 -> 다음 단어로 즉시 전환
    await tester.tap(find.text('긴가민가'));
    await tester.pumpAndSettle();
    expect(find.text(secondHeadword), findsOneWidget);

    // 두 번째 단어에서 오답 선택 -> 오답 피드백 표시
    await tester.tap(find.text(wrongMeaningForSecond));
    await tester.pumpAndSettle();
    expect(find.text('오답입니다! 다시 학습 대상에 등록되었습니다.'), findsOneWidget);

    await tester.tap(find.text('다음 단어'));
    await tester.pumpAndSettle();

    expect(find.text('이번 학습 세션을 마쳤습니다!'), findsOneWidget);
    expect(find.text('자유 복습 계속하기'), findsOneWidget);

    // 학습 필터 바텀시트에서 '오답 복습 (1)' 활성화 -> 틀렸던 단어만 단독 로드됨
    await tester.tap(find.text('학습 필터'));
    await tester.pumpAndSettle();
    expect(find.text('오답 복습 (1)'), findsOneWidget);
    await tester.tap(find.text('오답 복습 (1)'));
    await tester.pumpAndSettle();
    Navigator.of(tester.element(find.text('단어 학습 필터'))).pop();
    await tester.pumpAndSettle();
    expect(find.text(secondHeadword), findsOneWidget);
  });

  testWidgets('확실한 단어 숨기기 옵션 활성화 시 확실함으로 평가한 단어가 제외된다', (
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
          home: const VocabTrackScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // 학습 필터 바텀시트에서 확실한 단어 숨기기 활성화 후 닫고 4지선다 퀴즈 전환
    await tester.tap(find.text('학습 필터'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('확실한 단어 숨기기'));
    await tester.pumpAndSettle();
    Navigator.of(tester.element(find.text('단어 학습 필터'))).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text('4지선다 퀴즈'));
    await tester.pumpAndSettle();

    final isActFirst = find.text('act').evaluate().isNotEmpty;
    final firstMeaning = isActFirst ? '행동하다' : '구성하다';
    final secondHeadword = isActFirst ? 'compose' : 'act';
    final secondMeaning = isActFirst ? '구성하다' : '행동하다';

    // 첫 단어를 정답 + '확실함'으로 평가 -> 상단 요약 바에 제외 카운트 (1) 반영
    await tester.tap(find.text(firstMeaning));
    await tester.pumpAndSettle();
    await tester.tap(find.text('확실함'));
    await tester.pumpAndSettle();
    expect(find.textContaining('확실함 숨김 (1)'), findsOneWidget);

    // 두 번째 단어를 정답 + '보통'으로 평가 -> 세션 완료 후 자유 복습 시 두 번째 단어만 재출제됨
    await tester.tap(find.text(secondMeaning));
    await tester.pumpAndSettle();
    await tester.tap(find.text('보통'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('자유 복습 계속하기'));
    await tester.pumpAndSettle();
    expect(find.text(secondHeadword), findsOneWidget);
  });
}
