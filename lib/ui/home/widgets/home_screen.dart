import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:k_voca_3000/config/dependencies.dart';
import 'package:k_voca_3000/routing/routes.dart';
import 'package:k_voca_3000/ui/account/view_models/account_sync_view_model.dart';
import 'package:k_voca_3000/ui/account/widgets/account_sync_sheet.dart';
import 'package:k_voca_3000/ui/core/themes/app_dimensions.dart';
import 'package:k_voca_3000/ui/core/ui/adaptive_layout.dart';
import 'package:k_voca_3000/ui/core/ui/state_views.dart';
import 'package:k_voca_3000/ui/core/ui/web_mobile_app_links.dart';
import 'package:k_voca_3000/ui/home/view_models/content_update_notice_provider.dart';
import 'package:k_voca_3000/ui/home/view_models/home_ui_state.dart';
import 'package:k_voca_3000/ui/home/view_models/home_view_model.dart';
import 'package:k_voca_3000/ui/home/widgets/content_update_notice_banner.dart';
import 'package:k_voca_3000/ui/home/widgets/level_progress_card.dart';
import 'package:k_voca_3000/ui/home/widgets/study_heatmap_card.dart';
import 'package:k_voca_3000/utils/app_exception.dart';
import 'package:material_ui/material_ui.dart';

/// 학습 잔디 히트맵과 수준별 어휘 진도 요약을 제공하는 홈 대시보드 화면입니다.
final class HomeScreen extends ConsumerWidget {
  /// [HomeScreen] 인스턴스를 생성합니다.
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final homeState = ref.watch(homeViewModelProvider);
    final accountState = ref.watch(accountSyncViewModelProvider);
    final isOnline = ref.watch(isOnlineStreamProvider).value ?? true;
    final updateNotice = ref.watch(contentUpdateNoticeProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('케이보카 3000'),
        actions: <Widget>[
          _AccountActionButton(
            isSignedIn: accountState.isSignedIn,
            isOnline: isOnline,
            isSyncing: accountState.isBusy,
            onPressed: () {
              AccountSyncSheet.show(context).whenComplete(() {
                ref.read(accountSyncViewModelProvider.notifier).clearFeedback();
              });
            },
          ),
        ],
      ),
      body: homeState.when(
        loading: () => const LoadingStateView(message: '학습 현황을 불러오는 중입니다.'),
        error: (error, stackTrace) => ErrorStateView(
          message: error is AppException
              ? error.userMessage
              : '학습 현황을 불러오는 중 알 수 없는 오류가 발생했습니다.',
          onRetry: () => ref.read(homeViewModelProvider.notifier).refresh(),
        ),
        data: (dashboard) => _HomeDashboardBody(
          dashboard: dashboard,
          updateNotice: updateNotice,
          onDismissUpdateNotice: () =>
              ref.read(contentUpdateNoticeProvider.notifier).dismiss(),
          onRefresh: () => ref.read(homeViewModelProvider.notifier).refresh(),
        ),
      ),
    );
  }
}

final class _HomeDashboardBody extends StatelessWidget {
  const _HomeDashboardBody({
    required this.dashboard,
    required this.updateNotice,
    required this.onDismissUpdateNotice,
    required this.onRefresh,
  });

  final HomeUiState dashboard;
  final String? updateNotice;
  final VoidCallback onDismissUpdateNotice;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final heatmapCard = StudyHeatmapCard(
      todayVocabCount: dashboard.todayVocabCount,
      todayGrammarCount: dashboard.todayGrammarCount,
      currentStreakDays: dashboard.currentStreakDays,
      hasMetDailyGoal: dashboard.hasMetDailyGoal,
      heatmapDays: dashboard.heatmapDays,
    );
    final levelProgressSection = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Semantics(
          header: true,
          child: Text(
            '수준별 어휘 진도 (${dashboard.totalStudiedWords} / ${dashboard.totalWords})',
            style: textTheme.titleMedium,
          ),
        ),
        const SizedBox(height: AppDimensions.spacingMedium),
        for (final summary in dashboard.levelSummaries) ...<Widget>[
          LevelProgressCard(
            summary: summary,
            onTap: () => context.push(AppRoutes.levelWordsPath(summary.level)),
          ),
          const SizedBox(height: AppDimensions.spacingSmall),
        ],
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final useTwoPane = constraints.maxWidth >= AdaptiveBreakpoints.medium;

