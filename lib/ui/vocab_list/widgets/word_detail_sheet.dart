import 'package:k_voca_3000/domain/models/grammar_sentence.dart';
import 'package:k_voca_3000/domain/models/study_progress.dart';
import 'package:k_voca_3000/ui/core/themes/app_dimensions.dart';
import 'package:k_voca_3000/ui/core/themes/learning_semantic_theme.dart';
import 'package:k_voca_3000/ui/core/ui/bookmark_toggle_button.dart';
import 'package:k_voca_3000/ui/core/ui/level_badge.dart';
import 'package:k_voca_3000/ui/core/ui/pronunciation_button.dart';
import 'package:k_voca_3000/ui/vocab_list/view_models/vocab_list_ui_state.dart';
import 'package:k_voca_3000/ui/vocab_list/widgets/mastery_status_badge.dart';
import 'package:material_ui/material_ui.dart';

/// 단어 카드 탭 시 발음기호(IPA), 모든 품사·뜻, 연결 예문, 이해도 변경 버튼을 제공하는 모달 바텀시트입니다.
final class WordDetailSheet extends StatefulWidget {
  /// [WordDetailSheet] 인스턴스를 생성합니다.
  const WordDetailSheet({
    super.key,
    required this.initialItem,
    required this.loadExampleSentence,
    required this.onUpdateMastery,
    this.initialIsBookmarked = false,
    this.onToggleBookmark,
    this.onSpeakText,
    this.onStopSpeech,
  });

  /// 시트를 열 때 전달된 단어 항목.
  final VocabListItem initialItem;

  /// 단어에 연결된 예문을 비동기로 조회하는 콜백.
  final Future<GrammarSentence?> Function(String? sentenceId)
  loadExampleSentence;

  /// 이해도 변경 버튼 탭 시 FSRS-5 진도를 저장하고 갱신된 항목을 반환하는 콜백.
  final Future<VocabListItem?> Function(
    VocabListItem item,
    ReviewRating rating,
  )
  onUpdateMastery;

  /// 시트를 열 때의 초기 북마크 상태.
  final bool initialIsBookmarked;

  /// 북마크 토글 시 호출할 비동기 콜백.
  final Future<void> Function(bool nextValue)? onToggleBookmark;

  /// 표제어·예문 발음 재생 콜백 (`null`이면 TTS 미지원으로 간주해 버튼을 숨깁니다).
  final ValueChanged<String>? onSpeakText;

  /// 시트가 닫힐 때 진행 중인 발음 재생을 중단하는 콜백.
  final VoidCallback? onStopSpeech;

  @override
  State<WordDetailSheet> createState() => _WordDetailSheetState();
}

final class _WordDetailSheetState extends State<WordDetailSheet> {
  late VocabListItem _item;
  late bool _isBookmarked;
  GrammarSentence? _exampleSentence;
  bool _isLoadingExample = true;
  bool _isUpdatingMastery = false;

  @override
  void initState() {
    super.initState();
    _item = widget.initialItem;
    _isBookmarked = widget.initialIsBookmarked;
    _fetchExample();
  }

  @override
  void dispose() {
    widget.onStopSpeech?.call();
    super.dispose();
  }

  Future<void> _fetchExample() async {
    final loaded = await widget.loadExampleSentence(
      _item.word.exampleSentenceId,
    );
    if (!mounted) {
      return;
    }
    setState(() {
      _exampleSentence = loaded;
      _isLoadingExample = false;
    });
  }

