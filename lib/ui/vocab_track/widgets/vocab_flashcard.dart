import 'package:k_voca_3000/ui/core/themes/app_dimensions.dart';
import 'package:k_voca_3000/ui/core/ui/bookmark_toggle_button.dart';
import 'package:k_voca_3000/ui/core/ui/level_badge.dart';
import 'package:k_voca_3000/ui/core/ui/pronunciation_button.dart';
import 'package:k_voca_3000/ui/vocab_track/view_models/vocab_track_ui_state.dart';
import 'package:material_ui/material_ui.dart';

/// Track 1 플래시카드 위젯입니다.
///
/// 앞면에는 표제어·IPA 발음기호·수준 배지를 표시하며,
/// 탭하여 뒷면을 공개하면 품사별 한국어 핵심 뜻(최대 3개), 파생어, 어휘 통제 예문을 보여줍니다.
final class VocabFlashcard extends StatelessWidget {
  /// [VocabFlashcard] 인스턴스를 생성합니다.
  const VocabFlashcard({
    super.key,
    required this.card,
    required this.isRevealed,
    required this.onReveal,
    this.isBookmarked = false,
    this.onToggleBookmark,
    this.onSpeakText,
  });

  /// 표시할 단어 학습 카드.
  final VocabStudyCard card;

  /// 뜻과 예문 공개 여부.
  final bool isRevealed;

  /// 카드 앞면을 탭해 정답을 확인할 때 호출할 콜백.
  final VoidCallback onReveal;

  /// 현재 단어의 북마크 활성화 여부.
  final bool isBookmarked;

  /// 북마크 버튼 탭 시 호출할 콜백 (`null`이면 북마크 버튼을 숨깁니다).
  final VoidCallback? onToggleBookmark;

  /// 표제어·예문 발음 재생 콜백 (`null`이면 TTS 미지원으로 간주해 버튼을 숨깁니다).
  final ValueChanged<String>? onSpeakText;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final word = card.word;

    return Semantics(
      hint: isRevealed ? null : '뜻과 예문을 보려면 탭하세요',
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
        onTap: isRevealed ? null : onReveal,
        child: Padding(
          padding: AppDimensions.studyCardPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  LevelBadge(level: word.level),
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
              const SizedBox(height: AppDimensions.spacingExtraLarge),
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AppDimensions.spacingExtraSmall,
                children: <Widget>[
                  Text(
                    word.headword,
                    style: textTheme.displaySmall,
                    textAlign: TextAlign.center,
                  ),
                  if (onSpeakText != null)
                    PronunciationButton(
                      onPressed: () => onSpeakText!(word.headword),
                      semanticLabel: '${word.headword} 발음 듣기',
                    ),
                ],
              ),
              if (word.phoneticIpa != null) ...<Widget>[
                const SizedBox(height: AppDimensions.spacingSmall),
                Text(
                  word.phoneticIpa!,
                  style: textTheme.bodyLarge?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
              if (!isRevealed) ...<Widget>[
                const SizedBox(height: AppDimensions.spacingDoubleExtraLarge),
                Text(
                  '카드를 탭해 뜻과 예문을 확인하세요',
                  style: textTheme.bodyMedium?.copyWith(
                    color: colorScheme.primary,
                  ),
                  textAlign: TextAlign.center,
                ),
              ] else ...<Widget>[
                const SizedBox(height: AppDimensions.spacingExtraLarge),
                const Divider(),
                const SizedBox(height: AppDimensions.spacingMedium),
                for (final sense in word.senses) ...<Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: <Widget>[
                      Text(
                        sense.partOfSpeech,
                        style: textTheme.labelMedium?.copyWith(
                          color: colorScheme.primary,
                        ),
                      ),
                      const SizedBox(width: AppDimensions.spacingSmall),
                      Expanded(
                        child: Text(
                          sense.koreanMeaning,
                          style: textTheme.bodyLarge,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppDimensions.spacingSmall),
                ],
                if (word.explicitDerivatives.isNotEmpty) ...<Widget>[
                  const SizedBox(height: AppDimensions.spacingSmall),
                  Text(
                    '파생어: ${word.explicitDerivatives.join(', ')}',
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
                if (card.exampleSentence != null) ...<Widget>[
                  const SizedBox(height: AppDimensions.spacingLarge),
                  Container(
                    padding: AppDimensions.cardPadding,
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerHighest,
                      borderRadius: AppDimensions.borderRadiusMedium,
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
                                style: textTheme.titleSmall,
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
      ),
    ),
    );
  }
}
