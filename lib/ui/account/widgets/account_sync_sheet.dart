import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:k_voca_3000/data/services/remote/remote_services.dart';
import 'package:k_voca_3000/domain/use_cases/sync_user_data_use_case.dart';
import 'package:k_voca_3000/ui/account/view_models/account_sync_view_model.dart';
import 'package:k_voca_3000/ui/core/themes/app_dimensions.dart';
import 'package:k_voca_3000/ui/core/themes/learning_semantic_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Google·Apple 소셜 로그인 및 클라우드 양방향 동기화 상태를 관리하는 바텀시트입니다.
final class AccountSyncSheet extends ConsumerWidget {
  /// [AccountSyncSheet] 인스턴스를 생성합니다.
  const AccountSyncSheet({super.key});

  /// 홈 화면 등에서 계정 및 클라우드 동기화 바텀시트를 표시합니다.
  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppDimensions.radiusExtraLarge),
        ),
      ),
      builder: (sheetContext) => const AccountSyncSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accountState = ref.watch(accountSyncViewModelProvider);
    final viewModel = ref.read(accountSyncViewModelProvider.notifier);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final semanticTheme = Theme.of(context).extension<LearningSemanticTheme>()!;

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppDimensions.spacingExtraLarge,
          AppDimensions.spacingExtraSmall,
          AppDimensions.spacingExtraLarge,
          AppDimensions.spacingExtraLarge,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(
                  accountState.isSignedIn
                      ? Icons.cloud_done_rounded
                      : Icons.cloud_outlined,
                  color: accountState.isSignedIn
                      ? colorScheme.primary
                      : colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: AppDimensions.spacingSmall),
                Expanded(
                  child: Text('클라우드 동기화', style: textTheme.titleLarge),
                ),
              ],
            ),
            if (accountState.isBusy) ...<Widget>[
              const SizedBox(height: AppDimensions.spacingSmall),
              const LinearProgressIndicator(),
            ],
            if (accountState.errorMessage != null) ...<Widget>[
              const SizedBox(height: AppDimensions.spacingMedium),
              _FeedbackBanner(
                icon: Icons.error_outline_rounded,
                message: accountState.errorMessage!,
                containerColor: colorScheme.errorContainer,
                foregroundColor: colorScheme.onErrorContainer,
              ),
            ] else if (accountState.statusMessage != null) ...<Widget>[
              const SizedBox(height: AppDimensions.spacingMedium),
              _FeedbackBanner(
                icon: Icons.check_circle_outline_rounded,
                message: accountState.statusMessage!,
                containerColor: semanticTheme.correctContainer,
                foregroundColor: semanticTheme.correctForeground,
              ),
            ],
            const SizedBox(height: AppDimensions.spacingLarge),
            if (accountState.user case final signedInUser?)
              _SignedInSection(
                user: signedInUser,
                isBusy: accountState.isBusy,
                lastSyncSummary: accountState.lastSyncSummary,
                onSyncNow: viewModel.syncNow,
                onSignOut: viewModel.signOut,
                onDeleteAccount: () => _confirmDeleteAccount(
                  context: context,
                  onConfirmed: viewModel.deleteAccount,
                ),
              )
            else
              _SignedOutSection(
                isBusy: accountState.isBusy,
                onSignInWithGoogle: viewModel.signInWithGoogle,
                onSignInWithApple: viewModel.signInWithApple,
              ),
          ],
        ),
      ),
    );
  }

  /// App Store 심사 가이드라인 5.1.1(v)에 따른 계정 영구 탈퇴 확인 다이얼로그를 표시합니다.
  Future<void> _confirmDeleteAccount({
    required BuildContext context,
    required Future<void> Function() onConfirmed,
  }) async {
    final colorScheme = Theme.of(context).colorScheme;
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('계정을 탈퇴할까요?'),
        content: const Text(
          '계정을 탈퇴하면 클라우드 계정 정보와 저장된 모든 학습 기록이 영구 삭제되며, '
          '이 기기의 계정 학습 기록도 함께 초기화됩니다.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('취소'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: colorScheme.error,
              foregroundColor: colorScheme.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('계정 탈퇴'),
          ),
        ],
      ),
    );
    if (shouldDelete == true) {
      await onConfirmed();
    }
  }
}

/// 비로그인 상태에서 동등한 시각적 위계의 Google 및 Apple 소셜 로그인 버튼을 표시합니다.
final class _SignedOutSection extends StatelessWidget {
  const _SignedOutSection({
    required this.isBusy,
    required this.onSignInWithGoogle,
    required this.onSignInWithApple,
  });

  final bool isBusy;
  final Future<void> Function() onSignInWithGoogle;
  final Future<void> Function() onSignInWithApple;

