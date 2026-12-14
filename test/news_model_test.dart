import 'package:flutter_test/flutter_test.dart';
import 'package:yk55_app/models/news.dart';

void main() {
  test('NewsItem.fromJson parses full payload correctly', () {
    final item = NewsItem.fromJson({
      'newsNo': 12,
      'category': '봉사활동',
      'title': '355-A지구 사랑의 김장 나눔 봉사',
      'summary': '지구 임원 및 클럽 회원이 함께한 겨울철 봉사활동 소식입니다.',
      'contentHtml': '<p>봉사활동 본문입니다.</p>',
      'thumbnailUrl': '/api/news/media/abc123.png',
      'sourceName': '라이온스 355-A지구',
      'sourceUrl': 'https://www.lc355a.kr/news/12',
      'publishedDate': '2026-12-14',
      'isPinned': true,
      'status': 'PUBLISHED',
      'viewCount': 42,
      'authorName': '관리자',
      'regDate': '2026-12-14 09:00',
      'modDate': '2026-12-14 10:00',
    });

    expect(item.newsNo, 12);
    expect(item.category, '봉사활동');
    expect(item.title, '355-A지구 사랑의 김장 나눔 봉사');
    expect(item.summary, '지구 임원 및 클럽 회원이 함께한 겨울철 봉사활동 소식입니다.');
    expect(item.contentHtml, '<p>봉사활동 본문입니다.</p>');
    expect(item.thumbnailUrl, '/api/news/media/abc123.png');
    expect(item.sourceName, '라이온스 355-A지구');
    expect(item.sourceUrl, 'https://www.lc355a.kr/news/12');
    expect(item.publishedDate, '2026-12-14');
    expect(item.isPinned, isTrue);
    expect(item.status, 'PUBLISHED');
    expect(item.viewCount, 42);
    expect(item.authorName, '관리자');
  });

  test('NewsItem.fromJson handles null, empty, and None string values gracefully',
      () {
    final item = NewsItem.fromJson({
      'newsNo': '7',
      'category': 'None',
      'title': '단신 안내',
      'summary': 'None',
      'contentHtml': null,
      'thumbnailUrl': '',
      'sourceName': 'null',
      'sourceUrl': 'None',
      'publishedDate': '2026-12-10',
      'isPinned': 0,
      'viewCount': '5',
    });

    expect(item.newsNo, 7);
    expect(item.category, '지구소식');
    expect(item.title, '단신 안내');
    expect(item.summary, isNull);
    expect(item.contentHtml, isNull);
    expect(item.thumbnailUrl, isNull);
    expect(item.sourceName, isNull);
    expect(item.sourceUrl, isNull);
    expect(item.isPinned, isFalse);
    expect(item.viewCount, 5);
  });
}
