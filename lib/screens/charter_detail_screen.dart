import 'package:flutter/material.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import '../models/charter.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/logo_watermark_background.dart';

class _CharterSectionBlock {
  final String title;
  final String bodyHtml;

  const _CharterSectionBlock({
    required this.title,
    required this.bodyHtml,
  });
}

class CharterDetailScreen extends StatefulWidget {
  final CharterDocSummary docSummary;
  final Future<CharterDocDetail> Function(int docNo, {int? versionNo})?
      detailLoader;

  const CharterDetailScreen({
    super.key,
    required this.docSummary,
    this.detailLoader,
  });

  @override
  State<CharterDetailScreen> createState() => _CharterDetailScreenState();
}

class _CharterDetailScreenState extends State<CharterDetailScreen> {
  late Future<CharterDocDetail> _detailFuture;
  final ScrollController _scrollController = ScrollController();
  final Map<int, GlobalKey> _chipKeys = {};
  int? _selectedVersionNo;
  double _fontSize = 15.0;
  int _selectedSectionIndex = -1; // -1 = 전체

  @override
  void initState() {
    super.initState();
    _selectedVersionNo = widget.docSummary.currentVersionNo;
    _loadDetail();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _loadDetail() {
    final loader = widget.detailLoader ?? ApiService().fetchCharterDetail;
    setState(() {
      _detailFuture = loader(
        widget.docSummary.docNo,
        versionNo: _selectedVersionNo,
      );
    });
  }

  void _switchVersion(int versionNo) {
    if (_selectedVersionNo == versionNo) return;
    final loader = widget.detailLoader ?? ApiService().fetchCharterDetail;
    setState(() {
      _selectedVersionNo = versionNo;
      _selectedSectionIndex = -1;
      _detailFuture = loader(
        widget.docSummary.docNo,
        versionNo: versionNo,
      );
    });
  }

  GlobalKey _chipKeyFor(int sectionIndex) =>
      _chipKeys.putIfAbsent(sectionIndex, GlobalKey.new);

  void _scrollChipIntoView(int sectionIndex) {
    final ctx = _chipKeys[sectionIndex]?.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        alignment: 0.5,
      );
    }
  }

  void _selectSection(int nextIndex) {
    setState(() {
      _selectedSectionIndex = nextIndex;
    });
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _scrollChipIntoView(nextIndex);
    });
  }

  List<_CharterSectionBlock> _splitIntoChapterSections(String rawHtml) {
    final dtRegex = RegExp(
      r'<dt[^>]*>(.*?)</dt>\s*<dd[^>]*>(.*?)</dd>',
      caseSensitive: false,
      dotAll: true,
    );
    final matches = dtRegex.allMatches(rawHtml).toList();
    if (matches.isEmpty) {
      return const [];
    }

    final List<_CharterSectionBlock> sections = [];
    for (final m in matches) {
      final rawTitle = (m.group(1) ?? '')
          .replaceAll(RegExp(r'<[^>]+>'), '')
          .replaceAll('&nbsp;', ' ')
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim();
      final bodyHtml = (m.group(2) ?? '').trim();
      if (rawTitle.isNotEmpty || bodyHtml.isNotEmpty) {
        sections.add(_CharterSectionBlock(
          title: rawTitle.isEmpty ? '본문' : rawTitle,
          bodyHtml: bodyHtml,
        ));
      }
    }
    return sections;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.docSummary.docTitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.text_decrease),
            tooltip: '글자 작게',
            onPressed: () {
              if (_fontSize > 12) {
                setState(() => _fontSize -= 1.5);
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.text_increase),
            tooltip: '글자 크게',
            onPressed: () {
              if (_fontSize < 22) {
                setState(() => _fontSize += 1.5);
              }
            },
          ),
        ],
      ),
      body: LogoWatermarkBackground(
        child: RefreshIndicator(
          onRefresh: () async => _loadDetail(),
          child: FutureBuilder<CharterDocDetail>(
            future: _detailFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError) {
                return SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Container(
                    height: MediaQuery.of(context).size.height * 0.6,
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

              final detail = snapshot.data!;
              final active = detail.activeVersion;
              if (active == null || active.contentHtml.trim().isEmpty) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      '아직 등록된 본문이 없습니다.',
                      style: TextStyle(color: Colors.grey, fontSize: 15),
                    ),
                  ),
                );
              }

              final sections = _splitIntoChapterSections(active.contentHtml);
              final activeSectionIndex =
                  (_selectedSectionIndex >= 0 && _selectedSectionIndex < sections.length)
                      ? _selectedSectionIndex
                      : -1;

              final visibleSections = activeSectionIndex == -1
                  ? sections
                  : [sections[activeSectionIndex]];

              return GestureDetector(
                onHorizontalDragEnd: (details) {
                  if (sections.length <= 1 || activeSectionIndex == -1) return;
                  final velocity = details.primaryVelocity ?? 0;
                  if (velocity < -300 && activeSectionIndex < sections.length - 1) {
                    _selectSection(activeSectionIndex + 1);
                  } else if (velocity > 300 && activeSectionIndex > 0) {
                    _selectSection(activeSectionIndex - 1);
                  }
                },
                child: SingleChildScrollView(
                  controller: _scrollController,
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeaderCard(detail, active),
                      if (active.revisionHistoryText != null &&
                          active.revisionHistoryText!.trim().isNotEmpty) ...[
                        const SizedBox(height: 12),
                        _buildRevisionHistoryCard(active.revisionHistoryText!.trim()),
                      ],
                      if (sections.length > 1) ...[
                        const SizedBox(height: 12),
                        _buildChapterFilterBar(sections, activeSectionIndex),
                      ],
                      const SizedBox(height: 14),
                      if (sections.isNotEmpty) ...[
                        ...visibleSections.map(_buildSectionCard),
                        if (activeSectionIndex >= 0 && sections.length > 1)
                          _buildPrevNextChapterBar(sections, activeSectionIndex),
                      ] else
                        Card(
                          margin: EdgeInsets.zero,
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: _buildHtmlBody(active.contentHtml),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildPrevNextChapterBar(
    List<_CharterSectionBlock> sections,
    int currentIndex,
  ) {
    final hasPrev = currentIndex > 0;
    final hasNext = currentIndex < sections.length - 1;

    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        children: [
          Expanded(
            child: hasPrev
                ? OutlinedButton.icon(
                    onPressed: () => _selectSection(currentIndex - 1),
                    icon: const Icon(Icons.chevron_left, size: 18),
                    label: Text(
                      sections[currentIndex - 1].title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.primaryBlue,
                      side: const BorderSide(color: AppTheme.primaryBlue),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 12,
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
          if (hasPrev && hasNext) const SizedBox(width: 10),
          Expanded(
            child: hasNext
                ? ElevatedButton(
                    onPressed: () => _selectSection(currentIndex + 1),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryBlue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 12,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(
                          child: Text(
                            sections[currentIndex + 1].title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.chevron_right, size: 18),
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderCard(CharterDocDetail detail, CharterVersionDetail active) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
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
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              if (detail.docCategory.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    detail.docCategory,
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: AppTheme.accentGold.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppTheme.accentGold.withValues(alpha: 0.7),
                  ),
                ),
                child: Text(
                  active.versionLabel,
                  style: const TextStyle(
                    color: AppTheme.accentGold,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            detail.docTitle,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (active.revisionNote != null && active.revisionNote!.trim().isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              active.revisionNote!.trim(),
              style: const TextStyle(color: Colors.white70, fontSize: 13),
            ),
          ],
          if (detail.versions.length > 1) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<int>(
                  value: active.versionNo,
                  dropdownColor: AppTheme.primaryBlue,
                  iconEnabledColor: Colors.white,
                  isExpanded: true,
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                  items: detail.versions.map((v) {
                    final tag = v.isCurrent ? ' (현재 게시)' : ' (이전 버전)';
                    return DropdownMenuItem<int>(
                      value: v.versionNo,
                      child: Text('${v.versionLabel}$tag'),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) _switchVersion(val);
                  },
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRevisionHistoryCard(String revisionText) {
    final lines = revisionText
        .split('\n')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
          leading: const Icon(
            Icons.history,
            color: AppTheme.primaryBlue,
            size: 20,
          ),
          title: Text(
            '개정 연혁 (${lines.length}건)',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppTheme.primaryBlue,
            ),
          ),
          children: [
            const Divider(height: 1, color: Color(0xFFE2E8F0)),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: Wrap(
                spacing: 8,
                runSpacing: 6,
                children: lines.map((line) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      line,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF334155),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChapterFilterBar(
    List<_CharterSectionBlock> sections,
    int activeIndex,
  ) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(sections.length + 1, (idx) {
          final isAll = idx == 0;
          final sectionIdx = idx - 1;
          final isSelected = isAll ? activeIndex == -1 : activeIndex == sectionIdx;
          final label = isAll ? '전체 보기' : sections[sectionIdx].title;

          return Padding(
            key: _chipKeyFor(sectionIdx),
            padding: EdgeInsets.only(right: idx < sections.length ? 8 : 0),
            child: ChoiceChip(
              selected: isSelected,
              showCheckmark: false,
              label: Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  color: isSelected ? Colors.white : AppTheme.primaryBlue,
                ),
              ),
              selectedColor: AppTheme.primaryBlue,
              backgroundColor: Colors.white,
              side: BorderSide(
                color: isSelected ? AppTheme.primaryBlue : const Color(0xFFCBD5E1),
              ),
              onSelected: (_) => _selectSection(isAll ? -1 : sectionIdx),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildSectionCard(_CharterSectionBlock section) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppTheme.primaryBlue.withValues(alpha: 0.08),
              border: const Border(
                left: BorderSide(color: AppTheme.primaryBlue, width: 4),
              ),
            ),
            child: Text(
              section.title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryBlue,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
            child: _buildHtmlBody(section.bodyHtml),
          ),
        ],
      ),
    );
  }

  Widget _buildHtmlBody(String htmlContent) {
    return HtmlWidget(
      htmlContent,
      textStyle: TextStyle(
        fontSize: _fontSize,
        height: 1.75,
        color: const Color(0xFF1E293B),
      ),
      customStylesBuilder: (element) {
        if (element.localName == 'p') {
          final isArticleHeading =
              element.parent?.classes.contains('a_list') ?? false;
          if (isArticleHeading) {
            return {
              'font-weight': 'bold',
              'color': '#0F2C59',
              'margin-top': '14px',
              'margin-bottom': '4px',
            };
          }
          return {
            'margin-top': '4px',
            'margin-bottom': '8px',
          };
        }
        if (element.localName == 'dt') {
          return {
            'font-weight': 'bold',
            'color': '#0F2C59',
            'margin-top': '16px',
            'margin-bottom': '6px',
          };
        }
        if (element.localName == 'h3') {
          return {
            'font-size': '1.08em',
            'font-weight': 'bold',
            'color': '#0F2C59',
            'border-bottom': '1px solid #E2E8F0',
            'padding-bottom': '4px',
            'margin-top': '14px',
            'margin-bottom': '8px',
          };
        }
        if (element.localName == 'h4') {
          return {
            'font-size': '1.0em',
            'font-weight': 'bold',
            'color': '#1E3A5F',
            'margin-top': '10px',
            'margin-bottom': '4px',
          };
        }
        if (element.classes.contains('callout')) {
          final isGold = element.classes.contains('gold');
          return {
            'background-color': isGold ? '#FFFDF5' : '#F4F6FB',
            'border-left': isGold ? '4px solid #D4AF37' : '4px solid #0F2C59',
            'padding': '10px 12px',
            'margin': '8px 0',
          };
        }
        if (element.classes.contains('effective-note')) {
          return {
            'background-color': '#FFF3CD',
            'color': '#856404',
            'font-weight': 'bold',
            'padding': '2px 6px',
          };
        }
        if (element.classes.contains('officer-item')) {
          return {
            'background-color': '#F8FAFC',
            'border': '1px solid #E2E8F0',
            'padding': '8px 10px',
            'margin-bottom': '6px',
          };
        }
        if (element.localName == 'table') {
          return {
            'border-collapse': 'collapse',
            'width': '100%',
            'margin': '10px 0',
          };
        }
        if (element.localName == 'th') {
          return {
            'background-color': '#0F2C59',
            'color': '#FFFFFF',
            'font-weight': 'bold',
            'padding': '6px 8px',
            'border': '1px solid #CBD5E1',
            'font-size': '0.85em',
            'text-align': 'left',
          };
        }
        if (element.localName == 'td') {
          return {
            'padding': '6px 8px',
            'border': '1px solid #CBD5E1',
            'font-size': '0.85em',
            'vertical-align': 'top',
          };
        }
        if (element.localName == 'ul' || element.localName == 'ol') {
          return {
            'padding-left': '20px',
            'margin-top': '4px',
            'margin-bottom': '8px',
          };
        }
        if (element.localName == 'li') {
          return {
            'margin-bottom': '4px',
          };
        }
        return null;
      },
    );
  }
}
