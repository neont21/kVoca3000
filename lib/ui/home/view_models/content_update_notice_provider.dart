import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 원격 정적 학습 번들(`bundles/latest/manifest.json`) 적용 시 홈 대시보드 상단에
/// 1회성으로 표시할 콘텐츠 업데이트 안내 문구 상태를 관리하는 Notifier입니다.
final class ContentUpdateNoticeNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  /// 원격 번들의 `updateNotice` 문구를 정규화해 배너 표시 상태로 설정합니다.
  void showNotice(String message) {
    final normalized = message.trim();
    if (normalized.isEmpty) {
      return;
    }
    state = normalized;
  }

  /// 사용자가 닫기 버튼을 탭했을 때 안내 배너를 숨깁니다.
  void dismiss() {
    state = null;
  }
}

/// 홈 대시보드 상단 콘텐츠 업데이트 안내 문구 프로바이더입니다.
///
/// 원격 번들에 `updateNotice`가 없거나 사용자가 닫은 경우 `null`을 유지하며,
/// 평소에는 홈 화면에 어떠한 시각적 요소도 렌더링하지 않습니다.
final contentUpdateNoticeProvider =
    NotifierProvider<ContentUpdateNoticeNotifier, String?>(
      ContentUpdateNoticeNotifier.new,
    );
