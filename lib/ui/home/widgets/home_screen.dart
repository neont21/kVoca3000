import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:k_voca_3000/routing/routes.dart';
import 'package:k_voca_3000/ui/account/view_models/account_sync_view_model.dart';
import 'package:k_voca_3000/ui/account/widgets/account_sync_sheet.dart';
import 'package:k_voca_3000/ui/core/themes/app_dimensions.dart';
import 'package:k_voca_3000/ui/core/ui/state_views.dart';
import 'package:k_voca_3000/ui/home/view_models/home_ui_state.dart';
import 'package:k_voca_3000/ui/home/view_models/home_view_model.dart';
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

    return Scaffold(
      appBar: AppBar(
        title: const Text('케이보카 3000'),
        actions: <Widget>[
          _AccountActionButton(
            isSignedIn: accountState.isSignedIn,
            onPressed: () => AccountSyncSheet.show(context),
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
          onRefresh: () => ref.read(homeViewModelProvider.notifier).refresh(),
        ),
      ),
    );
  }
}

final class _HomeDashboardBody extends StatelessWidget {
  const _HomeDashboardBody({
    required this.dashboard,
    required this.onRefresh,
  });

  final HomeUiState dashboard;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        padding: AppDimensions.screenPadding,
        children: <Widget>[
          StudyHeatmapCard(
            todayVocabCount: dashboard.todayVocabCount,
            todayGrammarCount: dashboard.todayGrammarCount,
            currentStreakDays: dashboard.currentStreakDays,
            hasMetDailyGoal: dashboard.hasMetDailyGoal,
            heatmapDays: dashboard.heatmapDays,
          ),
          const SizedBox(height: AppDimensions.spacingExtraLarge),
          Text(
            '수준별 어휘 진도 (${dashboard.totalStudiedWords} / ${dashboard.totalWords})',
            style: textTheme.titleMedium,
          ),
          const SizedBox(height: AppDimensions.spacingMedium),
          for (final summary in dashboard.levelSummaries) ...<Widget>[
            LevelProgressCard(
              summary: summary,
              onTap: () =>
                  context.push(AppRoutes.levelWordsPath(summary.level)),
            ),
            const SizedBox(height: AppDimensions.spacingSmall),
          ],
        ],
      ),
    );
  }
}

/// 홈 `AppBar` 우측 카드 정렬선(16pt)에 맞춘 `32pt` 컴팩트 원형 계정·동기화 버튼입니다.
///
/// 비로그인 시 아래 카드와 동일한 `surfaceContainerLow` + `outlineVariant` 테두리 톤으로
/// 시각적 무게를 낮추고, `48×48pt` 터치 영역과 동심원 리플을 유지합니다.
final class _AccountActionButton extends StatelessWidget {
  const _AccountActionButton({
    required this.isSignedIn,
    required this.onPressed,
  });

  final bool isSignedIn;
  final VoidCallback onPressed;

  static const double _avatarIconSize = 18;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      // 48pt 터치 영역 내 중앙 배치된 32pt 원의 우측 여백(8pt) + 외부 8pt = 16pt
      // 아래 카드 좌우 패딩(AppDimensions.screenPadding = 16pt)과 수직선을 일치시킵니다.
      padding: const EdgeInsets.only(right: AppDimensions.spacingSmall),
      child: Tooltip(
        message: '계정 및 동기화',
        child: Semantics(
          button: true,
          label: '계정 및 동기화',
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
                    color: isSignedIn
                        ? colorScheme.primaryContainer
                        : colorScheme.surfaceContainerLow,
                    border: isSignedIn
                        ? null
                        : Border.all(
                            color: colorScheme.outlineVariant,
                            width: AppDimensions.borderWidthThin,
                          ),
                  ),
                  child: Icon(
                    isSignedIn
                        ? Icons.cloud_done_rounded
                        : Icons.person_outline_rounded,
                    size: _avatarIconSize,
                    color: isSignedIn
                        ? colorScheme.onPrimaryContainer
                        : colorScheme.onSurfaceVariant,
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
