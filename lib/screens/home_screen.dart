import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/logo_watermark_background.dart';
import 'greetings_list_screen.dart';
import 'cabinet_periods_screen.dart';
import 'clubs_list_screen.dart';
import 'honors_screen.dart';
import 'chapter_placeholder_screen.dart';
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
      screen: ChapterPlaceholderScreen(
        chapterNumber: '제6장',
        title: '라이온스 백과',
        icon: Icons.library_books,
      ),
    ),
    _ChapterNavItem(
      label: '제7장 헌장 및 제규정',
      icon: Icons.gavel,
      screen: ChapterPlaceholderScreen(
        chapterNumber: '제7장',
        title: '헌장 및 제규정',
        icon: Icons.gavel,
      ),
    ),
    _ChapterNavItem(
      label: '제8장 355-A 지구 클럽현황',
      icon: Icons.location_city,
      screen: ClubsListScreen(),
    ),
  ];

  late final List<GlobalKey> _navItemKeys =
      List.generate(_chapters.length, (_) => GlobalKey());

  @override
  void initState() {
    super.initState();
    ApiService().init().then((_) {
      if (mounted) setState(() {});
    });
  }

  void _openServerSettings() {
    ServerSettingsDialog.show(
      context,
      onSaved: () {
        setState(() {});
      },
    );
  }

  void _selectChapter(int index) {
    if (_currentIndex != index) {
      setState(() {
        _currentIndex = index;
        _loadedChapters.add(index);
      });
    }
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

  Widget _buildDefaultHomeScreen() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final minSide = math.min(
          constraints.maxWidth,
          constraints.maxHeight,
        );
        final logoSize = minSide * 0.8;

        return Center(
          child: Image.asset(
            'assets/images/app_logo.png',
            width: logoSize,
            height: logoSize,
            fit: BoxFit.contain,
          ),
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
          onTap: () {
            if (_currentIndex != null) {
              setState(() {
                _currentIndex = null;
              });
            }
          },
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
      body: IndexedStack(
        index: _currentIndex == null ? 0 : _currentIndex! + 1,
        children: [
          _buildDefaultHomeScreen(),
          ...List.generate(_chapters.length, (index) {
            if (!_loadedChapters.contains(index)) {
              return const SizedBox.shrink();
            }
            return LogoWatermarkBackground(
              child: _chapters[index].screen,
            );
          }),
        ],
      ),
      bottomNavigationBar: _buildScrollableBottomNav(),
    );
  }
}
