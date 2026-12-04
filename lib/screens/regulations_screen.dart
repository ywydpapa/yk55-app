import 'package:flutter/material.dart';
import '../models/charter.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import 'charter_detail_screen.dart';

class RegulationsScreen extends StatefulWidget {
  const RegulationsScreen({super.key});

  static const List<CharterDocSummary> fallbackItems = [
    CharterDocSummary(docNo: 1, sortNo: 1, docCategory: '국제·표준헌장', docTitle: '국제라이온스협회 헌장 및 부칙'),
    CharterDocSummary(docNo: 2, sortNo: 2, docCategory: '국제·표준헌장', docTitle: '표준 지구헌장 및 부칙'),
    CharterDocSummary(docNo: 3, sortNo: 3, docCategory: '국제·표준헌장', docTitle: '국제협회 표준클럽 헌장 및 부칙'),
    CharterDocSummary(docNo: 4, sortNo: 4, docCategory: '국제·표준헌장', docTitle: '표준 레오클럽 헌장'),
    CharterDocSummary(docNo: 5, sortNo: 5, docCategory: '연합회·복합지구', docTitle: '국제라이온스협회 한국연합회 정관'),
    CharterDocSummary(docNo: 6, sortNo: 6, docCategory: '연합회·복합지구', docTitle: '한국시력보존센타 회칙'),
    CharterDocSummary(docNo: 7, sortNo: 7, docCategory: '연합회·복합지구', docTitle: '355복합지구 헌장 및 부칙'),
    CharterDocSummary(docNo: 8, sortNo: 8, docCategory: '연합회·복합지구', docTitle: '355복합지구 총재협의회 의장선거관리 규정'),
    CharterDocSummary(docNo: 9, sortNo: 9, docCategory: '355-A지구 헌장', docTitle: '355-A지구 헌장 및 부칙'),
    CharterDocSummary(docNo: 10, sortNo: 10, docCategory: '355-A지구 규정', docTitle: '355-A지구 총재·지구 제1,2부총재 선거관리 규정'),
    CharterDocSummary(docNo: 11, sortNo: 11, docCategory: '355-A지구 규정', docTitle: '355-A지구 총재·지구 제1,2부총재 선거관리 규정 시행세칙'),
    CharterDocSummary(docNo: 12, sortNo: 12, docCategory: '355-A지구 규정', docTitle: '355-A지구 조의규정'),
    CharterDocSummary(docNo: 13, sortNo: 13, docCategory: '355-A지구 규정', docTitle: '355-A지구 표창규정'),
    CharterDocSummary(docNo: 14, sortNo: 14, docCategory: '355-A지구 규정', docTitle: '355-A지구 회관관리 운영위원회 규정'),
    CharterDocSummary(docNo: 15, sortNo: 15, docCategory: '355-A지구 규정', docTitle: '355-A (부산)지구 라이온스 회관 재건축 추진위원회 규정'),
    CharterDocSummary(docNo: 16, sortNo: 16, docCategory: '장학회', docTitle: '재단법인 국제라이온스협회 부산지구 장학회 정관'),
    CharterDocSummary(docNo: 17, sortNo: 17, docCategory: '장학회', docTitle: '재단법인 국제라이온스협회 부산지구 장학회 정관 시행세칙'),
    CharterDocSummary(docNo: 18, sortNo: 18, docCategory: '355-A지구 규정', docTitle: '355-A지구 처무규정'),
    CharterDocSummary(docNo: 19, sortNo: 19, docCategory: '355-A지구 규정', docTitle: '355-A지구 인사 규정'),
    CharterDocSummary(docNo: 20, sortNo: 20, docCategory: '355-A지구 규정', docTitle: '355-A지구 문서규정'),
    CharterDocSummary(docNo: 21, sortNo: 21, docCategory: '355-A지구 규정', docTitle: '355-A지구 재무·회계 규정'),
    CharterDocSummary(docNo: 22, sortNo: 22, docCategory: '355-A지구 규정', docTitle: '355-A지구 위임전결 규정'),
    CharterDocSummary(docNo: 23, sortNo: 23, docCategory: '355-A지구 규정', docTitle: '355-A지구 감사규정'),
    CharterDocSummary(docNo: 24, sortNo: 24, docCategory: '355-A지구 규정', docTitle: '355-A지구 연수원규정'),
    CharterDocSummary(docNo: 25, sortNo: 25, docCategory: '355-A지구 규정', docTitle: '355-A지구 운영위원회 규정'),
    CharterDocSummary(docNo: 26, sortNo: 26, docCategory: '355-A지구 규정', docTitle: '355-A지구 인사위원회 규정'),
    CharterDocSummary(docNo: 27, sortNo: 27, docCategory: '355-A지구 규정', docTitle: '355-A지구 중, 장기 발전위원회 규정'),
    CharterDocSummary(docNo: 28, sortNo: 28, docCategory: '355-A지구 규정', docTitle: '355-A지구 윤리위원회 규정'),
  ];

