import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:k_voca_3000/routing/routes.dart';
import 'package:k_voca_3000/ui/core/themes/app_dimensions.dart';
import 'package:k_voca_3000/ui/core/ui/state_views.dart';
import 'package:k_voca_3000/ui/home/view_models/home_ui_state.dart';
import 'package:k_voca_3000/ui/home/view_models/home_view_model.dart';
import 'package:k_voca_3000/ui/home/widgets/level_progress_card.dart';
import 'package:k_voca_3000/ui/home/widgets/track_launcher_card.dart';
import 'package:k_voca_3000/utils/app_exception.dart';
import 'package:material_ui/material_ui.dart';

/// 학습 현황 요약과 Track 1 · Track 2 진입 동선을 제공하는 홈 대시보드 화면입니다.
final class HomeScreen extends ConsumerWidget {
  /// [HomeScreen] 인스턴스를 생성합니다.
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final homeState = ref.watch(homeViewModelProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('케이보카 3000')),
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
          Text('오늘의 투 트랙 학습', style: textTheme.titleMedium),
          const SizedBox(height: AppDimensions.spacingMedium),
          TrackLauncherCard(
            icon: Icons.style_rounded,
            title: 'Track 1 · 수준별 단어 학습',
            subtitle: 'FSRS-5 간격 반복으로 기본 어휘 3,000단어 암기',
            badgeLabel: '복습 ${dashboard.dueReviewCount}개',
            onTap: () => context.go(AppRoutes.vocabTrack),
          ),
          const SizedBox(height: AppDimensions.spacingMedium),
          TrackLauncherCard(
            icon: Icons.menu_book_rounded,
            title: 'Track 2 · 단어 연계 구문·문법',
            subtitle: '학습·오답 단어 우선 출제 + 끊어 읽기 시각화',
            badgeLabel: '추천 ${dashboard.recommendedSentenceCount}문장',
            onTap: () => context.go(AppRoutes.grammarTrack),
          ),
          const SizedBox(height: AppDimensions.spacingExtraLarge),
          Text(
            '수준별 어휘 진도 (${dashboard.totalStudiedWords} / ${dashboard.totalWords})',
            style: textTheme.titleMedium,
          ),
          const SizedBox(height: AppDimensions.spacingMedium),
          for (final summary in dashboard.levelSummaries) ...<Widget>[
            LevelProgressCard(summary: summary),
            const SizedBox(height: AppDimensions.spacingSmall),
          ],
        ],
      ),
    );
  }
}
