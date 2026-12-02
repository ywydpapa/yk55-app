import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import 'greetings_list_screen.dart';
import 'cabinet_periods_screen.dart';
import 'server_settings_dialog.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    GreetingsListScreen(),
    CabinetPeriodsScreen(),
  ];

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: AppTheme.accentGold,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.auto_awesome, color: Colors.white, size: 16),
            ),
            const SizedBox(width: 8),
            const Flexible(
              child: Text(
                'LC355-A 55주년 기념지',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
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
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.menu_book),
            activeIcon: Icon(Icons.menu_book, color: AppTheme.primaryBlue),
            label: '축사 / 회고사',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.account_balance),
            activeIcon: Icon(Icons.account_balance, color: AppTheme.primaryBlue),
            label: '역대 캐비넷',
          ),
        ],
      ),
    );
  }
}
