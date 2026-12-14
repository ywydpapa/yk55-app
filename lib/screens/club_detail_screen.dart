import 'package:flutter/material.dart';
import '../models/club.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/logo_watermark_background.dart';

class ClubDetailScreen extends StatefulWidget {
  final Club clubSummary;
  final Future<ClubDetailBundle> Function(int clubNo)? detailLoader;

  const ClubDetailScreen({
    super.key,
    required this.clubSummary,
    this.detailLoader,
  });

  @override
  State<ClubDetailScreen> createState() => _ClubDetailScreenState();
}

class _ClubDetailScreenState extends State<ClubDetailScreen> {
  late Future<ClubDetailBundle> _detailFuture;
  final TextEditingController _memberSearchController = TextEditingController();
  String _memberSearchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  @override
  void dispose() {
    _memberSearchController.dispose();
    super.dispose();
  }

  void _loadDetail() {
    final loader = widget.detailLoader ?? ApiService().fetchClubDetail;
    setState(() {
      _detailFuture = loader(widget.clubSummary.clubNo);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.clubSummary.clubName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: LogoWatermarkBackground(
        child: FutureBuilder<ClubDetailBundle>(
          future: _detailFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return Center(
                child: Padding(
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
                        onPressed: _loadDetail,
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

            final bundle = snapshot.data!;
            return DefaultTabController(
              length: 4,
              child: Column(
                children: [
                  _buildHeaderBanner(bundle.club),
                  Container(
                    color: Colors.white,
                    child: TabBar(
                      isScrollable: false,
                      labelColor: AppTheme.primaryBlue,
                      unselectedLabelColor: const Color(0xFF64748B),
                      indicatorColor: AppTheme.accentGold,
                      indicatorWeight: 3,
                      labelStyle: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                      ),
                      unselectedLabelStyle: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                      ),
                      tabs: [
                        const Tab(text: '개요·집행부'),
                        Tab(text: '회원(${bundle.members.length})'),
                        Tab(text: '봉사(${bundle.services.length})'),
                        Tab(text: '연혁(${bundle.histories.length})'),
                      ],
                    ),
                  ),
                  const Divider(height: 1, color: Color(0xFFE2E8F0)),
                  Expanded(
                    child: TabBarView(
                      children: [
                        _buildOverviewTab(bundle),
                        _buildMembersTab(bundle.members),
                        _buildServicesTab(bundle.services),
                        _buildHistoriesTab(bundle.histories),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeaderBanner(Club club) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppTheme.primaryBlue, AppTheme.secondaryNavy],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: AppTheme.accentGold.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppTheme.accentGold.withValues(alpha: 0.7),
                  ),
                ),
                child: Text(
                  '클럽 No. ${club.displayNumber}',
                  style: const TextStyle(
                    color: AppTheme.accentGold,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '활동회원 ${club.memberCount}명',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (club.clubEstdate != null)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '창립 ${club.clubEstdate}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            club.clubName,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (club.clubNameEng != null || club.clubNameCn != null) ...[
            const SizedBox(height: 3),
            Text(
              [club.clubNameEng, club.clubNameCn]
                  .whereType<String>()
                  .join(' · '),
              style: const TextStyle(color: Colors.white70, fontSize: 12.5),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildOverviewTab(ClubDetailBundle bundle) {
    final club = bundle.club;
    final exec = bundle.executive55;

    return RefreshIndicator(
      onRefresh: () async => _loadDetail(),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
        children: [
          // 1. 55주년(또는 최신) 집행부
          _buildSectionTitle(
            exec != null
                ? '${exec.periodTitle} 집행부${exec.isExact55 ? '' : ' (최신 기준)'}'
                : '55주년 집행부',
            Icons.workspace_premium,
          ),
          const SizedBox(height: 8),
          if (exec == null || (exec.officers.isEmpty && exec.slogan == null))
            const Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  '등록된 55주년 집행부 정보가 없습니다.',
                  style: TextStyle(color: Colors.grey, fontSize: 13.5),
                ),
              ),
            )
          else
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (exec.slogan != null) ...[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryBlue.withValues(alpha: 0.07),
                          borderRadius: BorderRadius.circular(10),
                          border: const Border(
                            left: BorderSide(
                              color: AppTheme.accentGold,
                              width: 4,
                            ),
                          ),
                        ),
                        child: Text(
                          '“${exec.slogan}”',
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryBlue,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    if (exec.officers.isNotEmpty)
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: exec.officers
                            .map((officer) => _buildOfficerChip(officer))
                            .toList(),
                      ),
                  ],
                ),
              ),
            ),

          const SizedBox(height: 18),

          // 2. 클럽 기본 정보
          _buildSectionTitle('클럽 기본 정보', Icons.info_outline),
          const SizedBox(height: 8),
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  _infoRow('창립일', club.clubEstdate ?? '-'),
                  _infoRow('스폰서 클럽', club.sponsorClubName ?? '-'),
                  _infoRow('주소', club.clubAddr ?? '-'),
                  _infoRow('전화', club.clubTel ?? '-'),
                  if (club.clubFax != null) _infoRow('팩스', club.clubFax!),
                  if (club.clubEmail != null)
                    _infoRow('이메일', club.clubEmail!),
                  if (club.clubSNS != null) _infoRow('SNS/웹', club.clubSNS!),
                ],
              ),
            ),
          ),

          // 3. 주요 지구임원
          if (bundle.districtOfficers.isNotEmpty) ...[
            const SizedBox(height: 18),
            _buildSectionTitle(
              '주요 지구임원 (${bundle.districtOfficers.length}건)',
              Icons.military_tech,
            ),
            const SizedBox(height: 8),
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  children: bundle.districtOfficers.map((d) {
                    return ListTile(
                      dense: true,
                      leading: _buildMemberAvatar(
                        photoUrl: d.photoUrl,
                        radius: 18,
                      ),
                      title: Text(
                        d.memberName,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Text(
                        d.periodTitle,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppTheme.primaryBlue,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryBlue.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          d.rankTitle,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.secondaryNavy,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ],

          // 4. 역대 회장단 및 집행부
          if (bundle.staffHistory.isNotEmpty) ...[
            const SizedBox(height: 18),
            _buildSectionTitle(
              '역대 클럽 임원진 (${bundle.staffHistory.length}개 회기)',
              Icons.history_edu,
            ),
            const SizedBox(height: 8),
            ...bundle.staffHistory.map(_buildStaffHistoryCard),
          ],
        ],
      ),
    );
  }

  Widget _buildOfficerChip(ClubOfficer officer) {
    return Container(
      width: 148,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          _buildMemberAvatar(
            photoUrl: officer.photoUrl,
            radius: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  officer.role,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryBlue,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  officer.memberName,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F172A),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStaffHistoryCard(ClubStaffHistoryItem item) {
    final rolePairs = <MapEntry<String, String?>>[
      MapEntry('회장', item.chairmanName),
      MapEntry('1부회장', item.vice1stName),
      MapEntry('2부회장', item.vice2ndName),
      MapEntry('3부회장', item.vice3rdName),
      MapEntry('총무', item.secretaryName),
      MapEntry('재무', item.treasureName),
      MapEntry('L.T', item.lionsteamerName),
      MapEntry('T.T', item.tailtName),
    ].where((e) => e.value != null && e.value!.trim().isNotEmpty).toList();

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryBlue,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    item.periodTitle,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (item.slogan != null) ...[
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      item.slogan!,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF475569),
                        fontStyle: FontStyle.italic,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ],
            ),
            if (rolePairs.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 10,
                runSpacing: 4,
                children: rolePairs
                    .map(
                      (e) => Text(
                        '${e.key}: ${e.value}',
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMembersTab(List<ClubMember> members) {
    final query = _memberSearchQuery.trim().toLowerCase();
    final filtered = query.isEmpty
        ? members
        : members.where((m) {
            return m.memberName.toLowerCase().contains(query) ||
                (m.memberNameEng?.toLowerCase().contains(query) ?? false) ||
                (m.role55?.toLowerCase().contains(query) ?? false);
          }).toList();

    return Column(
      children: [
        Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          child: TextField(
            controller: _memberSearchController,
            onChanged: (val) => setState(() => _memberSearchQuery = val),
            decoration: InputDecoration(
              hintText: '회원 성명, 영문명, 55회기 직책 검색...',
              prefixIcon: const Icon(Icons.search, color: AppTheme.primaryBlue),
              suffixIcon: _memberSearchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, size: 20),
                      onPressed: () {
                        _memberSearchController.clear();
                        setState(() => _memberSearchQuery = '');
                      },
                    )
                  : null,
              filled: true,
              fillColor: const Color(0xFFF1F5F9),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(22),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async => _loadDetail(),
            child: filtered.isEmpty
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: const [
                      SizedBox(height: 80),
                      Center(
                        child: Text(
                          '표시할 회원이 없습니다.',
                          style: TextStyle(color: Colors.grey, fontSize: 14),
                        ),
                      ),
                    ],
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
                    itemCount: filtered.length + 1,
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8, left: 4),
                          child: Text(
                            '활동 회원 ${filtered.length}명',
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.secondaryNavy,
                            ),
                          ),
                        );
                      }
                      final m = filtered[index - 1];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: _buildMemberAvatar(
                            photoUrl: m.photoUrl,
                            radius: 20,
                          ),
                          title: Row(
                            children: [
                              Flexible(
                                child: Text(
                                  m.memberName,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (m.role55 != null) ...[
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppTheme.accentGold
                                        .withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: AppTheme.accentGold,
                                    ),
                                  ),
                                  child: Text(
                                    m.role55!,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.primaryBlue,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          subtitle: Text(
                            [
                              if (m.memberNameEng != null) m.memberNameEng!,
                              if (m.memberEntdate != null)
                                '입회일 ${m.memberEntdate}',
                            ].join(' · '),
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildServicesTab(List<ClubServiceItem> services) {
    final totalCost = services.fold<int>(0, (sum, s) => sum + s.eventCost);
    return RefreshIndicator(
      onRefresh: () async => _loadDetail(),
      child: services.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: const [
                SizedBox(height: 80),
                Center(
                  child: Text(
                    '등록된 클럽 봉사 실적이 없습니다.',
                    style: TextStyle(color: Colors.grey, fontSize: 14),
                  ),
                ),
              ],
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              itemCount: services.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryBlue.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '총 봉사 ${services.length}건',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryBlue,
                            fontSize: 13.5,
                          ),
                        ),
                        if (totalCost > 0)
                          Text(
                            '총액 ${formatClubKrw(totalCost)}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppTheme.secondaryNavy,
                              fontSize: 13.5,
                            ),
                          ),
                      ],
                    ),
                  );
                }

                final sv = services[index - 1];
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            if (sv.periodTitle != null)
                              Container(
                                margin: const EdgeInsets.only(right: 6),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppTheme.primaryBlue
                                      .withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  sv.periodTitle!,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.primaryBlue,
                                  ),
                                ),
                              ),
                            Expanded(
                              child: Text(
                                sv.eventFrom ?? '',
                                textAlign: TextAlign.right,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          sv.eventTitle,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            if (sv.locationName != null) ...[
                              const Icon(
                                Icons.place,
                                size: 14,
                                color: Color(0xFF64748B),
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  sv.locationName!,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    color: Color(0xFF64748B),
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ] else
                              const Spacer(),
                            if (sv.eventCost > 0)
                              Text(
                                formatClubKrw(sv.eventCost),
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.primaryBlue,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  Widget _buildHistoriesTab(List<ClubHistoryItem> histories) {
    return RefreshIndicator(
      onRefresh: () async => _loadDetail(),
      child: histories.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: const [
                SizedBox(height: 80),
                Center(
                  child: Column(
                    children: [
                      Icon(Icons.history_edu, size: 48, color: Colors.grey),
                      SizedBox(height: 10),
                      Text(
                        '등록된 클럽 주요 연혁이 없습니다.',
                        style: TextStyle(color: Colors.grey, fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ],
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              itemCount: histories.length,
              itemBuilder: (context, index) {
                final h = histories[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.primaryBlue
                                    .withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                h.category,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.primaryBlue,
                                ),
                              ),
                            ),
                            if (h.historyDate != null)
                              Text(
                                h.historyDate!,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.secondaryNavy,
                                ),
                              ),
                            if (h.periodTitle != null)
                              Text(
                                '(${h.periodTitle})',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          h.title,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                        if (h.content != null) ...[
                          const SizedBox(height: 6),
                          Text(
                            h.content!,
                            style: const TextStyle(
                              fontSize: 13.5,
                              height: 1.55,
                              color: Color(0xFF334155),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  Widget _buildMemberAvatar({String? photoUrl, double radius = 20}) {
    if (photoUrl == null || photoUrl.trim().isEmpty) {
      return CircleAvatar(
        radius: radius,
        backgroundColor: AppTheme.primaryBlue.withValues(alpha: 0.1),
        child: Icon(
          Icons.person,
          size: radius * 1.1,
          color: AppTheme.primaryBlue,
        ),
      );
    }
    final fullUrl = ApiService().getFullUrl(photoUrl);
    return CircleAvatar(
      radius: radius,
      backgroundColor: AppTheme.primaryBlue.withValues(alpha: 0.1),
      child: ClipOval(
        child: Image.network(
          fullUrl,
          width: radius * 2,
          height: radius * 2,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => Icon(
            Icons.person,
            size: radius * 1.1,
            color: AppTheme.primaryBlue,
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppTheme.primaryBlue),
        const SizedBox(width: 6),
        Text(
          title,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: AppTheme.primaryBlue,
          ),
        ),
      ],
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 82,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.bold,
                color: Color(0xFF64748B),
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13.5,
                color: Color(0xFF0F172A),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
