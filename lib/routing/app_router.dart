import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:k_voca_3000/routing/routes.dart';
import 'package:k_voca_3000/ui/core/ui/state_views.dart';
import 'package:material_ui/material_ui.dart';

/// 하단 3탭(홈 / 단어 학습 / 구문·문법) 상태를 보존하는 [GoRouter] 인스턴스를 제공합니다.
final Provider<GoRouter> appRouterProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: AppRoutes.home,
    routes: <RouteBase>[
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return _AppShellScaffold(navigationShell: navigationShell);
        },
        branches: <StatefulShellBranch>[
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => const _TabPlaceholderScreen(
                  title: '케이보카 3000',
                  subtitle: '홈 대시보드가 이곳에 표시됩니다.',
                  icon: Icons.home_rounded,
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.vocabTrack,
                builder: (context, state) => const _TabPlaceholderScreen(
                  title: '단어 학습',
                  subtitle: 'Track 1 수준별 단어 학습이 이곳에 표시됩니다.',
                  icon: Icons.style_rounded,
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.grammarTrack,
                builder: (context, state) => const _TabPlaceholderScreen(
                  title: '구문·문법',
                  subtitle: 'Track 2 단어 연계 구문·문법 학습이 이곳에 표시됩니다.',
                  icon: Icons.menu_book_rounded,
                ),
              ),
            ],
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

/// 3개 최상위 학습 탭을 전환하는 공용 하단 [NavigationBar] 쉘 스캐폴드입니다.
final class _AppShellScaffold extends StatelessWidget {
  const _AppShellScaffold({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (destinationIndex) {
          navigationShell.goBranch(
            destinationIndex,
            initialLocation: destinationIndex == navigationShell.currentIndex,
          );
        },
        destinations: const <NavigationDestination>[
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: '홈',
          ),
          NavigationDestination(
            icon: Icon(Icons.style_outlined),
            selectedIcon: Icon(Icons.style_rounded),
            label: '단어 학습',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book_rounded),
            label: '구문·문법',
          ),
        ],
      ),
    );
  }
}

/// 각 탭의 본 화면 연결 전 라우팅 검증을 위한 임시 플레이스홀더 화면입니다.
final class _TabPlaceholderScreen extends StatelessWidget {
  const _TabPlaceholderScreen({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: EmptyStateView(icon: icon, title: title, subtitle: subtitle),
    );
  }
}
