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
  testWidgets('단어 단위 끊어 읽기 퀴즈의 오답 이유 자동 해설과 정답 판정이 정상 동작한다', (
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

    // 바로 끊어 읽기 퀴즈 화면 표시 (구문 독해 모드 없음)
    expect(find.text('구문 독해'), findsNothing);
    expect(find.text('Act'), findsOneWidget);

    // 1. 오답 테스트: 기본 브러시 '주어(S)'로 'Act'(동사)를 칠하고 제출 -> 오답 이유 해설 노출
    await tester.tap(find.text('Act'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('정답 확인'));
    await tester.pumpAndSettle();

    expect(find.text('오답 이유 해설'), findsOneWidget);
    expect(
      find.textContaining('"Act" 부분은 주어(S)로 표시했지만'),
      findsOneWidget,
    );
    expect(find.text('오답 복습 (1)'), findsOneWidget);

    // 오답 복습 칩 탭 -> 틀린 문장(Act now.)만 단독 필터링되어 유지됨
    await tester.tap(find.text('오답 복습 (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Act'), findsOneWidget);

    // 2. '동사(V)' 브러시로 수정해 다시 제출 -> 정답 판정 및 완료 카운트 증가
    await tester.tap(find.text('동사(V)').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Act'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('정답 확인'));
    await tester.pumpAndSettle();

    expect(
      find.text('정답입니다! 문장의 핵심 구조를 정확히 파악했습니다.'),
      findsOneWidget,
    );
    expect(find.text('지금 행동하라.'), findsOneWidget);
    expect(find.text('완료 1/2'), findsOneWidget);

    // 마지막 오답 문장 졸업 후 '다음 구문' 탭 -> 기존 항목 재노출 없이 빈 오답 상태 표시
    final nextSentenceButton = find.textContaining('다음 구문');
    await tester.ensureVisible(nextSentenceButton);
    await tester.pumpAndSettle();
    await tester.tap(nextSentenceButton);
    await tester.pumpAndSettle();
    expect(find.text('오답 복습할 구문이 없습니다'), findsOneWidget);
    expect(find.text('전체 구문으로 돌아가기'), findsOneWidget);

    // Drift .watch() 스트림 구독을 먼저 해제한 뒤 DB 종료
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}