  Future<void> _handleSelectRating(ReviewRating rating) async {
    if (_isUpdatingMastery) {
      return;
    }
    setState(() {
      _isUpdatingMastery = true;
    });
    final updated = await widget.onUpdateMastery(_item, rating);
    if (!mounted) {
      return;
    }
    setState(() {
      if (updated != null) {
        _item = updated;
      }
      _isUpdatingMastery = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final semanticTheme = theme.extension<LearningSemanticTheme>()!;
    final word = _item.word;

    return SafeArea(
      top: false,
      left: false,
      right: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppDimensions.spacingExtraLarge,
          AppDimensions.spacingSmall,
          AppDimensions.spacingExtraLarge,
          AppDimensions.spacingExtraLarge,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Row(
              children: <Widget>[
                LevelBadge(level: word.level),
                const SizedBox(width: AppDimensions.spacingSmall),
                MasteryStatusBadge(status: _item.masteryStatus),
                const Spacer(),
                if (_item.progress != null && _item.progress!.repetitions > 0)
                  Text(
                    '복습 ${_item.progress!.repetitions}회',
                    style: textTheme.labelMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                if (widget.onToggleBookmark != null)
                  BookmarkToggleButton(
                    isBookmarked: _isBookmarked,
                    onPressed: () async {
                      final nextValue = !_isBookmarked;
                      setState(() {
                        _isBookmarked = nextValue;
                      });
                      await widget.onToggleBookmark!(nextValue);
                    },
                  ),
              ],
            ),
            const SizedBox(height: AppDimensions.spacingMedium),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Expanded(
                  child: Text(word.headword, style: textTheme.displaySmall),
                ),
                if (widget.onSpeakText != null)
                  PronunciationButton(
                    onPressed: () => widget.onSpeakText!(word.headword),
                    semanticLabel: '${word.headword} 발음 듣기',
                  ),
              ],
            ),
            if (word.phoneticIpa != null &&
                word.phoneticIpa!.isNotEmpty) ...<Widget>[
              const SizedBox(height: AppDimensions.spacingExtraSmall),
              Text(
                word.phoneticIpa!,
                style: textTheme.titleMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: AppDimensions.spacingLarge),
            const Divider(),
            const SizedBox(height: AppDimensions.spacingMedium),
            Semantics(
              header: true,
              child: Text('품사 및 뜻', style: textTheme.labelLarge),
            ),
            const SizedBox(height: AppDimensions.spacingSmall),
            for (final sense in word.senses)
              Padding(
                padding: const EdgeInsets.only(
                  bottom: AppDimensions.spacingSmall,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: <Widget>[
                    ConstrainedBox(
                      constraints: const BoxConstraints(minWidth: 72),
                      child: Padding(
                        padding: const EdgeInsets.only(
                          right: AppDimensions.spacingSmall,
                        ),
                        child: Text(
                          sense.partOfSpeech,
                          style: textTheme.labelMedium?.copyWith(
                            color: colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        sense.koreanMeaning,
                        style: textTheme.bodyLarge,
                      ),
                    ),
                  ],
                ),
              ),
            if (_isLoadingExample) ...<Widget>[
              const SizedBox(height: AppDimensions.spacingSmall),
              const LinearProgressIndicator(semanticsLabel: '예문 불러오는 중'),
            ] else if (_exampleSentence != null) ...<Widget>[
              const SizedBox(height: AppDimensions.spacingSmall),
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
                            _exampleSentence!.englishText,
                            style: textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (widget.onSpeakText != null)
                          PronunciationButton(
                            onPressed: () => widget.onSpeakText!(
                              _exampleSentence!.englishText,
                            ),
                            semanticLabel: '예문 발음 듣기',
                          ),
                      ],
                    ),
                    const SizedBox(height: AppDimensions.spacingExtraSmall),
                    Text(
                      _exampleSentence!.koreanTranslation,
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: AppDimensions.spacingExtraLarge),
            Semantics(
              header: true,
              child: Text('이해도 변경', style: textTheme.labelLarge),
            ),
            const SizedBox(height: AppDimensions.spacingSmall),
            Row(
              children: <Widget>[
                Expanded(
                  child: _MasteryActionButton(
                    label: '오답',
                    backgroundColor: semanticTheme.ratingAgainContainer,
                    foregroundColor: semanticTheme.ratingAgainForeground,
                    isSelected: _item.masteryStatus == WordMasteryStatus.wrong,
                    onPressed: _isUpdatingMastery
                        ? null
                        : () => _handleSelectRating(ReviewRating.again),
                  ),
                ),
                const SizedBox(width: AppDimensions.spacingSmall),
                Expanded(
                  child: _MasteryActionButton(
                    label: '긴가민가',
                    backgroundColor: semanticTheme.ratingHardContainer,
                    foregroundColor: semanticTheme.ratingHardForeground,
                    isSelected: false,
                    onPressed: _isUpdatingMastery
                        ? null
                        : () => _handleSelectRating(ReviewRating.hard),
                  ),
                ),
                const SizedBox(width: AppDimensions.spacingSmall),
                Expanded(
                  child: _MasteryActionButton(
                    label: '보통',
                    backgroundColor: semanticTheme.ratingGoodContainer,
                    foregroundColor: semanticTheme.ratingGoodForeground,
                    isSelected:
                        _item.masteryStatus == WordMasteryStatus.learning,
                    onPressed: _isUpdatingMastery
                        ? null
                        : () => _handleSelectRating(ReviewRating.good),
                  ),
                ),
                const SizedBox(width: AppDimensions.spacingSmall),
                Expanded(
                  child: _MasteryActionButton(
                    label: '확실함',
                    backgroundColor: semanticTheme.ratingEasyContainer,
                    foregroundColor: semanticTheme.ratingEasyForeground,
                    isSelected:
                        _item.masteryStatus == WordMasteryStatus.mastered,
                    onPressed: _isUpdatingMastery
                        ? null
                        : () => _handleSelectRating(ReviewRating.easy),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

final class _MasteryActionButton extends StatelessWidget {
  const _MasteryActionButton({
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
    required this.isSelected,
    required this.onPressed,
  });

  final String label;
  final Color backgroundColor;
  final Color foregroundColor;
  final bool isSelected;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      selected: isSelected,
      child: FilledButton.tonal(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: foregroundColor,
          padding: const EdgeInsets.symmetric(
            vertical: AppDimensions.spacingMedium,
            horizontal: AppDimensions.spacingExtraSmall,
          ),
          side: isSelected
              ? BorderSide(
                  color: foregroundColor,
                  width: AppDimensions.borderWidthFocused,
                )
              : null,
          shape: const RoundedRectangleBorder(
            borderRadius: AppDimensions.borderRadiusMedium,
          ),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            maxLines: 1,
            style: textTheme.labelMedium?.copyWith(
              color: foregroundColor,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
