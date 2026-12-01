import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:k_voca_3000/config/dependencies.dart';
import 'package:k_voca_3000/data/services/local/asset_bundle_loader_service.dart';
import 'package:k_voca_3000/data/services/local/database/app_database.dart';
import 'package:k_voca_3000/main.dart';
import 'package:material_ui/material_ui.dart';

import 'testing/fakes/fake_asset_bundle.dart';

void main() {
  testWidgets('KVocaApp이 3개 하단 탭을 렌더링하고 탭 전환이 정상 동작한다', (
    WidgetTester tester,
  ) async {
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

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const KVocaApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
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
}
