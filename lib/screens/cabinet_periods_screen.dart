import 'package:flutter/material.dart';
import '../models/cabinet_member.dart';
import '../models/period.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import 'cabinet_members_screen.dart';

enum PeriodStaffScope {
  cabinet,
  districtOfficers,
  serviceOverview,
}

class CabinetPeriodsScreen extends StatefulWidget {
  final PeriodStaffScope scope;

  const CabinetPeriodsScreen({
    super.key,
    this.scope = PeriodStaffScope.cabinet,
  });

  @override
  State<CabinetPeriodsScreen> createState() => _CabinetPeriodsScreenState();
}

class _CabinetPeriodsScreenState extends State<CabinetPeriodsScreen> {
  late Future<List<Period>> _periodsFuture;
  String _searchQuery = '';
  final Map<int, CabinetMember?> _governorCache = {};
  final Set<int> _loadingGovernors = {};

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    setState(() {
      _governorCache.clear();
      _loadingGovernors.clear();
      _periodsFuture = ApiService().fetchPeriods();
    });
  }

  void _ensureGovernorLoaded(Period period) {
    if (period.hasGovernorField ||
        (period.governorName != null && period.governorName!.isNotEmpty)) {
      return;
    }
    if (_governorCache.containsKey(period.periodNo) ||
        _loadingGovernors.contains(period.periodNo)) {
      return;
    }

    _loadingGovernors.add(period.periodNo);
    ApiService().fetchCabinetMembers(period.periodNo).then((members) {
      CabinetMember? governor;
      for (final member in members) {
        if (member.rankNo == 1 || member.rankTitle == '지구총재') {
          governor = member;
          break;
        }
      }
      if (!mounted) return;
      setState(() {
        _governorCache[period.periodNo] = governor;
        _loadingGovernors.remove(period.periodNo);
      });
    }).catchError((_) {
      if (!mounted) return;
      setState(() {
        _governorCache[period.periodNo] = null;
        _loadingGovernors.remove(period.periodNo);
      });
    });
  }

  String? _resolveGovernorName(Period period) {
    if (period.governorName != null && period.governorName!.isNotEmpty) {
      return period.governorName;
    }
    final cached = _governorCache[period.periodNo];
    if (cached != null && cached.memberName.trim().isNotEmpty) {
      return cached.memberName.trim();
    }
    return null;
  }

  String? _resolveGovernorClub(Period period) {
    if (period.governorClub != null && period.governorClub!.isNotEmpty) {
      return period.governorClub;
    }
    final cached = _governorCache[period.periodNo];
    if (cached != null &&
        cached.clubName.trim().isNotEmpty &&
        cached.clubName != '소속 없음') {
      return cached.clubName.trim();
    }
    return null;
  }

  List<Period> _filterPeriods(List<Period> list) {
    if (_searchQuery.trim().isEmpty) return list;
    final q = _searchQuery.toLowerCase().trim();
    return list.where((p) {
      final govName = _resolveGovernorName(p)?.toLowerCase() ?? '';
      final govSlogan = p.governorSlogan?.toLowerCase() ?? '';
      return p.periodNo.toString().contains(q) ||
          p.displayTitle.toLowerCase().contains(q) ||
          p.yearRangeSingleLine.contains(q) ||
          govName.contains(q) ||
          govSlogan.contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Header Search
        Container(
          color: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: TextField(
            onChanged: (val) => setState(() => _searchQuery = val),
            decoration: InputDecoration(
              hintText: '회기, 연도, 총재이름, 표어 검색...',
              prefixIcon: const Icon(Icons.search, color: AppTheme.primaryBlue),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, size: 20),
                      onPressed: () => setState(() => _searchQuery = ''),
                    )
                  : null,
              filled: true,
              fillColor: const Color(0xFFF1F5F9),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(24),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),

        // Single-column List
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async => _loadData(),
            child: FutureBuilder<List<Period>>(
              future: _periodsFuture,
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
                          const Icon(Icons.cloud_off, size: 64, color: Colors.blueGrey),
                          const SizedBox(height: 16),
                          Text(
                            '${snapshot.error}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.redAccent, fontSize: 14),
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

                final periods = _filterPeriods(snapshot.data ?? []);

                if (periods.isEmpty) {
                  return const Center(
                    child: Text('해당하는 회기 정보가 없습니다.', style: TextStyle(color: Colors.grey)),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  itemCount: periods.length,
                  itemBuilder: (context, index) {
                    final p = periods[index];
                    _ensureGovernorLoaded(p);

                    final govName = _resolveGovernorName(p);
                    final govClub = _resolveGovernorClub(p);
                    final govSlogan = p.governorSlogan;
                    final isLoadingGovernor = _loadingGovernors.contains(p.periodNo);

                    final isNavigable =
                        widget.scope != PeriodStaffScope.serviceOverview;

                    return Card(
                      elevation: 2,
                      margin: const EdgeInsets.only(bottom: 12),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: isNavigable
                            ? () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => CabinetMembersScreen(
                                      period: p,
                                      scope: widget.scope,
                                    ),
                                  ),
                                );
                              }
                            : null,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Top Row: Period badge + Date range + Chevron
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppTheme.primaryBlue.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      p.displayTitle,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                        color: AppTheme.primaryBlue,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  const Icon(
                                    Icons.calendar_today,
                                    size: 13,
                                    color: Color(0xFF64748B),
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text(
                                      p.yearRangeSingleLine,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: Color(0xFF64748B),
                                        fontWeight: FontWeight.w500,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  if (isNavigable)
                                    const Icon(
                                      Icons.chevron_right,
                                      color: Colors.grey,
                                    ),
                                ],
                              ),
                              const SizedBox(height: 12),

                              // Governor Name Row
                              Row(
                                children: [
                                  const Icon(
                                    Icons.person,
                                    size: 18,
                                    color: AppTheme.primaryBlue,
                                  ),
                                  const SizedBox(width: 6),
                                  const Text(
                                    '총재',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF64748B),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      govName != null
                                          ? (govClub != null ? '$govName ($govClub)' : govName)
                                          : (isLoadingGovernor
                                              ? '불러오는 중...'
                                              : '총재 정보 없음'),
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: govName != null
                                            ? FontWeight.bold
                                            : FontWeight.normal,
                                        color: govName != null
                                            ? const Color(0xFF0F172A)
                                            : Colors.grey,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),

                              // Governor Slogan Box
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: AppTheme.accentGold.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(10),
                                  border: const Border(
                                    left: BorderSide(
                                      color: AppTheme.accentGold,
                                      width: 3,
                                    ),
                                  ),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Icon(
                                      Icons.format_quote,
                                      size: 16,
                                      color: AppTheme.accentGold,
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        govSlogan != null && govSlogan.isNotEmpty
                                            ? govSlogan
                                            : '총재표어 미등록',
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: govSlogan != null && govSlogan.isNotEmpty
                                              ? FontWeight.w600
                                              : FontWeight.normal,
                                          color: govSlogan != null && govSlogan.isNotEmpty
                                              ? AppTheme.secondaryNavy
                                              : const Color(0xFF94A3B8),
                                          height: 1.4,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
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
}
