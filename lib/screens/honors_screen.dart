import 'package:flutter/material.dart';
import '../models/honor.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import 'convention_detail_screen.dart';

class _HonorCategory {
  final String code;
  final String label;
  final IconData icon;
  final bool isConvention;

  const _HonorCategory({
    required this.code,
    required this.label,
    required this.icon,
    this.isConvention = false,
  });
}

class HonorsScreen extends StatefulWidget {
  const HonorsScreen({super.key});

  @override
  State<HonorsScreen> createState() => _HonorsScreenState();
}

class _HonorsScreenState extends State<HonorsScreen> {
  static const List<_HonorCategory> _categories = [
    _HonorCategory(code: 'LIFE', label: '평생회원', icon: Icons.workspace_premium),
    _HonorCategory(code: 'MJF', label: '멜빈존스펠로우', icon: Icons.military_tech),
    _HonorCategory(code: 'HALL', label: '회관운영기금', icon: Icons.account_balance),
    _HonorCategory(code: 'SCHOLAR', label: '장학기금', icon: Icons.school),
    _HonorCategory(code: 'WORLD', label: '세계대회기금', icon: Icons.public),
    _HonorCategory(
      code: 'INTL',
      label: '국제대회',
      icon: Icons.flight_takeoff,
      isConvention: true,
    ),
    _HonorCategory(
      code: 'OSEAL',
      label: '동양·동남아 대회',
      icon: Icons.travel_explore,
      isConvention: true,
    ),
  ];

  int _selectedIndex = 0;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  final Map<String, Future<HonorDonorResponse>> _donorFutures = {};
  final Map<String, Future<List<ConventionSummary>>> _conventionFutures = {};

  _HonorCategory get _currentCategory => _categories[_selectedIndex];

