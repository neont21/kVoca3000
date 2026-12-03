import 'package:k_voca_3000/domain/models/grammar_sentence.dart';
import 'package:k_voca_3000/ui/core/themes/app_dimensions.dart';
import 'package:k_voca_3000/ui/core/themes/syntax_highlight_theme.dart';
import 'package:material_ui/material_ui.dart';

/// [GrammarSentence]의 인덱스 기반 [ChunkToken] 메타데이터를 사용해
/// 주어(S)·동사(V)·목적어/보어(O/C) 하이라이트와 수식어구 괄호 `( ... )`를 렌더링하는 위젯입니다.
final class ChunkedSentenceView extends StatelessWidget {
  /// [ChunkedSentenceView] 인스턴스를 생성합니다.
  const ChunkedSentenceView({
    super.key,
    required this.sentence,
    required this.showChunking,
  });

  /// 렌더링할 구문 문장.
  final GrammarSentence sentence;

  /// 끊어 읽기 하이라이트 및 수식어구 괄호 표시 활성화 여부.
  final bool showChunking;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    if (!showChunking || sentence.chunks.isEmpty) {
      return Text(sentence.englishText, style: textTheme.titleMedium);
    }

    final syntaxTheme = theme.extension<SyntaxHighlightTheme>()!;
    final spans = _buildHighlightedSpans(
      englishText: sentence.englishText,
      chunks: sentence.chunks,
      baseStyle: textTheme.titleMedium,
      syntaxTheme: syntaxTheme,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text.rich(TextSpan(children: spans)),
        const SizedBox(height: AppDimensions.spacingMedium),
        _SyntaxLegendBar(syntaxTheme: syntaxTheme),
      ],
    );
  }

  List<InlineSpan> _buildHighlightedSpans({
    required String englishText,
    required List<ChunkToken> chunks,
    required TextStyle? baseStyle,
    required SyntaxHighlightTheme syntaxTheme,
  }) {
    final spans = <InlineSpan>[];
    var cursor = 0;

    for (final chunk in chunks) {
      if (chunk.startIndex < cursor || chunk.endIndex > englishText.length) {
        continue;
      }
      if (chunk.startIndex > cursor) {
        spans.add(
          TextSpan(
            text: englishText.substring(cursor, chunk.startIndex),
            style: baseStyle,
          ),
        );
      }

      final segmentText = englishText.substring(
        chunk.startIndex,
        chunk.endIndex,
      );
      final displayedText = chunk.parenthesized
          ? '($segmentText)'
          : segmentText;
      final (foregroundColor, backgroundColor) = _colorsForRole(
        syntaxTheme,
        chunk.role,
      );

      spans.add(
        TextSpan(
          text: displayedText,
          semanticsLabel: '$displayedText, ${_roleLabel(chunk.role)}',
          style: baseStyle?.copyWith(
            color: foregroundColor,
            backgroundColor: backgroundColor,
          ),
        ),
      );
      cursor = chunk.endIndex;
    }

    if (cursor < englishText.length) {
      spans.add(
        TextSpan(text: englishText.substring(cursor), style: baseStyle),
      );
    }

    return spans;
  }

  (Color, Color) _colorsForRole(SyntaxHighlightTheme theme, ChunkRole role) {
    return switch (role) {
      ChunkRole.subject => (theme.subjectForeground, theme.subjectContainer),
      ChunkRole.verb => (theme.verbForeground, theme.verbContainer),
      ChunkRole.object || ChunkRole.complement => (
        theme.objectComplementForeground,
        theme.objectComplementContainer,
      ),
      ChunkRole.modifier => (theme.modifierForeground, theme.modifierContainer),
    };
  }

  String _roleLabel(ChunkRole role) {
    return switch (role) {
      ChunkRole.subject => '주어',
      ChunkRole.verb => '동사',
      ChunkRole.object => '목적어',
      ChunkRole.complement => '보어',
      ChunkRole.modifier => '수식어구',
    };
  }
}

final class _SyntaxLegendBar extends StatelessWidget {
  const _SyntaxLegendBar({required this.syntaxTheme});

  final SyntaxHighlightTheme syntaxTheme;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppDimensions.spacingSmall,
      runSpacing: AppDimensions.spacingExtraSmall,
      children: <Widget>[
        _LegendPill(
          label: '주어(S)',
          foreground: syntaxTheme.subjectForeground,
          background: syntaxTheme.subjectContainer,
        ),
        _LegendPill(
          label: '동사(V)',
          foreground: syntaxTheme.verbForeground,
          background: syntaxTheme.verbContainer,
        ),
        _LegendPill(
          label: '목적어·보어(O/C)',
          foreground: syntaxTheme.objectComplementForeground,
          background: syntaxTheme.objectComplementContainer,
        ),
        _LegendPill(
          label: '(수식어구)',
          foreground: syntaxTheme.modifierForeground,
          background: syntaxTheme.modifierContainer,
        ),
      ],
    );
  }
}

final class _LegendPill extends StatelessWidget {
  const _LegendPill({
    required this.label,
    required this.foreground,
    required this.background,
  });

  final String label;
  final Color foreground;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spacingSmall,
        vertical: AppDimensions.spacingExtraSmall,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: AppDimensions.borderRadiusSmall,
      ),
      child: Text(
        label,
        style: Theme.of(
          context,
        ).textTheme.labelSmall?.copyWith(color: foreground),
      ),
    );
  }
}
