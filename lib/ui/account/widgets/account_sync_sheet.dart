import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:k_voca_3000/config/dependencies.dart';
import 'package:k_voca_3000/data/services/remote/remote_services.dart';
import 'package:k_voca_3000/domain/use_cases/sync_user_data_use_case.dart';
import 'package:k_voca_3000/ui/account/view_models/account_sync_view_model.dart';
import 'package:k_voca_3000/ui/account/widgets/google_brand_mark.dart';
import 'package:k_voca_3000/ui/account/widgets/legal_links_section.dart';
import 'package:k_voca_3000/ui/core/themes/app_dimensions.dart';
import 'package:k_voca_3000/ui/core/themes/learning_semantic_theme.dart';
import 'package:k_voca_3000/ui/core/ui/adaptive_layout.dart';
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
      useSafeArea: true,
      isScrollControlled: true,
      showDragHandle: true,
      constraints: const BoxConstraints(
        maxWidth: AdaptiveBreakpoints.bottomSheetMaxWidth,
      ),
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
    final isOnline = ref.watch(isOnlineStreamProvider).value ?? true;
    final viewModel = ref.read(accountSyncViewModelProvider.notifier);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final semanticTheme = Theme.of(context).extension<LearningSemanticTheme>()!;

    final headerIcon = !isOnline
        ? Icons.cloud_off_rounded
        : (accountState.isSignedIn
              ? Icons.cloud_done_rounded
              : Icons.cloud_outlined);
    final headerIconColor = accountState.isSignedIn && isOnline
        ? colorScheme.primary
        : colorScheme.onSurfaceVariant;

    return SafeArea(
      top: false,
      left: false,
      right: false,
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
                Icon(headerIcon, color: headerIconColor),
                const SizedBox(width: AppDimensions.spacingSmall),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text('클라우드 동기화', style: textTheme.titleLarge),
                  ),
                ),
              ],
            ),
            if (accountState.isBusy) ...<Widget>[
              const SizedBox(height: AppDimensions.spacingSmall),
              const LinearProgressIndicator(semanticsLabel: '동기화 진행 중'),
            ],
            if (!isOnline) ...<Widget>[
              const SizedBox(height: AppDimensions.spacingMedium),
              _FeedbackBanner(
                icon: Icons.cloud_off_rounded,
                message:
                    '현재 오프라인 상태입니다. 동기화·로그아웃·계정 탈퇴는 인터넷 연결 후 이용할 수 있으며, 오프라인에서도 학습은 정상 저장됩니다.',
                containerColor: semanticTheme.ratingHardContainer,
                foregroundColor: semanticTheme.ratingHardForeground,
              ),
            ] else if (accountState.errorMessage != null) ...<Widget>[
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
                isOnline: isOnline,
                canForceSignOut: accountState.canForceSignOut,
                lastSyncSummary: accountState.lastSyncSummary,
                onSyncNow: viewModel.syncNow,
                onSignOut: () => _confirmSignOut(
                  context: context,
                  onConfirmed: viewModel.signOut,
                ),
                onForceSignOut: () => _confirmForceSignOut(
                  context: context,
                  onConfirmed: () => viewModel.signOut(force: true),
                ),
                onDeleteAccount: () => _confirmDeleteAccount(
                  context: context,
                  onConfirmed: viewModel.deleteAccount,
                ),
              )
            else
              _SignedOutSection(
                isBusy: accountState.isBusy,
                isOnline: isOnline,
                onSignInWithGoogle: () async {
                  final didSignIn = await viewModel.signInWithGoogle();
                  if (didSignIn && context.mounted) {
                    Navigator.of(context).pop();
                  }
                },
                onSignInWithApple: () async {
                  final didSignIn = await viewModel.signInWithApple();
                  if (didSignIn && context.mounted) {
                    Navigator.of(context).pop();
                  }
                },
              ),
          ],
        ),
      ),
    );
  }

  /// 로그아웃 전 미동기화 기록 클라우드 저장 및 기기 기록 초기화 안내 다이얼로그를 표시합니다.
  Future<void> _confirmSignOut({
    required BuildContext context,
    required Future<void> Function() onConfirmed,
  }) async {
    final shouldSignOut = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('로그아웃할까요?'),
        content: const Text(
          '미동기화 학습 기록을 계정에 안전하게 저장한 뒤 로그아웃합니다.\n'
          '로그아웃 후 이 기기의 학습 기록은 초기화되며, 같은 계정으로 다시 로그인하면 복원됩니다.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('취소'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('로그아웃'),
          ),
        ],
      ),
    );
    if (shouldSignOut == true) {
      await onConfirmed();
    }
  }

  /// 동기화 실패 후 미동기화 기록을 버리고 강제 로그아웃할지 재확인하는 다이얼로그를 표시합니다.
  Future<void> _confirmForceSignOut({
    required BuildContext context,
    required Future<void> Function() onConfirmed,
  }) async {
    final colorScheme = Theme.of(context).colorScheme;
    final shouldForceSignOut = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('강제 로그아웃할까요?'),
        content: const Text(
          '아직 클라우드에 백업되지 않은 이 기기의 최근 학습 기록이 삭제되고 즉시 로그아웃됩니다.\n'
          '계정이 다른 기기에서 탈퇴되었거나 동기화 오류가 지속될 때만 사용해 주세요.',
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
            child: const Text('강제 로그아웃'),
          ),
        ],
      ),
    );
    if (shouldForceSignOut == true) {
      await onConfirmed();
    }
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
    required this.isOnline,
    required this.onSignInWithGoogle,
    required this.onSignInWithApple,
  });

  final bool isBusy;
  final bool isOnline;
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
    final isActionDisabled = isBusy || !isOnline;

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
          onPressed: isActionDisabled ? null : onSignInWithGoogle,
          style: socialButtonStyle,
          icon: const SizedBox(
            width: _providerIconSlotSize,
            height: _providerIconSlotSize,
            child: Center(child: GoogleBrandMark(size: _googleGlyphSize)),
          ),
          label: const Text('Google로 계속하기'),
        ),
        const SizedBox(height: AppDimensions.spacingSmall),
        OutlinedButton.icon(
          onPressed: isActionDisabled ? null : onSignInWithApple,
          style: socialButtonStyle,
          icon: SizedBox(
            width: _providerIconSlotSize,
            height: _providerIconSlotSize,
            child: Center(
              child: Icon(
                Icons.apple,
                size: _appleIconSize,
                color: isActionDisabled
                    ? colorScheme.onSurface.withValues(alpha: 0.38)
                    : colorScheme.onSurface,
              ),
            ),
          ),
          label: const Text('Apple로 계속하기'),
        ),
        const SizedBox(height: AppDimensions.spacingMedium),
        const LegalLinksSection(showConsentCaption: true),
      ],
    );
  }
}

