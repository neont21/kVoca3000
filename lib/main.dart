import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:k_voca_3000/config/app_check_bootstrap.dart';
import 'package:k_voca_3000/config/app_licenses.dart';
import 'package:k_voca_3000/config/dependencies.dart';
import 'package:k_voca_3000/config/url_strategy.dart';
import 'package:k_voca_3000/firebase_options.dart';
import 'package:k_voca_3000/routing/app_router.dart';
import 'package:k_voca_3000/ui/core/themes/app_theme.dart';
import 'package:k_voca_3000/ui/grammar_track/view_models/grammar_track_view_model.dart';
import 'package:k_voca_3000/ui/home/view_models/content_update_notice_provider.dart';
import 'package:k_voca_3000/ui/home/view_models/home_view_model.dart';
import 'package:k_voca_3000/ui/vocab_track/view_models/vocab_track_view_model.dart';
import 'package:k_voca_3000/utils/result.dart';
import 'package:material_ui/material_ui.dart';

/// 케이보카 3000 애플리케이션 진입점입니다.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  configureUrlStrategy();
  AppLicenses.registerDataLicenses();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await AppCheckBootstrap.activateIfConfigured();
  runApp(const ProviderScope(child: KVocaApp()));
}

/// Material 3 디자인 시스템과 `go_router`를 최상위에 구성하는 루트 위젯입니다.
///
/// 앱 시작 시 로컬 DB로 즉시 렌더링하며, 온라인 상태인 경우 백그라운드에서
/// 원격 정적 번들(`bundles/latest/`)의 상위 버전 여부를 비동기 논블로킹으로 점검합니다.
final class KVocaApp extends ConsumerStatefulWidget {
  /// [KVocaApp] 인스턴스를 생성합니다.
  const KVocaApp({super.key});

  @override
  ConsumerState<KVocaApp> createState() => _KVocaAppState();
}

final class _KVocaAppState extends ConsumerState<KVocaApp> {
  late final AppLifecycleListener _lifecycleListener;

  @override
  void initState() {
    super.initState();
    _lifecycleListener = AppLifecycleListener(
      onHide: _syncPendingChangesInBackground,
      onPause: _syncPendingChangesInBackground,
    );
    unawaited(_syncRemoteBundleInBackground());
    unawaited(_syncUserDataOnAppStart());
    ref.read(ttsAvailabilityProvider);
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();
    super.dispose();
  }

  Future<void> _syncUserDataOnAppStart() async {
    final summary = await ref
        .read(autoSyncCoordinatorProvider)
        .syncOnAppStart();
    if (!mounted || summary == null || summary.totalSyncedRecords == 0) {
      return;
    }
    _invalidateLearningTabs();
  }

  void _syncPendingChangesInBackground() {
    unawaited(ref.read(autoSyncCoordinatorProvider).syncIfPending());
  }

  void _invalidateLearningTabs() {
    ref.invalidate(homeViewModelProvider);
    ref.invalidate(vocabTrackViewModelProvider);
    ref.invalidate(grammarTrackViewModelProvider);
  }

  Future<void> _syncRemoteBundleInBackground() async {
    final isOnline = await ref
        .read(networkStatusServiceProvider)
        .checkIsOnline();
    if (!mounted || !isOnline) {
      return;
    }

    final contentRepository = ref.read(contentSyncRepositoryProvider);
    final seedResult = await contentRepository.seedFromAssetsIfNeeded();
    switch (seedResult) {
      case Ok():
        break;
      case Error():
        return;
    }
    if (!mounted) {
      return;
    }

    final remoteResult = await contentRepository.syncFromRemoteIfNewer();
    if (!mounted) {
      return;
    }
    switch (remoteResult) {
      case Ok(value: final appliedManifest?):
        final updateNotice = appliedManifest.updateNotice?.trim();
        if (updateNotice != null && updateNotice.isNotEmpty) {
          ref
              .read(contentUpdateNoticeProvider.notifier)
              .showNotice(updateNotice);
        }
        // 원격에서 상위 번들이 적용된 경우에만 학습 탭 ViewModel을 무효화해 즉시 반영합니다.
        _invalidateLearningTabs();
      case Ok(value: null):
        break;
      case Error():
        // 오프라인·네트워크 장애 시 기존 로컬 번들로 정상 학습을 계속합니다.
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: '케이보카 3000',
      debugShowCheckedModeBanner: false,
      locale: const Locale('ko', 'KR'),
      supportedLocales: const [Locale('ko', 'KR')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      routerConfig: router,
    );
  }
}
