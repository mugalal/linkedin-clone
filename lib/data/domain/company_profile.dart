class CompanyProfile {
  final String companyId;
  final String name;
  final String overview; // "Welcome to the LinkedIn page of..." text
  final String disclaimer; // "Mashreq will never ask..." text
  final String website;
  final DateTime verifiedDate; // "Verified page" date
  final String industry;
  final String companySize; // "1,001-5,000 employees"
  final int followercount;
  final int associatedMembers; // "7,860 associated members"
  final String headquarters; // "Dubai, UAE"
  final int foundedYear; // 1967
  final List<String> specialties; // "Retail Banking, Corporate Banking..."
  final String description; // Short blurb under name
  final bool isVerified;
  final bool isFollowing;

  CompanyProfile({
    required this.companyId,
    required this.name,
    required this.overview,
    required this.disclaimer,
    required this.website,
    required this.verifiedDate,
    required this.industry,
    required this.companySize,
    required this.followercount,
    required this.associatedMembers,
    required this.headquarters,
    required this.foundedYear,
    required this.specialties,
    required this.description,
    this.isVerified = false,
    this.isFollowing = false,
  });

  factory CompanyProfile.fromJson(Map<String, dynamic> json) {
    return CompanyProfile(
      companyId: json['companyId'] ?? '',
      name: json['name'] ?? '',
      overview: json['overview'] ?? '',
      disclaimer: json['disclaimer'] ?? '',
      website: json['website'] ?? '',
      verifiedDate:
          json['verifiedDate'] != null
              ? DateTime.parse(json['verifiedDate'])
              : DateTime.now(),
      industry: json['industry'] ?? '',
      companySize: json['companySize'] ?? '',
      followercount: json['followercount'] ?? 0,
      associatedMembers: json['associatedMembers'] ?? 0,
      headquarters: json['headquarters'] ?? '',
      foundedYear: json['foundedYear'] ?? 0,
      specialties: List<String>.from(json['specialties'] ?? []),
      description: json['description'] ?? '',
      isVerified: json['isVerified'] ?? false,
      isFollowing: json['isFollowing'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'companyId': companyId,
      'name': name,
      'overview': overview,
      'disclaimer': disclaimer,
      'website': website,
      'verifiedDate': verifiedDate.toIso8601String(),
      'industry': industry,
      'companySize': companySize,
      'followercount': followercount,
      'associatedMembers': associatedMembers,
      'headquarters': headquarters,
      'foundedYear': foundedYear,
      'specialties': specialties,
      'description': description,
      'isVerified': isVerified,
      'isFollowing': isFollowing,
    };
  }

  String get verifiedDateFormatted {
    final month = verifiedDate.month.toString().padLeft(2, '0');
    final day = verifiedDate.day.toString().padLeft(2, '0');
    return 'Verified page\n$month/$day/${verifiedDate.year}';
  }

  String get foundedFormatted => 'Founded\n$foundedYear';

  String get membersFormatted => '$associatedMembers associated members';
  String get followerFormatted {
    if (followercount >= 1000000) {
      return '${(followercount / 1000000).toStringAsFixed(1)}M followers';
    } else if (followercount >= 1000) {
      return '${(followercount / 1000).toStringAsFixed(1)}K followers';
    }
    return '$followercount followers';
  }

  static mashreqExample() {}

  // static CompanyProfile mashreqExample() => CompanyProfile(
  //       companyId: 'mashreq',
  //         name: 'Mashreq',
  //         overview: 'Welcome to the LinkedIn page of Mashreq. More than half a century old...',
  //         disclaimer: 'Mashreq will never ask for your bank related information via phone call...',
  //         website: 'http://www.mashreq.com/rise',
  //         verifiedDate: DateTime(2023, 8, 16),
  //         industry: 'Banking',
  //         companySize: '1,001-5,000 employees',
  //         followercount: 150000,
  //         associatedMembers: 7860,
  //         headquarters: 'Dubai, UAE',
  //         foundedYear: 1967,
  //         specialties: [
  //           'Retail Banking',
  //           'Corporate Banking',
  //           'SME Banking',
  //           'Islamic Banking',
  //           'Treasury and Capital Markets',
  //           'Digital Banking',
  //           'Wholesale Banking',
  //           'International Banking',
  //         ],
  //         description: 'Every Day, partnering with them through the highs and lows...',
  //         isVerified: true,
  //         isFollowing: false,
  //       );
  // }
}

class JobPostViewer {
  final String id;
  final String title;
  final String subTitle; // "Master Secretary"
  final String location;
  final String type; // 'Full-time', 'Part-time', 'Contract'
  final DateTime postedDate;
  final int applicantsCount;
  final int clicksCount; // "Over 100 people clicked apply"
  final bool isRemote;
  final bool isOnSite;
  final String jobDescription;
  final List<String> responsibilities;
  final List<String> qualifications;
  final bool isSaved; // Track if viewer saved this job

  JobPostViewer(
    this.activeJobPostings, {
    required this.id,
    required this.title,
    required this.subTitle,
    required this.location,
    required this.type,
    required this.postedDate,
    this.applicantsCount = 0,
    this.clicksCount = 0,
    this.isRemote = false,
    this.isOnSite = true,
    required this.jobDescription,
    this.responsibilities = const [],
    this.qualifications = const [],
    this.isSaved = false,
  });

  factory JobPostViewer.fromJson(Map<String, dynamic> json) {
    return JobPostViewer(
      json['activeJobPostings'] != null
          ? List<JobPostViewer>.from(
            json['activeJobPostings'].map((x) => JobPostViewer.fromJson(x)),
          )
          : null,
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      subTitle: json['subTitle'] ?? '',
      location: json['location'] ?? '',
      type: json['type'] ?? 'Full-time',
      postedDate:
          json['postedDate'] != null
              ? DateTime.parse(json['postedDate'])
              : DateTime.now(),
      applicantsCount: json['applicantsCount'] ?? 0,
      clicksCount: json['clicksCount'] ?? 0,
      isRemote: json['isRemote'] ?? false,
      isOnSite: json['isOnSite'] ?? true,
      jobDescription: json['jobDescription'] ?? '',
      responsibilities: List<String>.from(json['responsibilities'] ?? []),
      qualifications: List<String>.from(json['qualifications'] ?? []),
      isSaved: json['isSaved'] ?? false,
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'subTitle': subTitle,
      'location': location,
      'type': type,
      'postedDate': postedDate.toIso8601String(),
      'applicantsCount': applicantsCount,
      'clicksCount': clicksCount,
      'isRemote': isRemote,
      'isOnSite': isOnSite,
      'jobDescription': jobDescription,
      'responsibilities': responsibilities,
      'qualifications': qualifications,
      'isSaved': isSaved,
      'activeJobPostings':
          activeJobPostings?.map((post) => post.toJson()).toList(),
    };
  }

  String get postedDateFormatted {
    final now = DateTime.now();
    final difference = now.difference(postedDate);

    if (difference.inDays >= 30) {
      return '${(difference.inDays / 30).floor()}mo ago';
    }
    return '${difference.inDays}d ago';
  }

  String get applicantsFormatted {
    if (applicantsCount > 100) return 'Over 100 applicants';
    if (applicantsCount > 50) return '50+ applicants';
    return '$applicantsCount applicants';
  }

  String get clicksFormatted {
    if (clicksCount > 100) return 'Over 100 people clicked apply';
    return '$clicksCount people clicked apply';
  }

  String get workLocationType {
    if (isRemote && isOnSite) return 'Hybrid';
    if (isRemote) return 'Remote';
    return 'On-site';
  }

  final List<JobPostViewer>? activeJobPostings;
}
