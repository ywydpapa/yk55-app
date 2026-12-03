import 'package:flutter/material.dart';
import '../models/period.dart';
import '../models/cabinet_member.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/logo_watermark_background.dart';
import 'cabinet_periods_screen.dart';

class CabinetMembersScreen extends StatefulWidget {
  final Period period;
  final PeriodStaffScope scope;

  const CabinetMembersScreen({
    super.key,
    required this.period,
    this.scope = PeriodStaffScope.cabinet,
  });

  @override
  State<CabinetMembersScreen> createState() => _CabinetMembersScreenState();
}

class _CabinetMembersScreenState extends State<CabinetMembersScreen> {
  late Future<List<CabinetMember>> _membersFuture;
  bool _isTileView = true;

  bool get _isDistrictOfficers =>
      widget.scope == PeriodStaffScope.districtOfficers;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    setState(() {
      _membersFuture = _isDistrictOfficers
          ? ApiService().fetchDistrictOfficers(widget.period.periodNo)
          : ApiService().fetchCabinetMembers(widget.period.periodNo);
    });
  }

  Map<String, List<CabinetMember>> _groupMembers(List<CabinetMember> members) {
    final map = <String, List<CabinetMember>>{};
    for (var m in members) {
      final group = _isDistrictOfficers
          ? (m.rankTitle.trim().isNotEmpty ? m.rankTitle.trim() : '기타 임원')
          : m.tierGroupName;
      map.putIfAbsent(group, () => []).add(m);
    }
    return map;
  }

  @override
  Widget build(BuildContext context) {
    final titleSuffix = _isDistrictOfficers ? '지구임원' : '지구캐비넷';

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.period.yearSpan} $titleSuffix'),
        actions: [
          IconButton(
            icon: Icon(_isTileView ? Icons.view_list : Icons.grid_view),
            tooltip: _isTileView ? '리스트로 보기' : '카드로 보기',
            onPressed: () {
              setState(() {
                _isTileView = !_isTileView;
              });
            },
          ),
        ],
      ),
      body: LogoWatermarkBackground(
        child: RefreshIndicator(
          onRefresh: () async => _loadData(),
        child: FutureBuilder<List<CabinetMember>>(
          future: _membersFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Container(
                  height: MediaQuery.of(context).size.height * 0.7,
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

            final members = List<CabinetMember>.from(snapshot.data ?? []);
            if (_isDistrictOfficers) {
              members.sort((a, b) {
                final orderCmp =
                    a.districtOfficerOrder.compareTo(b.districtOfficerOrder);
                if (orderCmp != 0) return orderCmp;
                final sortCmp = a.sortNo.compareTo(b.sortNo);
                if (sortCmp != 0) return sortCmp;
                return a.memberName.compareTo(b.memberName);
              });
            } else {
              members.sort((a, b) {
                final tierCmp = a.tierOrder.compareTo(b.tierOrder);
                if (tierCmp != 0) return tierCmp;
                final roleCmp = a.roleOrder.compareTo(b.roleOrder);
                if (roleCmp != 0) return roleCmp;
                final sortCmp = a.sortNo.compareTo(b.sortNo);
                if (sortCmp != 0) return sortCmp;
                return a.memberName.compareTo(b.memberName);
              });
            }

            if (members.isEmpty) {
              return SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Container(
                  height: MediaQuery.of(context).size.height * 0.7,
                  alignment: Alignment.center,
                  child: Text(
                    _isDistrictOfficers
                        ? '${widget.period.yearSpan}에 등록된 지구임원이 없습니다.'
                        : '${widget.period.yearSpan}에 등록된 지구 캐비넷 임원이 없습니다.',
                    style: const TextStyle(color: Colors.grey),
                  ),
                ),
              );
            }

            final content = _isTileView
                ? _buildTileView(members)
                : _buildListView(members);

            final slogan = widget.period.governorSlogan;
            if (slogan == null || slogan.isEmpty) {
              return content;
            }

            return Column(
              children: [
                _buildSloganBanner(slogan),
                Expanded(child: content),
              ],
            );
          },
        ),
        ),
      ),
    );
  }

  Widget _buildSloganBanner(String slogan) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(12),
        border: const Border(
          left: BorderSide(color: AppTheme.accentGold, width: 4),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.format_quote,
            size: 20,
            color: AppTheme.accentGold,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '총재 표어',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  slogan,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryBlue,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTileView(List<CabinetMember> members) {
    final grouped = _groupMembers(members);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: grouped.entries.map((entry) {
          final title = entry.key;
          final groupMembers = entry.value;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Group Title Header
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    Container(
                      width: 4,
                      height: 18,
                      decoration: BoxDecoration(
                        color: AppTheme.primaryBlue,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryBlue,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4),

              // Cards Grid (center horizontally when there is only 1 member)
              if (groupMembers.length == 1)
                LayoutBuilder(
                  builder: (context, constraints) {
                    const crossAxisSpacing = 12.0;
                    const aspectRatio = 0.64;
                    final cardWidth =
                        (constraints.maxWidth - crossAxisSpacing) / 2;
                    final cardHeight = cardWidth / aspectRatio;

                    return Center(
                      child: SizedBox(
                        width: cardWidth,
                        height: cardHeight,
                        child: _buildMemberCard(groupMembers.first),
                      ),
                    );
                  },
                )
              else
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.64,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: groupMembers.length,
                  itemBuilder: (context, index) =>
                      _buildMemberCard(groupMembers[index]),
                ),
              const SizedBox(height: 16),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildMemberCard(CabinetMember mem) {
    final photoUrl =
        mem.photoUrl != null ? ApiService().getFullUrl(mem.photoUrl!) : null;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Photo
          Expanded(
            child: Container(
              color: Colors.blueGrey.shade50,
              child: photoUrl != null
                  ? Image.network(
                      photoUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const Center(
                        child: Icon(Icons.person, size: 56, color: Colors.blueGrey),
                      ),
                    )
                  : const Center(
                      child: Icon(Icons.person, size: 56, color: Colors.blueGrey),
                    ),
            ),
          ),
          // Label Info
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEEF4FF),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    mem.rankTitle,
                    style: const TextStyle(
                      color: Color(0xFF355B91),
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  mem.memberName,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: Color(0xFF1E293B),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 2),
                Text(
                  mem.clubName,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF64748B),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildListView(List<CabinetMember> members) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: members.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final mem = members[index];
        final photoUrl = mem.photoUrl != null
            ? ApiService().getFullUrl(mem.photoUrl!)
            : null;

        return ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          leading: CircleAvatar(
            radius: 24,
            backgroundColor: Colors.blueGrey.shade100,
            backgroundImage: photoUrl != null ? NetworkImage(photoUrl) : null,
            child: photoUrl == null ? const Icon(Icons.person, color: Colors.blueGrey) : null,
          ),
          title: Row(
            children: [
              Flexible(
                child: Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryBlue.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    mem.rankTitle,
                    style: const TextStyle(
                      color: AppTheme.primaryBlue,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  mem.memberName,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          subtitle: Text(
            mem.clubName,
            style: const TextStyle(color: Color(0xFF64748B), fontSize: 13),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        );
      },
    );
  }
}
