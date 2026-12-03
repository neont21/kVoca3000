import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:k_voca_3000/config/dependencies.dart';
import 'package:k_voca_3000/data/services/local/asset_bundle_loader_service.dart';
import 'package:k_voca_3000/data/services/local/database/app_database.dart';
import 'package:k_voca_3000/main.dart';
import 'package:material_ui/material_ui.dart';

import 'testing/fakes/fake_asset_bundle.dart';

ProviderContainer _createAppContainer() {
  final testDatabase = AppDatabase.forTesting(NativeDatabase.memory());
  addTearDown(testDatabase.close);

  final container = ProviderContainer(
    overrides: [
      appDatabaseProvider.overrideWithValue(testDatabase),
      assetBundleLoaderServiceProvider.overrideWithValue(
        AssetBundleLoaderService(
          assetBundle: FakeAssetBundle(const <String, String>{}),
        ),
      ),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  testWidgets('컴팩트 모바일 화면(390×844)에서 하단 NavigationBar 3개 탭이 정상 전환된다', (
    WidgetTester tester,
  ) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);

    final container = _createAppContainer();

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const KVocaApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
    expect(find.text('홈'), findsOneWidget);
    expect(find.text('단어 학습'), findsOneWidget);
    expect(find.text('구문·문법'), findsOneWidget);

    await tester.tap(find.text('단어 학습'));
    await tester.pumpAndSettle();
    expect(find.text('학습할 단어가 없습니다'), findsOneWidget);

    await tester.tap(find.text('구문·문법'));
    await tester.pumpAndSettle();
    expect(find.text('표시할 구문 예문이 없습니다'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('폴더블·대화면(840×840)에서 좌측 NavigationRail로 전환되고 3개 탭이 정상 동작한다', (
    WidgetTester tester,
  ) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(840, 840);
    addTearDown(tester.view.reset);

    final container = _createAppContainer();

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const KVocaApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);

    await tester.tap(find.text('단어 학습'));
    await tester.pumpAndSettle();
    expect(find.text('학습할 단어가 없습니다'), findsOneWidget);

    await tester.tap(find.text('구문·문법'));
    await tester.pumpAndSettle();
    expect(find.text('표시할 구문 예문이 없습니다'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}
