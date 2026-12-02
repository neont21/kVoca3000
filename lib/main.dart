import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:k_voca_3000/firebase_options.dart';
import 'package:k_voca_3000/routing/app_router.dart';
import 'package:k_voca_3000/ui/core/themes/app_theme.dart';
import 'package:material_ui/material_ui.dart';

/// 케이보카 3000 애플리케이션 진입점입니다.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const ProviderScope(child: KVocaApp()));
}

/// Material 3 디자인 시스템과 `go_router`를 최상위에 구성하는 루트 위젯입니다.
final class KVocaApp extends ConsumerWidget {
  /// [KVocaApp] 인스턴스를 생성합니다.
  const KVocaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: '케이보카 3000',
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      routerConfig: router,
    );
  }
}
