import 'package:k_voca_3000/ui/core/themes/app_dimensions.dart';
import 'package:k_voca_3000/ui/core/themes/learning_semantic_theme.dart';
import 'package:k_voca_3000/ui/core/ui/adaptive_layout.dart';
import 'package:k_voca_3000/ui/core/ui/bookmark_toggle_button.dart';
import 'package:k_voca_3000/ui/core/ui/level_badge.dart';
import 'package:k_voca_3000/ui/core/ui/pronunciation_button.dart';
import 'package:k_voca_3000/ui/vocab_track/view_models/vocab_track_ui_state.dart';
import 'package:material_ui/material_ui.dart';

/// Track 1 4지선다 객관식 어휘 퀴즈 카드 위젯입니다.
///
/// 상단에 영어 표제어와 발음기호를 표시하고, 하단에 4개의 한국어 뜻 보기를 제시합니다.
/// 사용자가 보기를 선택하면 정답·오답 하이라이트와 연결된 예문을 즉시 공개합니다.
final class VocabQuizCard extends StatelessWidget {
  /// [VocabQuizCard] 인스턴스를 생성합니다.
  const VocabQuizCard({
    super.key,
    required this.card,
    required this.options,
    required this.selectedOptionIndex,
    required this.onSelectOption,
    this.isBookmarked = false,
    this.onToggleBookmark,
    this.onSpeakText,
  });

  /// 현재 출제 중인 단어 학습 카드.
  final VocabStudyCard card;

  /// 4지선다 보기 목록.
  final List<VocabQuizOption> options;

  /// 사용자가 선택한 보기 인덱스. 미응답이면 `null`입니다.
  final int? selectedOptionIndex;

  /// 보기 탭 시 호출되는 콜백.
  final ValueChanged<int> onSelectOption;

  /// 현재 단어의 북마크 활성화 여부.
  final bool isBookmarked;

  /// 북마크 버튼 탭 시 호출할 콜백 (`null`이면 북마크 버튼을 숨깁니다).
  final VoidCallback? onToggleBookmark;

  /// 표제어·예문 발음 재생 콜백 (`null`이면 TTS 미지원으로 간주해 버튼을 숨깁니다).
  final ValueChanged<String>? onSpeakText;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final semanticTheme = theme.extension<LearningSemanticTheme>();
    final hasAnswered = selectedOptionIndex != null;
    final isCorrectAnswer =
        hasAnswered &&
        selectedOptionIndex! >= 0 &&
        selectedOptionIndex! < options.length &&
        options[selectedOptionIndex!].isCorrect;

    final windowSize = MediaQuery.sizeOf(context);
    // 하단 NavigationBar가 세로 공간을 차지하는 좁고 짧은 창(접힌 폴더블 커버 등)에서만
    // 컴팩트 여백을 적용하고, 좌측 NavigationRail을 쓰는 펼친 폴더블·일반 폰에서는 여유 여백을 유지합니다.
    final isCompactHeight =
        windowSize.width < AdaptiveBreakpoints.medium &&
        windowSize.height < AdaptiveBreakpoints.compactHeight;

