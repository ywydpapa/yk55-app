import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/logo_watermark_background.dart';
import 'greetings_list_screen.dart';
import 'cabinet_periods_screen.dart';
import 'clubs_list_screen.dart';
import 'honors_screen.dart';
import 'encyclopedia_screen.dart';
import 'regulations_screen.dart';
import 'news_list_screen.dart';
import 'server_settings_dialog.dart';

class _ChapterNavItem {
  final String label;
  final IconData icon;
  final Widget screen;

  const _ChapterNavItem({
    required this.label,
    required this.icon,
    required this.screen,
  });
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int? _currentIndex;
  final Set<int> _loadedChapters = {};
  late final PageController _pageController = PageController(initialPage: 0);
  int? _programmaticTargetPage;

  static const List<_ChapterNavItem> _chapters = [
    _ChapterNavItem(
      label: '제1장 축사',
      icon: Icons.menu_book,
      screen: GreetingsListScreen(),
    ),
    _ChapterNavItem(
      label: '제2장 역대총재, 총장',
      icon: Icons.account_balance,
      screen: CabinetPeriodsScreen(),
    ),
    _ChapterNavItem(
      label: '제3장 역대 사업개요',
      icon: Icons.business_center,
      screen: CabinetPeriodsScreen(
        scope: PeriodStaffScope.serviceOverview,
      ),
    ),
    _ChapterNavItem(
      label: '제4장 역대 지구임원',
      icon: Icons.groups,
      screen: CabinetPeriodsScreen(
        scope: PeriodStaffScope.districtOfficers,
      ),
    ),
    _ChapterNavItem(
      label: '제5장 탁월한 봉사인',
      icon: Icons.emoji_events,
      screen: HonorsScreen(),
    ),
    _ChapterNavItem(
      label: '제6장 라이온스 백과',
      icon: Icons.library_books,
      screen: EncyclopediaScreen(),
    ),
    _ChapterNavItem(
      label: '제7장 헌장 및 제규정',
      icon: Icons.gavel,
      screen: RegulationsScreen(),
    ),
    _ChapterNavItem(
      label: '제8장 355-A 지구 클럽현황',
      icon: Icons.location_city,
      screen: ClubsListScreen(),
    ),
    _ChapterNavItem(
      label: '제9장 최신뉴스',
      icon: Icons.newspaper,
      screen: NewsListScreen(),
    ),
  ];

  late final List<GlobalKey> _navItemKeys =
      List.generate(_chapters.length, (_) => GlobalKey());

  @override
  void initState() {
    super.initState();
    _pageController.addListener(_onPageScroll);
    ApiService().init().then((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _pageController.removeListener(_onPageScroll);
    _pageController.dispose();
    super.dispose();
  }

  void _onPageScroll() {
    if (_programmaticTargetPage != null || !_pageController.hasClients) return;
    final page = _pageController.page;
    if (page == null) return;

    final floorIdx = page.floor() - 1;
    final ceilIdx = page.ceil() - 1;
    bool changed = false;

    if (floorIdx >= 0 &&
        floorIdx < _chapters.length &&
        !_loadedChapters.contains(floorIdx)) {
      _loadedChapters.add(floorIdx);
      changed = true;
    }
    if (ceilIdx >= 0 &&
        ceilIdx < _chapters.length &&
        !_loadedChapters.contains(ceilIdx)) {
      _loadedChapters.add(ceilIdx);
      changed = true;
    }
    if (changed && mounted) {
      setState(() {});
    }
  }

  void _scrollNavToIndex(int index) {
    final itemContext = _navItemKeys[index].currentContext;
    if (itemContext != null) {
      Scrollable.ensureVisible(
        itemContext,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
        alignment: 0.5,
      );
    }
  }

  void _onPageChanged(int pageIndex) {
    if (_programmaticTargetPage != null) {
      if (pageIndex == _programmaticTargetPage) {
        _programmaticTargetPage = null;
      } else {
        return;
      }
    }

    final int? nextChapter = pageIndex == 0 ? null : pageIndex - 1;
    if (_currentIndex != nextChapter ||
        (nextChapter != null && !_loadedChapters.contains(nextChapter))) {
      setState(() {
        _currentIndex = nextChapter;
        if (nextChapter != null) {
          _loadedChapters.add(nextChapter);
        }
      });
    }
    if (nextChapter != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _scrollNavToIndex(nextChapter);
      });
    }
  }

