import 'package:flutter_test/flutter_test.dart';
import 'package:yk55_app/models/club.dart';

void main() {
  test('ClubDetailBundle.fromJson parses club summary, officers, members, services, and histories', () {
    final bundle = ClubDetailBundle.fromJson({
      'club': {
        'clubNo': 1,
        'clubCno': 1,
        'clubName': '부산클럽',
        'clubNameEng': 'BUSAN LIONS CLUB',
        'clubNameCn': '釜山',
        'clubEstdate': '1960-06-01',
        'clubAddr': '부산시 동구',
        'clubTel': '051-123-4567',
        'sponsorClubNo': null,
        'sponsorClubName': 'None',
        'memberCount': 42,
      },
      'executive55': {
        'periodNo': 55,
        'periodTitle': '2025-2026',
        'isExact55': true,
        'slogan': '우리는 봉사한다',
        'officers': [
          {
            'role': '회장',
            'memberNo': 101,
            'memberName': '김회장',
            'photoUrl': '/api/member_photo/101/55',
          },
        ],
      },
      'members': [
        {
          'memberNo': 101,
          'memberName': '김회장',
          'memberNameEng': 'KIM',
          'memberEntdate': '2015-03-01',
          'memberStatus': 'ACTIV',
          'role55': '회장',
          'photoUrl': '/api/member_photo/101/55',
        },
      ],
      'services': [
        {
          'eventNo': 10,
          'periodNo': 55,
          'periodTitle': '2025-2026',
          'eventTitle': '사랑의 연탄 나눔',
          'eventType': 'CLUBE',
          'eventFrom': '2025-11-10',
          'eventCost': 3000000,
          'locationName': '부산 동구',
        },
      ],
      'histories': [
        {
          'historyNo': 5,
          'clubNo': 1,
          'periodNo': 1,
          'periodTitle': '1960-1961',
          'historyDate': '1960-06-01',
          'category': '창립·초기',
          'title': '부산라이온스클럽 창립',
          'content': '지구 최초 클럽 창립',
        },
      ],
      'staffHistory': [
        {
          'periodNo': 55,
          'periodTitle': '2025-2026',
          'chairmanName': '김회장',
          'secretaryName': '박총무',
        },
      ],
      'districtOfficers': [
        {
          'periodNo': 55,
          'periodTitle': '2025-2026',
          'rankTitle': '지역위원장',
          'memberNo': 101,
          'memberName': '김회장',
        },
        {
          'periodNo': 55,
          'periodTitle': '2025-2026',
          'rankTitle': '전지구총재',
          'memberNo': 1,
          'memberName': '홍총재',
        },
        {
          'periodNo': 55,
          'periodTitle': '2025-2026',
          'rankTitle': '직전총재',
          'memberNo': 2,
          'memberName': '박총재',
        },
        {
          'periodNo': 55,
          'periodTitle': '2025-2026',
          'rankTitle': '전총장',
          'memberNo': 3,
          'memberName': '이총장',
        },
      ],
    });

    expect(bundle.club.clubName, '부산클럽');
    expect(bundle.club.sponsorClubName, isNull);
    expect(bundle.executive55?.isExact55, isTrue);
    expect(bundle.executive55?.officers.first.role, '회장');
    expect(bundle.members.first.role55, '회장');
    expect(bundle.members.first.photoUrl, '/api/member_photo/101/55');
    expect(bundle.services.first.eventCost, 3000000);
    expect(formatClubKrw(3000000), '3,000,000원');
    expect(bundle.histories.first.title, '부산라이온스클럽 창립');
    expect(bundle.staffHistory.first.chairmanName, '김회장');
    expect(bundle.districtOfficers.length, 1);
    expect(bundle.districtOfficers.first.rankTitle, '지역위원장');
    expect(
      bundle.districtOfficers.first.photoUrl,
      '/api/member_photo/101/55',
    );
  });

  test('ClubMember and ClubDistrictOfficerItem synthesize fallback photoUrl when omitted', () {
    final member = ClubMember.fromJson({
      'memberNo': 37,
      'memberName': '심동준',
    });
    final officer = ClubDistrictOfficerItem.fromJson({
      'periodNo': 55,
      'periodTitle': '2025-2026',
      'rankTitle': '지대위원장',
      'memberNo': 37,
      'memberName': '심동준',
    });

    expect(member.photoUrl, '/api/member_photo/37/56');
    expect(officer.photoUrl, '/api/member_photo/37/55');
  });
}