        return RefreshIndicator(
          onRefresh: onRefresh,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: useTwoPane
                ? const EdgeInsets.symmetric(
                    horizontal: AppDimensions.spacingExtraLarge,
                    vertical: AppDimensions.spacingLarge,
                  )
                : AppDimensions.screenPadding,
            child: AdaptiveContentContainer(
              maxWidth: AdaptiveBreakpoints.listContentMaxWidth,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  if (updateNotice case final noticeMessage?) ...<Widget>[
                    ContentUpdateNoticeBanner(
                      message: noticeMessage,
                      onDismiss: onDismissUpdateNotice,
                    ),
                    const SizedBox(height: AppDimensions.spacingLarge),
                  ],
                  if (useTwoPane)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(flex: 6, child: heatmapCard),
                        SizedBox(
                          width: AdaptiveBreakpoints.verticalHingeGap(context),
                        ),
                        Expanded(flex: 5, child: levelProgressSection),
                      ],
                    )
                  else ...<Widget>[
                    heatmapCard,
                    const SizedBox(height: AppDimensions.spacingExtraLarge),
                    levelProgressSection,
                  ],
                  if (kIsWeb && !useTwoPane) ...<Widget>[
                    const SizedBox(height: AppDimensions.spacingMedium),
                    const WebMobileAppLinks(
                      layout: WebMobileAppLinksLayout.inlineFooter,
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// 홈 `AppBar` 우측 카드 정렬선(16pt)에 맞춘 `32pt` 컴팩트 원형 계정·동기화 버튼입니다.
///
/// 비로그인 시 아래 카드와 동일한 `surfaceContainerLow` + `outlineVariant` 테두리 톤으로
/// 시각적 무게를 낮추고, 로그인 상태에서 오프라인이면 `cloud_off` 아이콘으로 전환합니다.
final class _AccountActionButton extends StatelessWidget {
  const _AccountActionButton({
    required this.isSignedIn,
    required this.isOnline,
    required this.isSyncing,
    required this.onPressed,
  });

  final bool isSignedIn;
  final bool isOnline;
  final bool isSyncing;
  final VoidCallback onPressed;

  static const double _avatarIconSize = 18;
  static const double _syncSpinnerSize = 16;
  static const double _syncSpinnerStrokeWidth = 2;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isSignedInOffline = isSignedIn && !isOnline;
    final showSyncSpinner = isSignedIn && isOnline && isSyncing;
    final tooltipText = showSyncSpinner
        ? '클라우드 동기화 진행 중'
        : (isSignedInOffline ? '오프라인 상태 (학습 가능)' : '계정 및 동기화');
    final semanticLabel = switch ((isSignedIn, isOnline, isSyncing)) {
      (true, true, true) => '계정 및 동기화 (백그라운드 동기화 진행 중)',
      (true, true, false) => '계정 및 동기화 (로그인됨)',
      (true, false, _) => '계정 및 동기화 (오프라인 상태, 학습 가능)',
      (false, _, _) => '계정 및 동기화',
    };

    final containerColor = switch ((isSignedIn, isOnline)) {
      (true, true) => colorScheme.primaryContainer,
      (true, false) => colorScheme.surfaceContainerHigh,
      (false, _) => colorScheme.surfaceContainerLow,
    };
    final iconColor = switch ((isSignedIn, isOnline)) {
      (true, true) => colorScheme.onPrimaryContainer,
      _ => colorScheme.onSurfaceVariant,
    };
    final iconData = switch ((isSignedIn, isOnline)) {
      (true, true) => Icons.cloud_done_rounded,
      (true, false) => Icons.cloud_off_rounded,
      (false, _) => Icons.person_outline_rounded,
    };

    return Padding(
      // 48pt 터치 영역 내 중앙 배치된 32pt 원의 우측 여백(8pt) + 외부 8pt = 16pt
      // 아래 카드 좌우 패딩(AppDimensions.screenPadding = 16pt)과 수직선을 일치시킵니다.
      padding: const EdgeInsets.only(right: AppDimensions.spacingSmall),
      child: Tooltip(
        message: tooltipText,
        excludeFromSemantics: true,
        child: Semantics(
          button: true,
          label: semanticLabel,
          child: InkResponse(
            onTap: onPressed,
            radius: AppDimensions.radiusExtraLarge,
            child: SizedBox(
              width: AppDimensions.minTouchTargetSize,
              height: AppDimensions.minTouchTargetSize,
              child: Center(
                child: Container(
                  width: AppDimensions.spacingDoubleExtraLarge,
                  height: AppDimensions.spacingDoubleExtraLarge,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: containerColor,
                    border: isSignedIn && isOnline
                        ? null
                        : Border.all(
                            color: colorScheme.outlineVariant,
                            width: AppDimensions.borderWidthThin,
                          ),
                  ),
                  child: showSyncSpinner
                      ? Center(
                          child: SizedBox(
                            width: _syncSpinnerSize,
                            height: _syncSpinnerSize,
                            child: CircularProgressIndicator(
                              strokeWidth: _syncSpinnerStrokeWidth,
                              color: iconColor,
                            ),
                          ),
                        )
                      : Icon(
                          iconData,
                          size: _avatarIconSize,
                          color: iconColor,
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