  @override
  void initState() {
    super.initState();
    _ensureLoaded(_currentCategory);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _ensureLoaded(_HonorCategory category, {bool forceRefresh = false}) {
    if (category.isConvention) {
      if (forceRefresh || !_conventionFutures.containsKey(category.code)) {
        _conventionFutures[category.code] =
            ApiService().fetchConventions(category.code);
      }
    } else {
      if (forceRefresh || !_donorFutures.containsKey(category.code)) {
        _donorFutures[category.code] =
            ApiService().fetchHonorDonors(category.code);
      }
    }
  }

  void _selectCategory(int index) {
    if (_selectedIndex == index) return;
    _searchController.clear();
    setState(() {
      _selectedIndex = index;
      _searchQuery = '';
      _ensureLoaded(_categories[index]);
    });
  }

  void _reloadCurrent() {
    setState(() {
      _ensureLoaded(_currentCategory, forceRefresh: true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final category = _currentCategory;

    return Column(
      children: [
        // 7-Section Category Tabs + Search Bar
        Container(
          color: Colors.white,
          padding: const EdgeInsets.only(top: 10, bottom: 10),
          child: Column(
            children: [
              SizedBox(
                height: 40,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  itemCount: _categories.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final item = _categories[index];
                    final isSelected = index == _selectedIndex;
                    return ChoiceChip(
                      selected: isSelected,
                      showCheckmark: false,
                      avatar: Icon(
                        item.icon,
                        size: 16,
                        color: isSelected ? Colors.white : AppTheme.primaryBlue,
                      ),
                      label: Text(
                        item.label,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight:
                              isSelected ? FontWeight.bold : FontWeight.w500,
                          color: isSelected
                              ? Colors.white
                              : const Color(0xFF1E293B),
                        ),
                      ),
                      selectedColor: AppTheme.primaryBlue,
                      backgroundColor: const Color(0xFFF1F5F9),
                      side: BorderSide(
                        color: isSelected
                            ? AppTheme.primaryBlue
                            : const Color(0xFFE2E8F0),
                      ),
                      onSelected: (_) => _selectCategory(index),
                    );
                  },
                ),
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  controller: _searchController,
                  onChanged: (val) => setState(() => _searchQuery = val),
                  decoration: InputDecoration(
                    hintText: category.isConvention
                        ? '회차, 대회명, 연도, 개최지 검색...'
                        : '클럽명, 회원명, 비고 검색...',
                    prefixIcon:
                        const Icon(Icons.search, color: AppTheme.primaryBlue),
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
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1, color: Color(0xFFE2E8F0)),

        // Active Tab Body
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async => _reloadCurrent(),
            child: category.isConvention
                ? _buildConventionBody(category)
                : _buildDonorBody(category),
          ),
        ),
      ],
    );
  }

  Widget _buildDonorBody(_HonorCategory category) {
    final future = _donorFutures[category.code]!;
    return FutureBuilder<HonorDonorResponse>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return _buildErrorState(snapshot.error);
        }

        final data = snapshot.data!;
        final filteredClubs = _filterClubs(data.clubs);

        if (data.clubs.isEmpty) {
          return _buildEmptyState(
            category.icon,
            '등록된 ${category.label} 명단이 없습니다.',
          );
        }

        if (filteredClubs.isEmpty) {
          return _buildEmptyState(
            Icons.search_off,
            '검색 결과가 없습니다.',
          );
        }

        final isSearching = _searchQuery.trim().isNotEmpty;

        return ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          itemCount: filteredClubs.length + 1,
          itemBuilder: (context, index) {
            if (index == 0) {
              return _buildDonorSummaryCard(data);
            }
            final clubGroup = filteredClubs[index - 1];
            return _buildClubDonorCard(
              clubGroup,
              hasAmount: data.hasAmount,
              currency: data.currency,
              initiallyExpanded: isSearching || filteredClubs.length <= 3,
            );
          },
        );
      },
    );
  }

  List<HonorClubGroup> _filterClubs(List<HonorClubGroup> clubs) {
    final q = _searchQuery.trim().toLowerCase();
    if (q.isEmpty) return clubs;

    final List<HonorClubGroup> result = [];
    for (final club in clubs) {
      if (club.clubName.toLowerCase().contains(q)) {
        result.add(club);
        continue;
      }
      final matchedMembers = club.members.where((m) {
        return m.memberName.toLowerCase().contains(q) ||
            m.memo.toLowerCase().contains(q);
      }).toList();
      if (matchedMembers.isNotEmpty) {
        final subAmount =
            matchedMembers.fold<int>(0, (sum, m) => sum + m.amount);
        result.add(
          HonorClubGroup(
            clubName: club.clubName,
            memberCount: matchedMembers.length,
            totalAmount: subAmount,
            members: matchedMembers,
          ),
        );
      }
    }
    return result;
  }

  Widget _buildDonorSummaryCard(HonorDonorResponse data) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.primaryBlue, AppTheme.secondaryNavy],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            data.title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _buildSummaryMetric(
                  label: '참여 클럽',
                  value: '${formatWithCommas(data.totalClubs)}개',
                ),
              ),
              Expanded(
                child: _buildSummaryMetric(
                  label: '총 인원',
                  value: '${formatWithCommas(data.totalMembers)}명',
                ),
              ),
              if (data.hasAmount)
                Expanded(
                  flex: 2,
                  child: _buildSummaryMetric(
                    label: data.currency.toUpperCase() == 'USD'
                        ? '총 기부액 (USD)'
                        : '총 기탁액',
                    value: formatHonorAmount(data.totalAmount, data.currency),
                    highlight: true,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryMetric({
    required String label,
    required String value,
    bool highlight = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 11),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: highlight ? AppTheme.accentGold : Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildClubDonorCard(
    HonorClubGroup clubGroup, {
    required bool hasAmount,
    required String currency,
    required bool initiallyExpanded,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      clipBehavior: Clip.antiAlias,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          key: PageStorageKey('${_currentCategory.code}_${clubGroup.clubName}_$_searchQuery'),
          initiallyExpanded: initiallyExpanded,
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          leading: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppTheme.primaryBlue.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.shield_outlined,
              size: 20,
              color: AppTheme.primaryBlue,
            ),
          ),
          title: Text(
            clubGroup.clubName,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: AppTheme.primaryBlue,
            ),
          ),
          subtitle: Text(
            hasAmount
                ? '${clubGroup.memberCount}명 · 소계 ${formatHonorAmount(clubGroup.totalAmount, currency)}'
                : '${clubGroup.memberCount}명',
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF475569),
            ),
          ),
          children: [
            const Divider(height: 1, color: Color(0xFFE2E8F0)),
            ...clubGroup.members.asMap().entries.map((entry) {
              final idx = entry.key;
              final member = entry.value;
              return Container(
                padding: const EdgeInsets.symmetric(vertical: 9),
                decoration: BoxDecoration(
                  border: idx == clubGroup.members.length - 1
                      ? null
                      : const Border(
                          bottom: BorderSide(color: Color(0xFFF1F5F9)),
                        ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            member.memberName,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          if (member.memo.trim().isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Text(
                                member.memo.trim(),
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (hasAmount)
                      Text(
                        formatHonorAmount(member.amount, member.currency),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.secondaryNavy,
                        ),
                      ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildConventionBody(_HonorCategory category) {
    final future = _conventionFutures[category.code]!;
    return FutureBuilder<List<ConventionSummary>>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return _buildErrorState(snapshot.error);
        }

        final allItems = snapshot.data ?? const [];
        final q = _searchQuery.trim().toLowerCase();
        final items = q.isEmpty
            ? allItems
            : allItems.where((c) {
                return c.roundTitle.toLowerCase().contains(q) ||
                    c.roundNo.toString().contains(q) ||
                    (c.eventYear?.toLowerCase().contains(q) ?? false) ||
                    (c.location?.toLowerCase().contains(q) ?? false);
              }).toList();

        if (allItems.isEmpty) {
          return _buildEmptyState(
            category.icon,
            '등록된 ${category.label} 기록이 없습니다.',
          );
        }

        if (items.isEmpty) {
          return _buildEmptyState(Icons.search_off, '검색 결과가 없습니다.');
        }

        return ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          itemCount: items.length,
          itemBuilder: (context, index) => _buildConventionCard(items[index]),
        );
      },
    );
  }

  Widget _buildConventionCard(ConventionSummary item) {
    final thumbUrl = item.thumbnailUrl != null
        ? ApiService().getFullUrl(item.thumbnailUrl!)
        : null;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ConventionDetailScreen(convention: item),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Thumbnail or icon placeholder
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: thumbUrl != null
                    ? Image.network(
                        thumbUrl,
                        width: 84,
                        height: 84,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => _buildConventionThumbFallback(item),
                      )
                    : _buildConventionThumbFallback(item),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (item.roundNo > 0)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryBlue.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              '제${item.roundNo}차',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.primaryBlue,
                              ),
                            ),
                          ),
                        if (item.eventYear != null &&
                            item.eventYear!.trim().isNotEmpty) ...[
                          const SizedBox(width: 6),
                          Text(
                            item.eventYear!.trim(),
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.roundTitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    if (item.location != null &&
                        item.location!.trim().isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.place_outlined,
                            size: 14,
                            color: Color(0xFF64748B),
                          ),
                          const SizedBox(width: 3),
                          Expanded(
                            child: Text(
                              item.location!.trim(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 12,
                      runSpacing: 4,
                      children: [
                        _buildCountChip(
                          Icons.people_outline,
                          '참가자 ${item.memberCount}명',
                        ),
                        _buildCountChip(
                          Icons.photo_outlined,
                          '사진 ${item.photoCount}장',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              const Padding(
                padding: EdgeInsets.only(top: 28),
                child: Icon(
                  Icons.chevron_right,
                  color: Color(0xFF94A3B8),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildConventionThumbFallback(ConventionSummary item) {
    return Container(
      width: 84,
      height: 84,
      color: AppTheme.primaryBlue.withValues(alpha: 0.08),
      child: Icon(
        item.convType.toUpperCase() == 'INTL'
            ? Icons.public
            : Icons.travel_explore,
        size: 36,
        color: AppTheme.primaryBlue,
      ),
    );
  }

  Widget _buildCountChip(IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AppTheme.secondaryNavy),
        const SizedBox(width: 3),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: AppTheme.secondaryNavy,
          ),
        ),
      ],
    );
  }

  Widget _buildErrorState(Object? error) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Container(
        height: MediaQuery.of(context).size.height * 0.5,
        alignment: Alignment.center,
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.cloud_off, size: 64, color: Colors.blueGrey),
            const SizedBox(height: 16),
            Text(
              '$error',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.redAccent, fontSize: 14),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _reloadCurrent,
              icon: const Icon(Icons.refresh),
              label: const Text('다시 시도'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryBlue,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(IconData icon, String message) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Container(
        height: MediaQuery.of(context).size.height * 0.5,
        alignment: Alignment.center,
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 60, color: Colors.grey.shade400),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}
