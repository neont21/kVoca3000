import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:k_voca_3000/domain/models/word.dart';
import 'package:k_voca_3000/routing/routes.dart';
import 'package:k_voca_3000/ui/bookmarks/widgets/bookmark_study_screen.dart';
import 'package:k_voca_3000/ui/bookmarks/widgets/sentence_bookmarks_screen.dart';
import 'package:k_voca_3000/ui/bookmarks/widgets/word_bookmarks_screen.dart';
import 'package:k_voca_3000/ui/core/ui/adaptive_layout.dart';
import 'package:k_voca_3000/ui/core/ui/web_mobile_app_links.dart';
import 'package:k_voca_3000/ui/grammar_track/widgets/grammar_track_screen.dart';
import 'package:k_voca_3000/ui/home/widgets/home_screen.dart';
import 'package:k_voca_3000/ui/vocab_list/widgets/vocab_list_screen.dart';
import 'package:k_voca_3000/ui/vocab_track/view_models/vocab_track_ui_state.dart';
import 'package:k_voca_3000/ui/vocab_track/widgets/vocab_track_screen.dart';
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
                builder: (context, state) => const HomeScreen(),
                routes: <RouteBase>[
                  GoRoute(
                    path: AppRoutes.levelWordsSegment,
                    builder: (context, state) {
                      final levelName = state.pathParameters['levelName'];
                      final level = WordLevel.values.firstWhere(
                        (candidate) => candidate.name == levelName,
                        orElse: () => WordLevel.elementary,
                      );
                      return VocabListScreen(level: level);
                    },
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.vocabTrack,
                builder: (context, state) => const VocabTrackScreen(),
                routes: <RouteBase>[
                  GoRoute(
                    path: AppRoutes.wordBookmarksSegment,
                    builder: (context, state) => const WordBookmarksScreen(),
                    routes: <RouteBase>[
                      GoRoute(
                        path: AppRoutes.wordBookmarkStudySegment,
                        builder: (context, state) {
                          final modeName = state.uri.queryParameters['mode'];
                          final mode = VocabStudyMode.values.firstWhere(
                            (candidate) => candidate.name == modeName,
                            orElse: () => VocabStudyMode.flashcard,
                          );
                          return BookmarkStudyScreen(studyMode: mode);
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.grammarTrack,
                builder: (context, state) => const GrammarTrackScreen(),
                routes: <RouteBase>[
                  GoRoute(
                    path: AppRoutes.sentenceBookmarksSegment,
                    builder: (context, state) =>
                        const SentenceBookmarksScreen(),
                  ),
                ],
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

/// 3개 최상위 학습 탭을 가용 너비에 따라 하단 [NavigationBar](<600pt) 또는
/// 좌측 [NavigationRail](>=600pt, 폴더블·태블릿·데스크톱)로 전환하는 적응형 쉘 스캐폴드입니다.
final class _AppShellScaffold extends StatelessWidget {
  const _AppShellScaffold({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  void _onSelectDestination(int destinationIndex) {
    navigationShell.goBranch(
      destinationIndex,
      initialLocation: destinationIndex == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final useNavigationRail =
            constraints.maxWidth >= AdaptiveBreakpoints.medium;
        if (!useNavigationRail) {
          return Scaffold(
            body: navigationShell,
            bottomNavigationBar: NavigationBar(
              selectedIndex: navigationShell.currentIndex,
              onDestinationSelected: _onSelectDestination,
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

        final isExtended =
            constraints.maxWidth >= AdaptiveBreakpoints.expanded;
        return Scaffold(
          body: Row(
            children: <Widget>[
              SafeArea(
                right: false,
                child: NavigationRail(
                  selectedIndex: navigationShell.currentIndex,
                  onDestinationSelected: _onSelectDestination,
                  extended: isExtended,
                  labelType: isExtended
                      ? NavigationRailLabelType.none
                      : NavigationRailLabelType.all,
                  trailingAtBottom: true,
                  trailing: kIsWeb
                      ? WebMobileAppLinks(
                          layout: isExtended
                              ? WebMobileAppLinksLayout.railExtended
                              : WebMobileAppLinksLayout.railCompact,
                        )
                      : null,
                  destinations: const <NavigationRailDestination>[
                    NavigationRailDestination(
                      icon: Icon(Icons.home_outlined),
                      selectedIcon: Icon(Icons.home_rounded),
                      label: Text('홈'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.style_outlined),
                      selectedIcon: Icon(Icons.style_rounded),
                      label: Text('단어 학습'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.menu_book_outlined),
                      selectedIcon: Icon(Icons.menu_book_rounded),
                      label: Text('구문·문법'),
                    ),
                  ],
                ),
              ),
              const SafeArea(
                left: false,
                right: false,
                child: VerticalDivider(width: 1),
              ),
              Expanded(child: navigationShell),
            ],
          ),
        );
      },
    );
  }
}
