import 'package:flutter_test/flutter_test.dart';
import 'package:yk55_app/models/honor.dart';

void main() {
  test('formatHonorAmount formats USD and KRW with commas', () {
    expect(formatHonorAmount(1000, 'USD'), '\$1,000');
    expect(formatHonorAmount(12500, 'USD'), '\$12,500');
    expect(formatHonorAmount(5000000, 'KRW'), '5,000,000원');
    expect(formatHonorAmount(0, 'KRW'), '0원');
  });

  test('HonorDonorResponse parses grouped MJF payload', () {
    final res = HonorDonorResponse.fromJson({
      'donorType': 'MJF',
      'title': '멜빈존스펠로우 명단',
      'currency': 'USD',
      'hasAmount': true,
      'totalMembers': 2,
      'totalClubs': 1,
      'totalAmount': 3000,
      'clubs': [
        {
          'clubName': '부산클럽',
          'memberCount': 2,
          'totalAmount': 3000,
          'members': [
            {
              'donorNo': 1,
              'clubName': '부산클럽',
              'memberName': '홍길동',
              'amount': 1000,
              'currency': 'USD',
              'memo': 'MJF',
              'sortNo': 1,
            },
            {
              'donorNo': 2,
              'clubName': '부산클럽',
              'memberName': '김철수',
              'amount': 2000,
              'currency': 'USD',
              'memo': 'PMJF',
              'sortNo': 2,
            },
          ],
        },
      ],
    });

    expect(res.donorType, 'MJF');
    expect(res.currency, 'USD');
    expect(res.hasAmount, isTrue);
    expect(res.totalAmount, 3000);
    expect(res.clubs.length, 1);
    expect(res.clubs.first.members.length, 2);
    expect(res.clubs.first.members.last.memo, 'PMJF');
  });

  test('ConventionDetail parses photos and participants', () {
    final detail = ConventionDetail.fromJson({
      'convNo': 10,
      'convType': 'INTL',
      'roundNo': 106,
      'roundTitle': '제106차 멜버른 국제대회',
      'eventYear': '2024',
      'location': '호주 멜버른',
      'sketchContent': '성황리에 개최되었습니다.',
      'photos': [
        {
          'photoNo': 1,
          'url': '/api/yk55/convention-media/0123456789abcdef0123456789abcdef.jpg',
          'caption': '개회식',
          'sortNo': 1,
        },
      ],
      'members': [
        {
          'cmNo': 1,
          'clubName': '부산클럽',
          'memberName': '김총재',
          'roleTitle': '지구총재',
          'sortNo': 1,
        },
      ],
    });

    expect(detail.roundNo, 106);
    expect(detail.photos.length, 1);
    expect(detail.photos.first.caption, '개회식');
    expect(detail.members.length, 1);
    expect(detail.members.first.roleTitle, '지구총재');
  });
}
