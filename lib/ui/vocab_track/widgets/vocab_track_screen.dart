import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:k_voca_3000/ui/core/themes/app_dimensions.dart';
import 'package:k_voca_3000/ui/core/ui/state_views.dart';
import 'package:k_voca_3000/ui/vocab_track/view_models/vocab_track_ui_state.dart';
import 'package:k_voca_3000/ui/vocab_track/view_models/vocab_track_view_model.dart';
import 'package:k_voca_3000/ui/vocab_track/widgets/fsrs_rating_bar.dart';
import 'package:k_voca_3000/ui/vocab_track/widgets/level_filter_bar.dart';
import 'package:k_voca_3000/ui/vocab_track/widgets/vocab_flashcard.dart';
import 'package:k_voca_3000/utils/app_exception.dart';
import 'package:material_ui/material_ui.dart';

/// Track 1 수준별 단어 학습 및 FSRS-5 복습 세션을 제공하는 화면입니다.
final class VocabTrackScreen extends ConsumerWidget {
  /// [VocabTrackScreen] 인스턴스를 생성합니다.
  const VocabTrackScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trackState = ref.watch(vocabTrackViewModelProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('단어 학습')),
      body: trackState.when(
        loading: () => const LoadingStateView(message: '단어 학습 세션을 준비하는 중입니다.'),
        error: (error, stackTrace) => ErrorStateView(
          message: error is AppException
              ? error.userMessage
              : '단어 학습 세션을 불러오는 중 오류가 발생했습니다.',
          onRetry: () =>
              ref.read(vocabTrackViewModelProvider.notifier).reloadSession(),
        ),
        data: (session) => _VocabTrackBody(session: session),
      ),
    );
  }
}

final class _VocabTrackBody extends ConsumerWidget {
  const _VocabTrackBody({required this.session});

  final VocabTrackUiState session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(vocabTrackViewModelProvider.notifier);
    final currentCard = session.currentCard;

    return Padding(
      padding: AppDimensions.screenPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          LevelFilterBar(
            selectedLevels: session.selectedLevels,
            onToggle: notifier.toggleLevelFilter,
          ),
          const SizedBox(height: AppDimensions.spacingMedium),
          if (currentCard == null)
            Expanded(
              child: EmptyStateView(
                icon: Icons.check_circle_outline_rounded,
                title: session.completedCount > 0
                    ? '오늘의 단어 학습을 마쳤습니다!'
                    : '학습할 단어가 없습니다',
                subtitle: session.completedCount > 0
                    ? '이번 세션에서 ${session.completedCount}개 단어를 학습했습니다.'
                    : '선택한 범위에 등록된 어휘 번들을 확인해 주세요.',
              ),
            )
          else ...<Widget>[
            LinearProgressIndicator(
              value: session.queue.isEmpty
                  ? 0
                  : session.currentIndex / session.queue.length,
            ),
            const SizedBox(height: AppDimensions.spacingLarge),
            Expanded(
              child: SingleChildScrollView(
                child: VocabFlashcard(
                  card: currentCard,
                  isRevealed: session.isRevealed,
                  onReveal: notifier.revealAnswer,
                ),
              ),
            ),
            const SizedBox(height: AppDimensions.spacingLarge),
            if (session.isRevealed)
              FsrsRatingBar(
                intervalPreviews: session.intervalPreviews,
                onRate: notifier.submitRating,
              )
            else
              FilledButton(
                onPressed: notifier.revealAnswer,
                child: const Text('뜻과 예문 보기'),
              ),
          ],
        ],
      ),
    );
  }
}
