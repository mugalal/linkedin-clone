import 'package:project/data/domain/company_profile.dart';

class CompanyMockData {
  static CompanyProfile get mashreqExample => CompanyProfile(
    companyId: 'mashreq',
    name: 'Mashreq',
    overview:
        'Welcome to the LinkedIn page of Mashreq. More than half a century old...',
    disclaimer:
        'Mashreq will never ask for your bank related information via phone call...',
    website: 'http://www.mashreq.com/rise',
    verifiedDate: DateTime(2023, 8, 16),
    industry: 'Banking',
    companySize: '1,001-5,000 employees',
    followercount: 150000,
    associatedMembers: 7860,
    headquarters: 'Dubai, UAE',
    foundedYear: 1967,
    specialties: [
      'Retail Banking',
      'Corporate Banking',
      'SME Banking',
      'Islamic Banking',
      'Treasury and Capital Markets',
      'Digital Banking',
      'Wholesale Banking',
      'International Banking',
    ],
    description:
        'Every Day, partnering with them through the highs and lows...',
    isVerified: true,
    isFollowing: false,
  );
  static List<JobPostViewer> get sampleJobPostings => [
    JobPostViewer(
      null,
      id: '1',
      title: 'Software Engineer',
      subTitle: 'Senior Developer',
      location: 'New York, NY',
      type: 'Full-time',
      postedDate: DateTime.now().subtract(const Duration(days: 3)),
      applicantsCount: 10,
      clicksCount: 100,
      isRemote: false,
      isOnSite: true,
      jobDescription: 'Develop and maintain software applications.',
      responsibilities: ['Write code', 'Fix bugs'],
      qualifications: ['Bachelor\'s degree', '3+ years experience'],
      isSaved: false,
    ),
  ];
  final List<Map<String, dynamic>> pagesAlsoViewed = [
    {
      'name': 'Emirates NBD',
      'industry': 'Banking',
      'followers': '1,159,755 followers',
      'logo': 'assets/bank1.png',
      'isFollowing': false,
    },
    {
      'name': 'First Abu Dhabi Bank (FAB)',
      'industry': 'Banking',
      'followers': '997,642 followers',
      'logo': 'assets/bank2.png',
      'isFollowing': false,
    },
  ];
}
