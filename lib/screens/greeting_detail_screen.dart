import 'package:flutter/material.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import '../models/greeting.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/logo_watermark_background.dart';

class GreetingDetailScreen extends StatefulWidget {
  final Greeting greeting;

  const GreetingDetailScreen({super.key, required this.greeting});

  @override
  State<GreetingDetailScreen> createState() => _GreetingDetailScreenState();
}

class _GreetingDetailScreenState extends State<GreetingDetailScreen> {
  late Future<Greeting> _detailFuture;
  double _fontSize = 16.0;

  @override
  void initState() {
    super.initState();
    _detailFuture = ApiService().fetchGreetingDetail(widget.greeting.docNo);
  }

  void _increaseFontSize() {
    setState(() {
      if (_fontSize < 24) _fontSize += 2.0;
    });
  }

  void _decreaseFontSize() {
    setState(() {
      if (_fontSize > 12) _fontSize -= 2.0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final photoUrl = widget.greeting.photoUrl != null
        ? ApiService().getFullUrl(widget.greeting.photoUrl!)
        : null;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.greeting.docType.isNotEmpty ? widget.greeting.docType : '축사/회고사 상세'),
        actions: [
          IconButton(
            icon: const Icon(Icons.text_decrease),
            tooltip: '글자 작게',
            onPressed: _decreaseFontSize,
          ),
          IconButton(
            icon: const Icon(Icons.text_increase),
            tooltip: '글자 크게',
            onPressed: _increaseFontSize,
          ),
        ],
      ),
      body: LogoWatermarkBackground(
        child: FutureBuilder<Greeting>(
          future: _detailFuture,
        builder: (context, snapshot) {
          final data = snapshot.data ?? widget.greeting;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Writer & Header Card
                Card(
                  elevation: 3,
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Photo Avatar
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: photoUrl != null
                              ? Image.network(
                                  photoUrl,
                                  width: 80,
                                  height: 100,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => Container(
                                    width: 80,
                                    height: 100,
                                    color: Colors.blueGrey.shade100,
                                    child: const Icon(Icons.person, size: 48, color: Colors.blueGrey),
                                  ),
                                )
                              : Container(
                                  width: 80,
                                  height: 100,
                                  color: Colors.blueGrey.shade100,
                                  child: const Icon(Icons.person, size: 48, color: Colors.blueGrey),
                                ),
                        ),
                        const SizedBox(width: 16),
                        // Author Info
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (data.docType.isNotEmpty)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: AppTheme.primaryBlue.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    data.docType,
                                    style: const TextStyle(
                                      color: AppTheme.primaryBlue,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              const SizedBox(height: 6),
                              Text(
                                '${data.memberTitle} ${data.memberName}'.trim(),
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1E293B),
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              if (data.eventTitle.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    const Icon(Icons.event_note, size: 14, color: AppTheme.accentGold),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Text(
                                        data.eventTitle,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          color: Color(0xFF64748B),
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                              const SizedBox(height: 4),
                              Text(
                                '등록일: ${data.regDate}',
                                style: const TextStyle(fontSize: 11, color: Colors.grey),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Document Title
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.82),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.blueGrey.shade100),
                    boxShadow: const [
                      BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2)),
                    ],
                  ),
                  child: Text(
                    data.docTitle,
                    style: TextStyle(
                      fontSize: _fontSize + 3,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryBlue,
                      height: 1.3,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(height: 16),

                // Content View
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.62),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.blueGrey.shade100),
                  ),
                  child: snapshot.connectionState == ConnectionState.waiting
                      ? const Padding(
                          padding: EdgeInsets.all(32),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      : data.docContents.contains('<') && data.docContents.contains('>')
                          ? HtmlWidget(
                              data.docContents,
                              textStyle: TextStyle(
                                fontSize: _fontSize,
                                height: 1.6,
                                color: const Color(0xFF334155),
                              ),
                            )
                          : SelectableText(
                              data.docContents.isEmpty ? '내용이 없습니다.' : data.docContents,
                              style: TextStyle(
                                fontSize: _fontSize,
                                height: 1.6,
                                color: const Color(0xFF334155),
                              ),
                            ),
                ),
                const SizedBox(height: 30),
              ],
            ),
          );
        },
        ),
      ),
    );
  }
}
