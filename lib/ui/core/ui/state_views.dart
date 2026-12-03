import 'package:k_voca_3000/ui/core/themes/app_dimensions.dart';
import 'package:material_ui/material_ui.dart';

/// 비동기 데이터 로딩 중 표시하는 공용 로딩 상태 위젯입니다.
final class LoadingStateView extends StatelessWidget {
  /// 선택적 안내 문구 [message]로 [LoadingStateView]를 생성합니다.
  const LoadingStateView({super.key, this.message});

  /// 로딩 인디케이터 하단에 표시할 안내 문구.
  final String? message;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: AppDimensions.screenPadding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            CircularProgressIndicator(
              semanticsLabel: message ?? '불러오는 중',
            ),
            if (message != null) ...<Widget>[
              const SizedBox(height: AppDimensions.spacingLarge),
              Text(
                message!,
                style: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// 오류 발생 시 원인과 재시도 액션을 제공하는 공용 오류 상태 위젯입니다.
final class ErrorStateView extends StatelessWidget {
  /// 오류 안내 문구 [message]와 선택적 재시도 콜백 [onRetry]로 생성합니다.
  const ErrorStateView({
    super.key,
    required this.message,
    this.onRetry,
  });

  /// 사용자에게 표시할 오류 안내 메시지.
  final String message;

  /// 재시도 버튼 탭 시 실행할 콜백. `null`이면 버튼을 숨깁니다.
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Center(
      child: Padding(
        padding: AppDimensions.screenPadding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              Icons.error_outline_rounded,
              size: AppDimensions.minTouchTargetSize,
              color: colorScheme.error,
            ),
            const SizedBox(height: AppDimensions.spacingMedium),
            Text(
              message,
              style: textTheme.bodyLarge?.copyWith(
                color: colorScheme.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
            if (onRetry != null) ...<Widget>[
              const SizedBox(height: AppDimensions.spacingLarge),
              FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('다시 시도'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// 표시할 학습 항목이 없을 때 안내하는 공용 빈 상태 위젯입니다.
final class EmptyStateView extends StatelessWidget {
  /// 아이콘 [icon], 제목 [title], 선택적 설명 [subtitle], 선택적 액션 위젯 [action]으로 생성합니다.
  const EmptyStateView({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.action,
  });

  /// 빈 상태를 대표하는 아이콘.
  final IconData icon;

  /// 빈 상태 핵심 제목.
  final String title;

  /// 추가 안내 설명 문구.
  final String? subtitle;

  /// 빈 상태 하단에 표시할 선택적 액션 버튼 위젯.
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.spacingDoubleExtraLarge),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              icon,
              size: AppDimensions.minTouchTargetSize,
              color: colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: AppDimensions.spacingMedium),
            Text(
              title,
              style: textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            if (subtitle != null) ...<Widget>[
              const SizedBox(height: AppDimensions.spacingSmall),
              Text(
                subtitle!,
                style: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
            if (action != null) ...<Widget>[
              const SizedBox(height: AppDimensions.spacingLarge),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}