/// 로그인된 상태에서 계정 요약, 수동 동기화, 로그아웃 및 탈퇴 버튼을 표시하는 섹션입니다.
final class _SignedInSection extends StatelessWidget {
  const _SignedInSection({
    required this.user,
    required this.isBusy,
    required this.isOnline,
    required this.canForceSignOut,
    required this.lastSyncSummary,
    required this.onSyncNow,
    required this.onSignOut,
    required this.onForceSignOut,
    required this.onDeleteAccount,
  });

  final AuthUser user;
  final bool isBusy;
  final bool isOnline;
  final bool canForceSignOut;
  final SyncSummary? lastSyncSummary;
  final Future<void> Function() onSyncNow;
  final Future<void> Function() onSignOut;
  final Future<void> Function() onForceSignOut;
  final Future<void> Function() onDeleteAccount;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isActionDisabled = isBusy || !isOnline;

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
          onPressed: isActionDisabled ? null : onSyncNow,
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(
              AppDimensions.minTouchTargetSize,
            ),
          ),
          icon: const Icon(Icons.sync_rounded),
          label: Text(isBusy ? '동기화 중...' : '지금 동기화'),
        ),
        const SizedBox(height: AppDimensions.spacingSmall),
        OutlinedButton(
          onPressed: isActionDisabled ? null : onSignOut,
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(
              AppDimensions.minTouchTargetSize,
            ),
          ),
          child: const Text('로그아웃'),
        ),
        if (canForceSignOut) ...<Widget>[
          const SizedBox(height: AppDimensions.spacingSmall),
          OutlinedButton(
            onPressed: isBusy ? null : onForceSignOut,
            style: OutlinedButton.styleFrom(
              foregroundColor: colorScheme.error,
              side: BorderSide(color: colorScheme.error),
              minimumSize: const Size.fromHeight(
                AppDimensions.minTouchTargetSize,
              ),
            ),
            child: const Text('미동기화 기록을 버리고 강제 로그아웃'),
          ),
        ],
        const SizedBox(height: AppDimensions.spacingSmall),
        Center(
          child: TextButton(
            onPressed: isActionDisabled ? null : onDeleteAccount,
            style: TextButton.styleFrom(
              foregroundColor: colorScheme.error,
              minimumSize: const Size(
                AppDimensions.minTouchTargetSize,
                AppDimensions.minTouchTargetSize,
              ),
            ),
            child: const Text('계정 탈퇴'),
          ),
        ),
        const SizedBox(height: AppDimensions.spacingExtraSmall),
        const LegalLinksSection(showConsentCaption: false),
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

/// 시트 상단에 오프라인 경고, 동기화 완료 또는 오류 메시지를 표시하는 인라인 피드백 배너입니다.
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

    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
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
      ),
    );
  }
}
