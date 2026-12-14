import 'package:flutter/material.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/news.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/logo_watermark_background.dart';

class NewsDetailScreen extends StatefulWidget {
  final NewsItem newsItem;
  final Future<NewsItem> Function(int newsNo)? detailLoader;
  final Future<bool> Function(String url)? urlLauncher;

  const NewsDetailScreen({
    super.key,
    required this.newsItem,
    this.detailLoader,
    this.urlLauncher,
  });

  @override
  State<NewsDetailScreen> createState() => _NewsDetailScreenState();
}

class _NewsDetailScreenState extends State<NewsDetailScreen> {
  late Future<NewsItem> _detailFuture;
  double _fontSize = 15.5;

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  void _loadDetail() {
    final loader = widget.detailLoader ?? ApiService().fetchNewsDetail;
    setState(() {
      _detailFuture = loader(widget.newsItem.newsNo);
    });
  }

  Future<void> _launchExternalUrl(String rawUrl) async {
    final trimmed = rawUrl.trim();
    if (trimmed.isEmpty) return;
    final resolvedUrl =
        trimmed.startsWith('http://') || trimmed.startsWith('https://')
            ? trimmed
            : ApiService().getFullUrl(trimmed);

    bool launched = false;
    try {
      if (widget.urlLauncher != null) {
        launched = await widget.urlLauncher!(resolvedUrl);
      } else {
        final uri = Uri.tryParse(resolvedUrl);
        if (uri != null) {
          launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
        }
      }
    } catch (_) {
      launched = false;
    }

    if (!launched && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('링크를 열 수 없습니다: $resolvedUrl')),
      );
    }
  }

  void _openImageViewer(String imageUrl, String title) {
    showDialog<void>(
      context: context,
      builder: (context) {
        return Dialog(
          insetPadding: const EdgeInsets.all(12),
          backgroundColor: Colors.black,
          child: Stack(
            children: [
              InteractiveViewer(
                minScale: 1.0,
                maxScale: 5.0,
                child: Center(
                  child: Image.network(
                    imageUrl,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stack) => const Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        '이미지를 불러오지 못했습니다.',
                        style: TextStyle(color: Colors.white70),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 8,
                left: 12,
                right: 48,
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
              Positioned(
                top: 4,
                right: 4,
                child: IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('최신뉴스'),
        actions: [
          IconButton(
            icon: const Icon(Icons.text_decrease),
            tooltip: '글자 작게',
            onPressed: () {
              if (_fontSize > 12.5) {
                setState(() => _fontSize -= 1.5);
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.text_increase),
            tooltip: '글자 크게',
            onPressed: () {
              if (_fontSize < 22.0) {
                setState(() => _fontSize += 1.5);
              }
            },
          ),
        ],
      ),
      body: LogoWatermarkBackground(
        child: RefreshIndicator(
          onRefresh: () async => _loadDetail(),
          child: FutureBuilder<NewsItem>(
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

              final detail = snapshot.data ?? widget.newsItem;
              final contentHtml = (detail.contentHtml ?? '').trim();
              final thumb = detail.thumbnailUrl;
              final showCoverThumb = thumb != null &&
                  thumb.isNotEmpty &&
                  !contentHtml.contains(thumb);

              return SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildHeaderCard(detail),
                    if (showCoverThumb) ...[
                      const SizedBox(height: 14),
                      _buildCoverImageCard(thumb, detail.title),
                    ],
                    const SizedBox(height: 14),
                    Card(
                      margin: EdgeInsets.zero,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: contentHtml.isNotEmpty
                            ? _buildHtmlBody(contentHtml)
                            : Text(
                                detail.summary ?? '본문 내용이 없습니다.',
                                style: TextStyle(
                                  fontSize: _fontSize,
                                  height: 1.7,
                                  color: const Color(0xFF1E293B),
                                ),
                              ),
                      ),
                    ),
                    if (detail.sourceUrl != null &&
                        detail.sourceUrl!.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      ElevatedButton.icon(
                        onPressed: () => _launchExternalUrl(detail.sourceUrl!),
                        icon: const Icon(Icons.open_in_new, size: 18),
                        label: Text(
                          detail.sourceName != null &&
                                  detail.sourceName!.isNotEmpty
                              ? '${detail.sourceName} 원문 보기'
                              : '원문 / 관련 링크 열기',
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryBlue,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderCard(NewsItem detail) {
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
              if (detail.isPinned)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppTheme.accentGold.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppTheme.accentGold.withValues(alpha: 0.75),
                    ),
                  ),
                  child: const Text(
                    '주요',
                    style: TextStyle(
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
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  detail.category,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            detail.title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 19,
              fontWeight: FontWeight.bold,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 14,
            runSpacing: 4,
            children: [
              if (detail.publishedDate.isNotEmpty)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.calendar_today,
                        size: 13, color: Colors.white70),
                    const SizedBox(width: 4),
                    Text(
                      detail.publishedDate,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              if (detail.sourceName != null && detail.sourceName!.isNotEmpty)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.article_outlined,
                        size: 14, color: Colors.white70),
                    const SizedBox(width: 4),
                    Text(
                      detail.sourceName!,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.visibility_outlined,
                      size: 14, color: Colors.white70),
                  const SizedBox(width: 4),
                  Text(
                    '조회 ${detail.viewCount}',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12.5,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCoverImageCard(String rawUrl, String title) {
    final fullUrl = ApiService().getFullUrl(rawUrl);
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _openImageViewer(fullUrl, title),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 280),
              child: Image.network(
                fullUrl,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stack) => const SizedBox.shrink(),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.zoom_in,
                    size: 14,
                    color: AppTheme.primaryBlue.withValues(alpha: 0.75),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '대표 이미지를 눌러 크게 보기',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: AppTheme.primaryBlue.withValues(alpha: 0.75),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHtmlBody(String htmlContent) {
    return HtmlWidget(
      htmlContent,
      baseUrl: Uri.tryParse(ApiService().baseUrl),
      textStyle: TextStyle(
        fontSize: _fontSize,
        height: 1.75,
        color: const Color(0xFF1E293B),
      ),
      onTapUrl: (url) async {
        await _launchExternalUrl(url);
        return true;
      },
      customWidgetBuilder: (element) {
        if (element.localName == 'img') {
          final rawSrc = element.attributes['src'] ?? '';
          if (rawSrc.isEmpty) return null;
          final fullUrl = ApiService().getFullUrl(rawSrc);
          final alt = element.attributes['alt'] ?? '뉴스 이미지';
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () => _openImageViewer(fullUrl, alt),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.network(
                      fullUrl,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stack) => Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '$alt 이미지를 불러올 수 없습니다.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Color(0xFF64748B),
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.zoom_in,
                        size: 15,
                        color: AppTheme.primaryBlue.withValues(alpha: 0.75),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '이미지를 눌러 확대해서 볼 수 있습니다',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.primaryBlue.withValues(alpha: 0.75),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }
        return null;
      },
      customStylesBuilder: (element) {
        if (element.localName == 'p') {
          return {
            'margin-top': '4px',
            'margin-bottom': '8px',
          };
        }
        if (element.localName == 'h1' ||
            element.localName == 'h2' ||
            element.localName == 'h3') {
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
        if (element.localName == 'blockquote') {
          return {
            'border-left': '4px solid #0F2C59',
            'background-color': '#F8FAFC',
            'padding': '8px 12px',
            'margin': '8px 0',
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
        if (element.localName == 'a') {
          return {
            'color': '#0F2C59',
            'font-weight': 'bold',
            'text-decoration': 'underline',
          };
        }
        return null;
      },
    );
  }
}