    return Card(
      child: Padding(
        padding: isCompactHeight
            ? AppDimensions.cardPadding
            : AppDimensions.studyCardPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                LevelBadge(level: card.word.level),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      '복습 ${card.progress.repetitions}회',
                      style: textTheme.labelMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    if (onToggleBookmark != null)
                      BookmarkToggleButton(
                        isBookmarked: isBookmarked,
                        onPressed: onToggleBookmark!,
                      ),
                  ],
                ),
              ],
            ),
            SizedBox(
              height: isCompactHeight
                  ? AppDimensions.spacingSmall
                  : AppDimensions.spacingLarge,
            ),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppDimensions.spacingExtraSmall,
              children: <Widget>[
                Text(
                  card.word.headword,
                  style: textTheme.headlineMedium,
                  textAlign: TextAlign.center,
                ),
                if (onSpeakText != null)
                  PronunciationButton(
                    onPressed: () => onSpeakText!(card.word.headword),
                    semanticLabel: '${card.word.headword} 발음 듣기',
                  ),
              ],
            ),
            if (card.word.phoneticIpa != null &&
                card.word.phoneticIpa!.isNotEmpty) ...<Widget>[
              const SizedBox(height: AppDimensions.spacingExtraSmall),
              Text(
                card.word.phoneticIpa!,
                style: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
            SizedBox(
              height: isCompactHeight
                  ? AppDimensions.spacingMedium
                  : AppDimensions.spacingLarge,
            ),
            for (var index = 0; index < options.length; index++) ...<Widget>[
              _QuizOptionButton(
                index: index,
                option: options[index],
                hasAnswered: hasAnswered,
                isSelected: selectedOptionIndex == index,
                isCompactHeight: isCompactHeight,
                onTap: hasAnswered ? null : () => onSelectOption(index),
              ),
              if (index < options.length - 1)
                const SizedBox(height: AppDimensions.spacingSmall),
            ],
            if (hasAnswered) ...<Widget>[
              const SizedBox(height: AppDimensions.spacingLarge),
              Semantics(
                container: true,
                liveRegion: true,
                child: Container(
                  padding: const EdgeInsets.all(AppDimensions.spacingMedium),
                  decoration: BoxDecoration(
                    color: isCorrectAnswer
                        ? (semanticTheme?.correctContainer ??
                              colorScheme.secondaryContainer)
                        : (semanticTheme?.incorrectContainer ??
                              colorScheme.errorContainer),
                    borderRadius: BorderRadius.circular(
                      AppDimensions.radiusMedium,
                    ),
                  ),
                  child: Row(
                    children: <Widget>[
                      Icon(
                        isCorrectAnswer
                            ? Icons.check_circle_rounded
                            : Icons.cancel_rounded,
                        color: isCorrectAnswer
                            ? (semanticTheme?.correctForeground ??
                                  colorScheme.secondary)
                            : (semanticTheme?.incorrectForeground ??
                                  colorScheme.error),
                      ),
                      const SizedBox(width: AppDimensions.spacingSmall),
                      Expanded(
                        child: Text(
                          isCorrectAnswer
                              ? '정답입니다! 아래에서 확신도를 선택해 주세요.'
                              : '오답입니다! 다시 학습 대상에 등록되었습니다.',
                          style: textTheme.labelLarge?.copyWith(
                            color: isCorrectAnswer
                                ? (semanticTheme?.correctForeground ??
                                      colorScheme.onSecondaryContainer)
                                : (semanticTheme?.incorrectForeground ??
                                      colorScheme.onErrorContainer),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (card.exampleSentence != null) ...<Widget>[
                const SizedBox(height: AppDimensions.spacingMedium),
                Container(
                  padding: const EdgeInsets.all(AppDimensions.spacingMedium),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(
                      AppDimensions.radiusMedium,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              card.exampleSentence!.englishText,
                              style: textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          if (onSpeakText != null)
                            PronunciationButton(
                              onPressed: () => onSpeakText!(
                                card.exampleSentence!.englishText,
                              ),
                              semanticLabel: '예문 발음 듣기',
                            ),
                        ],
                      ),
                      const SizedBox(height: AppDimensions.spacingExtraSmall),
                      Text(
                        card.exampleSentence!.koreanTranslation,
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

final class _QuizOptionButton extends StatelessWidget {
  const _QuizOptionButton({
    required this.index,
    required this.option,
    required this.hasAnswered,
    required this.isSelected,
    required this.isCompactHeight,
    required this.onTap,
  });

  final int index;
  final VocabQuizOption option;
  final bool hasAnswered;
  final bool isSelected;
  final bool isCompactHeight;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final semanticTheme = theme.extension<LearningSemanticTheme>();

    Color backgroundColor = colorScheme.surface;
    Color borderColor = colorScheme.outlineVariant;
    Color foregroundColor = colorScheme.onSurface;
    IconData? trailingIcon;

    if (hasAnswered) {
      if (option.isCorrect) {
        backgroundColor =
            semanticTheme?.correctContainer ?? colorScheme.secondaryContainer;
        borderColor = semanticTheme?.correctForeground ?? colorScheme.secondary;
        foregroundColor =
            semanticTheme?.correctForeground ??
            colorScheme.onSecondaryContainer;
        trailingIcon = Icons.check_circle_outline_rounded;
      } else if (isSelected) {
        backgroundColor =
            semanticTheme?.incorrectContainer ?? colorScheme.errorContainer;
        borderColor = semanticTheme?.incorrectForeground ?? colorScheme.error;
        foregroundColor =
            semanticTheme?.incorrectForeground ?? colorScheme.onErrorContainer;
        trailingIcon = Icons.highlight_off_rounded;
      }
    }

    final semanticValue = hasAnswered
        ? (option.isCorrect ? '정답' : (isSelected ? '오답' : null))
        : null;

    return Semantics(
      button: true,
      selected: isSelected,
      enabled: onTap != null,
      value: semanticValue,
      child: Material(
        color: backgroundColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
          side: BorderSide(color: borderColor),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppDimensions.minTouchTargetSize,
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: AppDimensions.spacingMedium,
                vertical: isCompactHeight
                    ? AppDimensions.spacingSmall
                    : AppDimensions.spacingMedium,
              ),
              child: Row(
                children: <Widget>[
                  Text(
                    '${index + 1}.',
                    style: textTheme.labelLarge?.copyWith(
                      color: foregroundColor,
                    ),
                  ),
                  const SizedBox(width: AppDimensions.spacingSmall),
                  Expanded(
                    child: Text(
                      option.label,
                      style:
                          (isCompactHeight
                                  ? textTheme.bodyMedium
                                  : textTheme.bodyLarge)
                              ?.copyWith(color: foregroundColor),
                    ),
                  ),
                  if (trailingIcon != null) ...<Widget>[
                    const SizedBox(width: AppDimensions.spacingSmall),
                    Icon(trailingIcon, color: borderColor),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