  static const double _providerIconSlotSize = 22;
  static const double _googleGlyphSize = 17;
  // Material Icons.apple은 내부 패딩(em-box 여백)이 있어 23pt로 지정해야
  // 0~24 전체를 채우는 17pt Google G 벡터와 시각적 크기가 일치합니다.
  static const double _appleIconSize = 23;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    // Apple HIG 4.8 및 Google 브랜딩 가이드라인에 맞춰 두 공급자 버튼에
    // 동일한 시각적 비중(동일 배경·테두리·텍스트 스타일)을 부여합니다.
    final socialButtonStyle = OutlinedButton.styleFrom(
      backgroundColor: colorScheme.surfaceContainerLowest,
      foregroundColor: colorScheme.onSurface,
      side: BorderSide(
        color: colorScheme.outlineVariant,
        width: AppDimensions.borderWidthThin,
      ),
      minimumSize: const Size.fromHeight(AppDimensions.minTouchTargetSize),
      shape: const RoundedRectangleBorder(
        borderRadius: AppDimensions.borderRadiusMedium,
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          'Google 또는 Apple 계정으로 로그인하면 단어 학습 진도, 구문 풀이 기록, 학습 설정을 여러 기기에서 안전하게 동기화할 수 있습니다.',
          style: textTheme.bodyMedium?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppDimensions.spacingExtraLarge),
        OutlinedButton.icon(
          onPressed: isBusy ? null : onSignInWithGoogle,
          style: socialButtonStyle,
          icon: const SizedBox(
            width: _providerIconSlotSize,
            height: _providerIconSlotSize,
            child: Center(child: _GoogleBrandMark(size: _googleGlyphSize)),
          ),
          label: const Text('Google로 계속하기'),
        ),
        const SizedBox(height: AppDimensions.spacingSmall),
        OutlinedButton.icon(
          onPressed: isBusy ? null : onSignInWithApple,
          style: socialButtonStyle,
          icon: SizedBox(
            width: _providerIconSlotSize,
            height: _providerIconSlotSize,
            child: Center(
              child: Icon(
                Icons.apple,
                size: _appleIconSize,
                color: colorScheme.onSurface,
              ),
            ),
          ),
          label: const Text('Apple로 계속하기'),
        ),
      ],
    );
  }
}

/// Google 공식 4색 "G" 브랜드 마크를 외부 에셋 없이 벡터로 렌더링합니다.
final class _GoogleBrandMark extends StatelessWidget {
  const _GoogleBrandMark({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _GoogleBrandMarkPainter()),
    );
  }
}

/// Google Sign-In 브랜딩 가이드라인의 공식 4색 상표 색상을 사용하는 벡터 페인터입니다.
final class _GoogleBrandMarkPainter extends CustomPainter {
  // Google Sign-In 공식 브랜드 상표 색상 (UI 테마 색상이 아닌 필수 로고 식별색)
  static const Color _googleBlue = Color(0xFF4285F4);
  static const Color _googleGreen = Color(0xFF34A853);
  static const Color _googleYellow = Color(0xFFFBBC05);
  static const Color _googleRed = Color(0xFFEA4335);