  @override
  State<RegulationsScreen> createState() => _RegulationsScreenState();
}

class _RegulationsScreenState extends State<RegulationsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  late Future<List<CharterDocSummary>> _chartersFuture;

  @override
  void initState() {
    super.initState();
    _loadCharters();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _loadCharters() {
    setState(() {
      _chartersFuture = _fetchWithFallback();
    });
  }

  Future<List<CharterDocSummary>> _fetchWithFallback() async {
    try {
      final list = await ApiService().fetchCharters();
      return list.isEmpty ? RegulationsScreen.fallbackItems : list;
    } catch (_) {
      return RegulationsScreen.fallbackItems;
    }
  }

  List<CharterDocSummary> _filterItems(List<CharterDocSummary> source) {
    final q = _searchQuery.trim().toLowerCase();
    if (q.isEmpty) return source;
    return source
        .where(
          (item) =>
              item.docTitle.toLowerCase().contains(q) ||
              item.docCategory.toLowerCase().contains(q) ||
              item.sortNo.toString().contains(q),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          color: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: TextField(
            controller: _searchController,
            onChanged: (val) => setState(() => _searchQuery = val),
            decoration: InputDecoration(
              hintText: '헌장, 정관, 규정명 검색...',
              prefixIcon: const Icon(Icons.search, color: AppTheme.primaryBlue),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, size: 20),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _searchQuery = '');
                      },
                    )
                  : null,
              filled: true,
              fillColor: const Color(0xFFF1F5F9),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(24),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async => _loadCharters(),
            child: FutureBuilder<List<CharterDocSummary>>(
              future: _chartersFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final allItems = snapshot.data ?? RegulationsScreen.fallbackItems;
                final items = _filterItems(allItems);

                if (items.isEmpty) {
                  return SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Container(
                      height: MediaQuery.of(context).size.height * 0.5,
                      alignment: Alignment.center,
                      child: const Text(
                        '검색 결과가 없습니다.',
                        style: TextStyle(color: Colors.grey, fontSize: 14),
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
                  itemCount: items.length + 1,
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return _buildHeaderBanner(allItems.length, items.length);
                    }
                    return _buildRegulationCard(items[index - 1], index);
                  },
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeaderBanner(int totalCount, int visibleCount) {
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
              Icons.gavel,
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
                  '헌장 및 제 규정',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _searchQuery.trim().isEmpty
                      ? '총 $totalCount개 항목'
                      : '검색 결과 $visibleCount건',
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

  Widget _buildRegulationCard(CharterDocSummary item, int displayIndex) {
    final numberValue = item.sortNo > 0 ? item.sortNo : displayIndex;
    final numberLabel = numberValue.toString().padLeft(2, '0');
    final canOpen = item.hasContent;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: canOpen
            ? () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CharterDetailScreen(docSummary: item),
                  ),
                );
              }
            : null,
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
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF0F172A),
                        height: 1.35,
                      ),
                    ),
                    if (canOpen &&
                        item.versionLabel != null &&
                        item.versionLabel!.trim().isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 5),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryBlue.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            item.versionLabel!.trim(),
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primaryBlue,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                canOpen ? Icons.chevron_right : Icons.description_outlined,
                size: 20,
                color: canOpen
                    ? AppTheme.primaryBlue
                    : AppTheme.secondaryNavy.withValues(alpha: 0.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
