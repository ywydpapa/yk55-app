import 'package:flutter/material.dart';
import '../models/encyclopedia.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import 'encyclopedia_detail_screen.dart';

class EncyclopediaScreen extends StatefulWidget {
  const EncyclopediaScreen({super.key});

  static const List<EncyclopediaDocSummary> fallbackItems = [
    EncyclopediaDocSummary(
      docNo: 1,
      sortNo: 1,
      docCategory: '국제협회',
      docTitle: '국제라이온스협회',
    ),
    EncyclopediaDocSummary(
      docNo: 2,
      sortNo: 2,
      docCategory: '조직·임무',
      docTitle: '라이온스의 조직과 임무',
    ),
    EncyclopediaDocSummary(
      docNo: 3,
      sortNo: 3,
      docCategory: '대회·행사',
      docTitle: '라이온스 각종대회',
    ),
    EncyclopediaDocSummary(
      docNo: 4,
      sortNo: 4,
      docCategory: '국제재단(LCIF)',
      docTitle: '국제라이온스 재단',
    ),
    EncyclopediaDocSummary(
      docNo: 5,
      sortNo: 5,
      docCategory: '홍보·미디어',
      docTitle: '공식어판 라이온지',
    ),
    EncyclopediaDocSummary(
      docNo: 6,
      sortNo: 6,
      docCategory: '홍보·미디어',
      docTitle: '라이온스 인터넷 홈페이지',
    ),
    EncyclopediaDocSummary(
      docNo: 7,
      sortNo: 7,
      docCategory: '대회·행사',
      docTitle: 'UN과 라이온스의 날',
    ),
    EncyclopediaDocSummary(
      docNo: 8,
      sortNo: 8,
      docCategory: '용어·안내',
      docTitle: '라이온스 관계 용어',
    ),
  ];

  static IconData iconForSortNo(int sortNo) {
    switch (sortNo) {
      case 1:
        return Icons.public;
      case 2:
        return Icons.account_tree_outlined;
      case 3:
        return Icons.emoji_events_outlined;
      case 4:
        return Icons.volunteer_activism_outlined;
      case 5:
        return Icons.menu_book_outlined;
      case 6:
        return Icons.language;
      case 7:
        return Icons.event_available_outlined;
      case 8:
        return Icons.translate_outlined;
      default:
        return Icons.library_books_outlined;
    }
  }

  @override
  State<EncyclopediaScreen> createState() => _EncyclopediaScreenState();
}

class _EncyclopediaScreenState extends State<EncyclopediaScreen> {
  late Future<List<EncyclopediaDocSummary>> _docsFuture;

  @override
  void initState() {
    super.initState();
    _loadDocs();
  }

  void _loadDocs() {
    setState(() {
      _docsFuture = _fetchWithFallback();
    });
  }

  Future<List<EncyclopediaDocSummary>> _fetchWithFallback() async {
    try {
      final list = await ApiService().fetchEncyclopediaDocs();
      return list.isEmpty ? EncyclopediaScreen.fallbackItems : list;
    } catch (_) {
      return EncyclopediaScreen.fallbackItems;
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<EncyclopediaDocSummary>>(
      future: _docsFuture,
      initialData: EncyclopediaScreen.fallbackItems,
      builder: (context, snapshot) {
        final items = snapshot.data ?? EncyclopediaScreen.fallbackItems;
        return RefreshIndicator(
          onRefresh: () async => _loadDocs(),
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            itemCount: items.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                return _buildHeaderBanner(items.length);
              }
              return _buildTopicCard(context, items[index - 1]);
            },
          ),
        );
      },
    );
  }

  Widget _buildHeaderBanner(int totalCount) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.primaryBlue, AppTheme.secondaryNavy],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryBlue.withValues(alpha: 0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppTheme.accentGold.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppTheme.accentGold.withValues(alpha: 0.65),
              ),
            ),
            child: const Icon(
              Icons.library_books,
              color: AppTheme.accentGold,
              size: 26,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '라이온스 백과',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '총 $totalCount개 항목',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopicCard(BuildContext context, EncyclopediaDocSummary item) {
    final numberLabel =
        (item.sortNo > 0 ? item.sortNo : item.docNo).toString().padLeft(2, '0');
    final icon = EncyclopediaScreen.iconForSortNo(item.sortNo);

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => EncyclopediaDetailScreen(docSummary: item),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppTheme.primaryBlue.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  numberLabel,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryBlue,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.docTitle,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    if (item.versionLabel != null &&
                        item.versionLabel!.trim().isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        item.versionLabel!,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (item.hasContent)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryBlue.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Text(
                    '열람',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.primaryBlue,
                    ),
                  ),
                ),
              const SizedBox(width: 8),
              Icon(
                icon,
                size: 22,
                color: AppTheme.secondaryNavy.withValues(alpha: 0.7),
              ),
              const SizedBox(width: 4),
              const Icon(
                Icons.chevron_right,
                size: 20,
                color: Color(0xFF94A3B8),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