  @override
  void paint(Canvas canvas, Size size) {
    final scaleX = size.width / 24.0;
    final scaleY = size.height / 24.0;
    canvas.save();
    canvas.scale(scaleX, scaleY);

    final bluePath = Path()
      ..moveTo(23.49, 12.27)
      ..cubicTo(23.49, 11.48, 23.42, 10.73, 23.30, 10.0)
      ..lineTo(12.0, 10.0)
      ..lineTo(12.0, 14.51)
      ..lineTo(18.47, 14.51)
      ..cubicTo(18.18, 15.99, 17.34, 17.25, 16.08, 18.10)
      ..lineTo(16.08, 21.09)
      ..lineTo(19.93, 21.09)
      ..cubicTo(22.19, 19.0, 23.49, 15.92, 23.49, 12.27)
      ..close();
    canvas.drawPath(bluePath, Paint()..color = _googleBlue);

    final greenPath = Path()
      ..moveTo(12.0, 24.0)
      ..cubicTo(15.24, 24.0, 17.95, 22.92, 19.93, 21.09)
      ..lineTo(16.08, 18.10)
      ..cubicTo(15.0, 18.82, 13.62, 19.25, 12.0, 19.25)
      ..cubicTo(8.87, 19.25, 6.22, 17.14, 5.27, 14.29)
      ..lineTo(1.29, 14.29)
      ..lineTo(1.29, 17.38)
      ..cubicTo(3.26, 21.30, 7.31, 24.0, 12.0, 24.0)
      ..close();
    canvas.drawPath(greenPath, Paint()..color = _googleGreen);

    final yellowPath = Path()
      ..moveTo(5.27, 14.29)
      ..cubicTo(5.02, 13.57, 4.89, 12.80, 4.89, 12.0)
      ..cubicTo(4.89, 11.20, 5.03, 10.43, 5.27, 9.71)
      ..lineTo(5.27, 6.62)
      ..lineTo(1.29, 6.62)
      ..cubicTo(0.47, 8.24, 0.0, 10.06, 0.0, 12.0)
      ..cubicTo(0.0, 13.94, 0.47, 15.76, 1.29, 17.38)
      ..lineTo(5.27, 14.29)
      ..close();
    canvas.drawPath(yellowPath, Paint()..color = _googleYellow);

    final redPath = Path()
      ..moveTo(12.0, 4.75)
      ..cubicTo(13.77, 4.75, 15.35, 5.36, 16.60, 6.55)
      ..lineTo(20.02, 3.13)
      ..cubicTo(17.95, 1.19, 15.24, 0.0, 12.0, 0.0)
      ..cubicTo(7.31, 0.0, 3.26, 2.70, 1.29, 6.62)
      ..lineTo(5.27, 9.71)
      ..cubicTo(6.22, 6.86, 8.87, 4.75, 12.0, 4.75)
      ..close();
    canvas.drawPath(redPath, Paint()..color = _googleRed);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// 로그인된 상태에서 계정 요약, 수동 동기화, 로그아웃 및 탈퇴 버튼을 표시하는 섹션입니다.
final class _SignedInSection extends StatelessWidget {
  const _SignedInSection({
    required this.user,
    required this.isBusy,
    required this.lastSyncSummary,
    required this.onSyncNow,
    required this.onSignOut,
    required this.onDeleteAccount,
  });

  final AuthUser user;
  final bool isBusy;
  final SyncSummary? lastSyncSummary;
  final Future<void> Function() onSyncNow;
  final Future<void> Function() onSignOut;
  final Future<void> Function() onDeleteAccount;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final accountEmail = (user.email?.trim().isNotEmpty ?? false)
        ? user.email!.trim()
        : '이메일 비공개';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Container(
          padding: AppDimensions.cardPadding,
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerLow,
            borderRadius: AppDimensions.borderRadiusLarge,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimensions.spacingSmall,
                      vertical: AppDimensions.spacingExtraSmall,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.primaryContainer,
                      borderRadius: AppDimensions.borderRadiusSmall,
                    ),
                    child: Text(
                      user.providerLabel ?? '소셜 계정',
                      style: textTheme.labelSmall?.copyWith(
                        color: colorScheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppDimensions.spacingSmall),
              Text(
                accountEmail,
                style: textTheme.titleSmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              if (lastSyncSummary case final summary?) ...<Widget>[
                const SizedBox(height: AppDimensions.spacingSmall),
                Text(
                  _formatSyncSummary(summary),
                  style: textTheme.labelMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppDimensions.spacingLarge),
        FilledButton.icon(
          onPressed: isBusy ? null : onSyncNow,
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(
              AppDimensions.minTouchTargetSize,
            ),
          ),
          icon: const Icon(Icons.sync_rounded),
          label: Text(isBusy ? '동기화 중...' : '지금 동기화'),
        ),
        const SizedBox(height: AppDimensions.spacingSmall),
        Row(
          children: <Widget>[
            Expanded(
              child: OutlinedButton(
                onPressed: isBusy ? null : onSignOut,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(
                    AppDimensions.minTouchTargetSize,
                  ),
                ),
                child: const Text('로그아웃'),
              ),
            ),
            const SizedBox(width: AppDimensions.spacingSmall),
            Expanded(
              child: TextButton(
                onPressed: isBusy ? null : onDeleteAccount,
                style: TextButton.styleFrom(
                  foregroundColor: colorScheme.error,
                  minimumSize: const Size.fromHeight(
                    AppDimensions.minTouchTargetSize,
                  ),
                ),
                child: const Text('계정 탈퇴'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// 마지막 동기화 시각(로컬 `HH:mm`)과 반영 건수를 안내 문구로 포맷합니다.
  static String _formatSyncSummary(SyncSummary summary) {
    final localTime = summary.syncedAt.toLocal();
    final hour = localTime.hour.toString().padLeft(2, '0');
    final minute = localTime.minute.toString().padLeft(2, '0');
    return '마지막 동기화: $hour:$minute · 총 ${summary.totalSyncedRecords}건 반영';
  }
}

/// 시트 상단에 동기화 완료 또는 오류 메시지를 표시하는 인라인 피드백 배너입니다.
final class _FeedbackBanner extends StatelessWidget {
  const _FeedbackBanner({
    required this.icon,
    required this.message,
    required this.containerColor,
    required this.foregroundColor,
  });

  final IconData icon;
  final String message;
  final Color containerColor;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: AppDimensions.buttonPadding,
      decoration: BoxDecoration(
        color: containerColor,
        borderRadius: AppDimensions.borderRadiusMedium,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, color: foregroundColor),
          const SizedBox(width: AppDimensions.spacingSmall),
          Expanded(
            child: Text(
              message,
              style: textTheme.bodySmall?.copyWith(color: foregroundColor),
            ),
          ),
        ],
      ),
    );
  }
}