  void _openServerSettings() {
    ServerSettingsDialog.show(
      context,
      onSaved: () {
        setState(() {});
      },
    );
  }

  void _goHome() {
    if (_currentIndex == null) return;
    setState(() {
      _currentIndex = null;
    });
    if (_pageController.hasClients) {
      _programmaticTargetPage = 0;
      _pageController
          .animateToPage(
            0,
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOut,
          )
          .whenComplete(() {
        if (mounted) _programmaticTargetPage = null;
      });
    }
  }

  void _selectChapter(int index) {
    final targetPage = index + 1;
    if (_currentIndex != index) {
      setState(() {
        _currentIndex = index;
        _loadedChapters.add(index);
      });
    }
    if (_pageController.hasClients) {
      final currentPage = _pageController.page?.round() ?? 0;
      if (currentPage != targetPage) {
        _programmaticTargetPage = targetPage;
        if ((currentPage - targetPage).abs() <= 1) {
          _pageController
              .animateToPage(
                targetPage,
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeOut,
              )
              .whenComplete(() {
            if (mounted) _programmaticTargetPage = null;
          });
        } else {
          _pageController.jumpToPage(targetPage);
          _programmaticTargetPage = null;
        }
      }
    }
    _scrollNavToIndex(index);
  }

  Widget _buildDefaultHomeScreen() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final minSide = math.min(
          constraints.maxWidth,
          constraints.maxHeight,
        );
        final logoSize = minSide * 0.8;

        return Stack(
          children: [
            Center(
              child: Image.asset(
                'assets/images/app_logo.png',
                width: logoSize,
                height: logoSize,
                fit: BoxFit.contain,
              ),
            ),
            Positioned(
              left: 16,
              right: 16,
              bottom: 18,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.swipe_left,
                    size: 16,
                    color: AppTheme.primaryBlue.withValues(alpha: 0.55),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '좌우로 넘겨 제1장부터 차례로 볼 수 있습니다',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppTheme.primaryBlue.withValues(alpha: 0.65),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildScrollableBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(
          top: BorderSide(color: Color(0xFFE2E8F0), width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Row(
            children: List.generate(_chapters.length, (index) {
              final item = _chapters[index];
              final isSelected = _currentIndex == index;
              final contentColor =
                  isSelected ? AppTheme.primaryBlue : const Color(0xFF64748B);

              return Padding(
                key: _navItemKeys[index],
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: Material(
                  color: isSelected
                      ? AppTheme.primaryBlue.withValues(alpha: 0.1)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => _selectChapter(index),
                    child: Container(
                      constraints: const BoxConstraints(minWidth: 88),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            item.icon,
                            size: 22,
                            color: contentColor,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item.label,
                            maxLines: 1,
                            softWrap: false,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.w500,
                              color: contentColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: GestureDetector(
          onTap: _goHome,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                'assets/images/app_logo.png',
                width: 28,
                height: 28,
                fit: BoxFit.contain,
              ),
              const SizedBox(width: 8),
              const Flexible(
                child: Text(
                  '국제라이온스협회 355-A지구 55주년 기념지',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.dns),
            tooltip: '서버 설정 (${ApiService().baseUrl})',
            onPressed: _openServerSettings,
          ),
        ],
      ),
      body: PageView.builder(
        controller: _pageController,
        itemCount: _chapters.length + 1,
        onPageChanged: _onPageChanged,
        itemBuilder: (context, pageIndex) {
          if (pageIndex == 0) {
            return _KeepAlivePage(child: _buildDefaultHomeScreen());
          }
          final chapterIndex = pageIndex - 1;
          if (!_loadedChapters.contains(chapterIndex)) {
            return const SizedBox.shrink();
          }
          return _KeepAlivePage(
            child: LogoWatermarkBackground(
              child: _chapters[chapterIndex].screen,
            ),
          );
        },
      ),
      bottomNavigationBar: _buildScrollableBottomNav(),
    );
  }
}

class _KeepAlivePage extends StatefulWidget {
  final Widget child;

  const _KeepAlivePage({required this.child});

  @override
  State<_KeepAlivePage> createState() => _KeepAlivePageState();
}

class _KeepAlivePageState extends State<_KeepAlivePage>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}
