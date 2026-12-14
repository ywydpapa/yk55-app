import 'package:flutter/material.dart';
import '../models/club.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import 'club_detail_screen.dart';

enum ClubSortMode { number, founded, members }

class ClubsListScreen extends StatefulWidget {
  final Future<List<Club>> Function()? clubsLoader;
  final Future<ClubDetailBundle> Function(int clubNo)? detailLoader;

  const ClubsListScreen({
    super.key,
    this.clubsLoader,
    this.detailLoader,
  });

  @override
  State<ClubsListScreen> createState() => _ClubsListScreenState();
}

class _ClubsListScreenState extends State<ClubsListScreen> {
  late Future<List<Club>> _clubsFuture;
  String _searchQuery = '';
  ClubSortMode _sortMode = ClubSortMode.number;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    final loader = widget.clubsLoader ?? ApiService().fetchClubs;
    setState(() {
      _clubsFuture = loader();
    });
  }

  List<Club> _filterAndSortClubs(List<Club> list) {
    final activeClubs = list.where((c) => c.clubNo > 0);
    final filtered = _searchQuery.trim().isEmpty
        ? activeClubs.toList()
        : activeClubs.where((c) {
            final q = _searchQuery.toLowerCase().trim();
            return c.clubName.toLowerCase().contains(q) ||
                (c.clubNameEng?.toLowerCase().contains(q) ?? false) ||
                c.displayNumber.toString().contains(q) ||
                (c.clubEstdate?.contains(q) ?? false) ||
                (c.clubAddr?.toLowerCase().contains(q) ?? false);
          }).toList();

    switch (_sortMode) {
      case ClubSortMode.number:
        filtered.sort((a, b) {
          final numCmp = a.displayNumber.compareTo(b.displayNumber);
          return numCmp != 0 ? numCmp : a.clubNo.compareTo(b.clubNo);
        });
      case ClubSortMode.founded:
        filtered.sort((a, b) {
          final da = a.clubEstdate ?? '9999-99-99';
          final db = b.clubEstdate ?? '9999-99-99';
          final cmp = da.compareTo(db);
          return cmp != 0 ? cmp : a.displayNumber.compareTo(b.displayNumber);
        });
      case ClubSortMode.members:
        filtered.sort((a, b) {
          final cmp = b.memberCount.compareTo(a.memberCount);
          return cmp != 0 ? cmp : a.displayNumber.compareTo(b.displayNumber);
        });
    }
    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Search & Sort Header
        Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
          child: Column(
            children: [
              TextField(
                onChanged: (val) => setState(() => _searchQuery = val),
                decoration: InputDecoration(
                  hintText: '클럽명, 영문명, 창립일, 주소 검색...',
                  prefixIcon:
                      const Icon(Icons.search, color: AppTheme.primaryBlue),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, size: 20),
                          onPressed: () => setState(() => _searchQuery = ''),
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
              const SizedBox(height: 8),
              Row(
                children: [
                  _buildSortChip('클럽번호순', ClubSortMode.number),
                  const SizedBox(width: 6),
                  _buildSortChip('창립일순', ClubSortMode.founded),
                  const SizedBox(width: 6),
                  _buildSortChip('회원수순', ClubSortMode.members),
                ],
              ),
            ],
          ),
        ),

        // Clubs List
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async => _loadData(),
            child: FutureBuilder<List<Club>>(
              future: _clubsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Container(
                      height: MediaQuery.of(context).size.height * 0.5,
                      alignment: Alignment.center,
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.cloud_off,
                            size: 64,
                            color: Colors.blueGrey,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            '${snapshot.error}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.redAccent,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: _loadData,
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

                final clubs = _filterAndSortClubs(snapshot.data ?? []);
                final totalMembers =
                    clubs.fold<int>(0, (sum, c) => sum + c.memberCount);

                if (clubs.isEmpty) {
                  return SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Container(
                      height: MediaQuery.of(context).size.height * 0.5,
                      alignment: Alignment.center,
                      child: const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.location_city_outlined,
                            size: 64,
                            color: Colors.grey,
                          ),
                          SizedBox(height: 12),
                          Text(
                            '등록된 클럽 정보가 없습니다.',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                  itemCount: clubs.length + 1,
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10, left: 4),
                        child: Text(
                          '총 ${clubs.length}개 클럽 · 활동회원 ${_formatCount(totalMembers)}명',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.secondaryNavy,
                          ),
                        ),
                      );
                    }

                    final club = clubs[index - 1];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => ClubDetailScreen(
                                clubSummary: club,
                                detailLoader: widget.detailLoader,
                              ),
                            ),
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              // Club Number Badge
                              Container(
                                width: 44,
                                height: 44,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: AppTheme.primaryBlue
                                      .withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '${club.displayNumber}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                    color: AppTheme.primaryBlue,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),

                              // Club Info
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      club.clubName,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF0F172A),
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    if (club.clubNameEng != null) ...[
                                      const SizedBox(height: 2),
                                      Text(
                                        club.clubNameEng!,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Color(0xFF64748B),
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                    if (club.clubEstdate != null) ...[
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.calendar_today,
                                            size: 12,
                                            color: AppTheme.accentGold,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            '창립일 ${club.clubEstdate}',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: Color(0xFF64748B),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ],
                                ),
                              ),

                              // Active Member Count
                              if (club.memberCount > 0)
                                Container(
                                  margin: const EdgeInsets.only(left: 8),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppTheme.accentGold
                                        .withValues(alpha: 0.16),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Text(
                                    '${club.memberCount}명',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.primaryBlue,
                                    ),
                                  ),
                                ),
                              const SizedBox(width: 4),
                              const Icon(
                                Icons.chevron_right,
                                color: Color(0xFF94A3B8),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSortChip(String label, ClubSortMode mode) {
    final isSelected = _sortMode == mode;
    return ChoiceChip(
      selected: isSelected,
      showCheckmark: false,
      label: Text(
        label,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          color: isSelected ? Colors.white : AppTheme.primaryBlue,
        ),
      ),
      selectedColor: AppTheme.primaryBlue,
      backgroundColor: const Color(0xFFF8FAFC),
      side: BorderSide(
        color: isSelected ? AppTheme.primaryBlue : const Color(0xFFCBD5E1),
      ),
      onSelected: (_) => setState(() => _sortMode = mode),
    );
  }

  String _formatCount(int n) {
    return n.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );
  }
}
