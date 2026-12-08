enum AppLanguage {
  ar('ar', 'العربية'),
  en('en', 'English');

  const AppLanguage(this.code, this.nativeName);

  final String code;
  final String nativeName;

  bool get isRtl => this == AppLanguage.ar;

  static AppLanguage fromCode(String? code) =>
      values.firstWhere((l) => l.code == code, orElse: () => AppLanguage.ar);
}

enum AppThemeMode {
  dark('dark'),
  light('light'),
  system('system');

  const AppThemeMode(this.key);

  final String key;

  static AppThemeMode fromKey(String? key) =>
      values.firstWhere((m) => m.key == key, orElse: () => AppThemeMode.dark);
}

enum UserRole {
  guest,
  client,
  member,
  lead,
  admin;

  bool get isStaff => this == member || this == lead || this == admin;
  bool get canManage => this == lead || this == admin;
  bool get isAdmin => this == admin;

  String get dbKey => switch (this) {
    UserRole.guest => 'GUEST',
    UserRole.client => 'CLIENT',
    UserRole.member => 'TEAM_MEMBER',
    UserRole.lead => 'DEPT_LEAD',
    UserRole.admin => 'ADMIN',
  };

  static UserRole fromDb(String? raw) => switch (raw) {
    'ADMIN' => UserRole.admin,
    'DEPT_LEAD' => UserRole.lead,
    'TEAM_MEMBER' => UserRole.member,
    'CLIENT' => UserRole.client,
    _ => UserRole.guest,
  };
}

enum RequestStatus {
  newRequest('new'),
  inReview('in_review'),
  awaitingApproval('awaiting_client_approval'),
  inProgress('in_progress'),
  needsRevision('needs_revision'),
  completed('completed'),
  cancelled('rejected_or_cancelled');

  const RequestStatus(this.dbKey);

  final String dbKey;

  bool get isOpen =>
      this != RequestStatus.completed && this != RequestStatus.cancelled;

  int get step => switch (this) {
    RequestStatus.newRequest => 0,
    RequestStatus.inReview => 1,
    RequestStatus.awaitingApproval => 2,
    RequestStatus.inProgress || RequestStatus.needsRevision => 3,
    RequestStatus.completed => 4,
    RequestStatus.cancelled => 0,
  };
}

enum TaskStatus {
  todo('new'),
  inProgress('in_progress'),
  review('pending_review'),
  revision('needs_revision'),
  done('completed');

  const TaskStatus(this.dbKey);

  final String dbKey;
}

enum TaskPriority {
  low('low'),
  medium('medium'),
  high('high'),
  urgent('urgent');

  const TaskPriority(this.dbKey);

  final String dbKey;
}

enum CompetitionCategory {
  techTrivia,
  mcq,
  logic,
  coding,
  bugHunt,
  speed,
  weekly,
  monthly,
}

enum NewsCategory {
  news,
  project,
  service,
  achievement,
  offer,
  competition,
  important,
}

enum FileKind { document, design, image, code, video, archive }

class Department {
  const Department({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.descriptionAr,
    required this.descriptionEn,
    required this.leadAr,
    required this.leadEn,
    required this.memberCount,
    required this.iconKey,
    required this.colorIndex,
  });

  final String id;
  final String nameAr;
  final String nameEn;
  final String descriptionAr;
  final String descriptionEn;
  final String leadAr;
  final String leadEn;
  final int memberCount;
  final String iconKey;
  final int colorIndex;

  String name(AppLanguage lang) => lang == AppLanguage.ar ? nameAr : nameEn;
  String description(AppLanguage lang) =>
      lang == AppLanguage.ar ? descriptionAr : descriptionEn;
  String lead(AppLanguage lang) => lang == AppLanguage.ar ? leadAr : leadEn;
}

class TeamMember {
  const TeamMember({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.roleAr,
    required this.roleEn,
    required this.departmentId,
    required this.isLead,
    required this.skills,
    required this.colorIndex,
  });

  final String id;
  final String nameAr;
  final String nameEn;
  final String roleAr;
  final String roleEn;
  final String departmentId;
  final bool isLead;
  final List<String> skills;
  final int colorIndex;

  String name(AppLanguage lang) => lang == AppLanguage.ar ? nameAr : nameEn;
  String role(AppLanguage lang) => lang == AppLanguage.ar ? roleAr : roleEn;
}

class Service {
  const Service({
    required this.id,
    required this.titleAr,
    required this.titleEn,
    required this.descriptionAr,
    required this.descriptionEn,
    required this.featuresAr,
    required this.featuresEn,
    required this.departmentId,
    required this.iconKey,
    required this.colorIndex,
    this.price,
    this.currency = 'SAR',
    this.durationAr = '',
    this.durationEn = '',
    this.featured = false,
  });

  final String id;
  final String titleAr;
  final String titleEn;
  final String descriptionAr;
  final String descriptionEn;
  final List<String> featuresAr;
  final List<String> featuresEn;
  final String departmentId;
  final String iconKey;
  final int colorIndex;
  final double? price;
  final String currency;
  final String durationAr;
  final String durationEn;
  final bool featured;

  String title(AppLanguage lang) => lang == AppLanguage.ar ? titleAr : titleEn;
  String description(AppLanguage lang) =>
      lang == AppLanguage.ar ? descriptionAr : descriptionEn;
  List<String> features(AppLanguage lang) =>
      lang == AppLanguage.ar ? featuresAr : featuresEn;
  String duration(AppLanguage lang) =>
      lang == AppLanguage.ar ? durationAr : durationEn;

  Service copyWith({
    String? titleAr,
    String? titleEn,
    String? descriptionAr,
    String? descriptionEn,
    List<String>? featuresAr,
    List<String>? featuresEn,
    String? departmentId,
    String? iconKey,
    int? colorIndex,
    double? price,
    bool clearPrice = false,
    String? currency,
    String? durationAr,
    String? durationEn,
    bool? featured,
  }) {
    return Service(
      id: id,
      titleAr: titleAr ?? this.titleAr,
      titleEn: titleEn ?? this.titleEn,
      descriptionAr: descriptionAr ?? this.descriptionAr,
      descriptionEn: descriptionEn ?? this.descriptionEn,
      featuresAr: featuresAr ?? this.featuresAr,
      featuresEn: featuresEn ?? this.featuresEn,
      departmentId: departmentId ?? this.departmentId,
      iconKey: iconKey ?? this.iconKey,
      colorIndex: colorIndex ?? this.colorIndex,
      price: clearPrice ? null : (price ?? this.price),
      currency: currency ?? this.currency,
      durationAr: durationAr ?? this.durationAr,
      durationEn: durationEn ?? this.durationEn,
      featured: featured ?? this.featured,
    );
  }
}

class PortfolioProject {
  const PortfolioProject({
    required this.id,
    required this.titleAr,
    required this.titleEn,
    required this.descriptionAr,
    required this.descriptionEn,
    required this.typeAr,
    required this.typeEn,
    required this.servicesAr,
    required this.servicesEn,
    required this.year,
    required this.colorIndex,
    this.departmentId = '',
    this.completed = true,
    this.featured = false,
  });

  final String id;
  final String titleAr;
  final String titleEn;
  final String descriptionAr;
  final String descriptionEn;
  final String typeAr;
  final String typeEn;
  final String servicesAr;
  final String servicesEn;
  final int year;
  final int colorIndex;
  final String departmentId;
  final bool completed;
  final bool featured;

  String title(AppLanguage lang) => lang == AppLanguage.ar ? titleAr : titleEn;
  String description(AppLanguage lang) =>
      lang == AppLanguage.ar ? descriptionAr : descriptionEn;
  String type(AppLanguage lang) => lang == AppLanguage.ar ? typeAr : typeEn;
  String services(AppLanguage lang) =>
      lang == AppLanguage.ar ? servicesAr : servicesEn;
}

class NewsItem {
  const NewsItem({
    required this.id,
    required this.titleAr,
    required this.titleEn,
    required this.bodyAr,
    required this.bodyEn,
    required this.category,
    required this.author,
    required this.date,
  });

  final String id;
  final String titleAr;
  final String titleEn;
  final String bodyAr;
  final String bodyEn;
  final NewsCategory category;
  final String author;
  final DateTime date;

  String title(AppLanguage lang) => lang == AppLanguage.ar ? titleAr : titleEn;
  String body(AppLanguage lang) => lang == AppLanguage.ar ? bodyAr : bodyEn;

  NewsItem copyWith({
    String? titleAr,
    String? titleEn,
    String? bodyAr,
    String? bodyEn,
    NewsCategory? category,
    String? author,
  }) {
    return NewsItem(
      id: id,
      titleAr: titleAr ?? this.titleAr,
      titleEn: titleEn ?? this.titleEn,
      bodyAr: bodyAr ?? this.bodyAr,
      bodyEn: bodyEn ?? this.bodyEn,
      category: category ?? this.category,
      author: author ?? this.author,
      date: date,
    );
  }
}

class FaqItem {
  const FaqItem({
    required this.id,
    required this.questionAr,
    required this.questionEn,
    required this.answerAr,
    required this.answerEn,
  });

  final String id;
  final String questionAr;
  final String questionEn;
  final String answerAr;
  final String answerEn;

  String question(AppLanguage lang) =>
      lang == AppLanguage.ar ? questionAr : questionEn;
  String answer(AppLanguage lang) =>
      lang == AppLanguage.ar ? answerAr : answerEn;
}

class Question {
  const Question({
    required this.id,
    required this.promptAr,
    required this.promptEn,
    required this.optionsAr,
    required this.optionsEn,
    required this.correctIndex,
    required this.points,
    this.codeSnippet,
  });

  final String id;
  final String promptAr;
  final String promptEn;
  final List<String> optionsAr;
  final List<String> optionsEn;
  final int correctIndex;
  final int points;
  final String? codeSnippet;

  String prompt(AppLanguage lang) =>
      lang == AppLanguage.ar ? promptAr : promptEn;
  List<String> options(AppLanguage lang) =>
      lang == AppLanguage.ar ? optionsAr : optionsEn;
}

class Quiz {
  const Quiz({
    required this.id,
    required this.titleAr,
    required this.titleEn,
    required this.descriptionAr,
    required this.descriptionEn,
    required this.category,
    required this.questions,
    required this.colorIndex,
    this.isOfficial = false,
    this.timeLimitSeconds,
    this.prizePercent = 10,
    this.passingPoints = 20,
    this.maxAttempts = 3,
    this.attemptsUsed = 0,
  });

  final String id;
  final String titleAr;
  final String titleEn;
  final String descriptionAr;
  final String descriptionEn;
  final CompetitionCategory category;
  final List<Question> questions;
  final int colorIndex;
  final bool isOfficial;
  final int? timeLimitSeconds;
  final double prizePercent;
  final int passingPoints;
  final int maxAttempts;
  final int attemptsUsed;

  String title(AppLanguage lang) => lang == AppLanguage.ar ? titleAr : titleEn;
  String description(AppLanguage lang) =>
      lang == AppLanguage.ar ? descriptionAr : descriptionEn;

  int get totalPoints => questions.fold(0, (sum, q) => sum + q.points);
  int get attemptsLeft => (maxAttempts - attemptsUsed).clamp(0, maxAttempts);

  Quiz copyWith({int? attemptsUsed}) => Quiz(
    id: id,
    titleAr: titleAr,
    titleEn: titleEn,
    descriptionAr: descriptionAr,
    descriptionEn: descriptionEn,
    category: category,
    questions: questions,
    colorIndex: colorIndex,
    isOfficial: isOfficial,
    timeLimitSeconds: timeLimitSeconds,
    prizePercent: prizePercent,
    passingPoints: passingPoints,
    maxAttempts: maxAttempts,
    attemptsUsed: attemptsUsed ?? this.attemptsUsed,
  );
}

class QuizOutcome {
  const QuizOutcome({
    required this.score,
    required this.correct,
    required this.total,
    required this.passed,
    this.coupon,
  });

  final int score;
  final int correct;
  final int total;
  final bool passed;
  final Coupon? coupon;
}

class LeaderboardEntry {
  const LeaderboardEntry({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.points,
    required this.wins,
    required this.colorIndex,
  });

  final String id;
  final String nameAr;
  final String nameEn;
  final int points;
  final int wins;
  final int colorIndex;

  String name(AppLanguage lang) => lang == AppLanguage.ar ? nameAr : nameEn;

  LeaderboardEntry copyWith({int? points, int? wins}) => LeaderboardEntry(
    id: id,
    nameAr: nameAr,
    nameEn: nameEn,
    points: points ?? this.points,
    wins: wins ?? this.wins,
    colorIndex: colorIndex,
  );
}

class ServiceRequest {
  const ServiceRequest({
    required this.id,
    required this.trackingCode,
    required this.serviceId,
    required this.serviceTitleAr,
    required this.serviceTitleEn,
    required this.requesterName,
    required this.contact,
    required this.description,
    required this.status,
    required this.createdAt,
    this.requirements = '',
    this.quotePrice,
    this.finalPrice,
    this.quoteDuration = '',
    this.couponCode,
    this.discountAmount = 0,
    this.adminNotes = '',
    this.clientFeedback = '',
    this.attachmentName,
    this.reviewRating,
    this.reviewComment,
  });

  final String id;
  final String trackingCode;
  final String serviceId;
  final String serviceTitleAr;
  final String serviceTitleEn;
  final String requesterName;
  final String contact;
  final String description;
  final RequestStatus status;
  final DateTime createdAt;
  final String requirements;
  final double? quotePrice;
  final double? finalPrice;
  final String quoteDuration;
  final String? couponCode;
  final double discountAmount;
  final String adminNotes;
  final String clientFeedback;
  final String? attachmentName;
  final int? reviewRating;
  final String? reviewComment;

  String serviceTitle(AppLanguage lang) =>
      lang == AppLanguage.ar ? serviceTitleAr : serviceTitleEn;

  ServiceRequest copyWith({
    RequestStatus? status,
    double? quotePrice,
    double? finalPrice,
    String? quoteDuration,
    String? adminNotes,
    String? clientFeedback,
    int? reviewRating,
    String? reviewComment,
  }) {
    return ServiceRequest(
      id: id,
      trackingCode: trackingCode,
      serviceId: serviceId,
      serviceTitleAr: serviceTitleAr,
      serviceTitleEn: serviceTitleEn,
      requesterName: requesterName,
      contact: contact,
      description: description,
      status: status ?? this.status,
      createdAt: createdAt,
      requirements: requirements,
      quotePrice: quotePrice ?? this.quotePrice,
      finalPrice: finalPrice ?? this.finalPrice,
      quoteDuration: quoteDuration ?? this.quoteDuration,
      couponCode: couponCode,
      discountAmount: discountAmount,
      adminNotes: adminNotes ?? this.adminNotes,
      clientFeedback: clientFeedback ?? this.clientFeedback,
      attachmentName: attachmentName,
      reviewRating: reviewRating ?? this.reviewRating,
      reviewComment: reviewComment ?? this.reviewComment,
    );
  }
}

class WorkspaceTask {
  const WorkspaceTask({
    required this.id,
    required this.title,
    required this.description,
    required this.assignee,
    required this.departmentId,
    required this.priority,
    required this.status,
    required this.dueDate,
    this.projectId,
  });

  final String id;
  final String title;
  final String description;
  final String assignee;
  final String departmentId;
  final TaskPriority priority;
  final TaskStatus status;
  final DateTime dueDate;
  final String? projectId;

  WorkspaceTask copyWith({
    String? title,
    String? description,
    String? assignee,
    TaskPriority? priority,
    TaskStatus? status,
    DateTime? dueDate,
  }) {
    return WorkspaceTask(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      assignee: assignee ?? this.assignee,
      departmentId: departmentId,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      dueDate: dueDate ?? this.dueDate,
      projectId: projectId,
    );
  }
}

class WorkspaceProject {
  const WorkspaceProject({
    required this.id,
    required this.title,
    required this.description,
    required this.departmentId,
    required this.progress,
    required this.status,
    required this.dueDate,
    required this.members,
    required this.colorIndex,
  });

  final String id;
  final String title;
  final String description;
  final String departmentId;
  final double progress;
  final String status;
  final DateTime dueDate;
  final List<String> members;
  final int colorIndex;

  WorkspaceProject copyWith({double? progress, String? status}) =>
      WorkspaceProject(
        id: id,
        title: title,
        description: description,
        departmentId: departmentId,
        progress: progress ?? this.progress,
        status: status ?? this.status,
        dueDate: dueDate,
        members: members,
        colorIndex: colorIndex,
      );
}

class ManagedFile {
  const ManagedFile({
    required this.id,
    required this.name,
    required this.kind,
    required this.sizeLabel,
    required this.departmentId,
    required this.uploadedBy,
    required this.date,
  });

  final String id;
  final String name;
  final FileKind kind;
  final String sizeLabel;
  final String departmentId;
  final String uploadedBy;
  final DateTime date;
}

class ActivityLog {
  const ActivityLog({
    required this.id,
    required this.actor,
    required this.actionAr,
    required this.actionEn,
    required this.target,
    required this.date,
    required this.tone,
  });

  final String id;
  final String actor;
  final String actionAr;
  final String actionEn;
  final String target;
  final DateTime date;
  final int tone;

  String action(AppLanguage lang) =>
      lang == AppLanguage.ar ? actionAr : actionEn;
}

class Coupon {
  const Coupon({
    required this.code,
    required this.discountType,
    required this.value,
    required this.expiresAt,
    this.serviceIds = const [],
    this.used = false,
    this.maxUses = 1,
    this.source = '',
  });

  final String code;
  final String discountType;
  final double value;
  final DateTime expiresAt;
  final List<String> serviceIds;
  final bool used;
  final int maxUses;
  final String source;

  bool get isPercent => discountType == 'percent';
  bool get isActive => !used && expiresAt.isAfter(DateTime.now());

  String get valueLabel => isPercent
      ? '${value.toStringAsFixed(0)}%'
      : '${value.toStringAsFixed(0)} SAR';

  Coupon copyWith({bool? used}) => Coupon(
    code: code,
    discountType: discountType,
    value: value,
    expiresAt: expiresAt,
    serviceIds: serviceIds,
    used: used ?? this.used,
    maxUses: maxUses,
    source: source,
  );
}

class AppNotification {
  const AppNotification({
    required this.id,
    required this.titleAr,
    required this.titleEn,
    required this.bodyAr,
    required this.bodyEn,
    required this.category,
    required this.date,
    this.isRead = false,
  });

  final String id;
  final String titleAr;
  final String titleEn;
  final String bodyAr;
  final String bodyEn;
  final String category;
  final DateTime date;
  final bool isRead;

  String title(AppLanguage lang) => lang == AppLanguage.ar ? titleAr : titleEn;
  String body(AppLanguage lang) => lang == AppLanguage.ar ? bodyAr : bodyEn;

  AppNotification copyWith({bool? isRead}) => AppNotification(
    id: id,
    titleAr: titleAr,
    titleEn: titleEn,
    bodyAr: bodyAr,
    bodyEn: bodyEn,
    category: category,
    date: date,
    isRead: isRead ?? this.isRead,
  );
}

class Review {
  const Review({
    required this.id,
    required this.reviewer,
    required this.serviceTitle,
    required this.rating,
    required this.comment,
    required this.isPublished,
    required this.date,
  });

  final String id;
  final String reviewer;
  final String serviceTitle;
  final int rating;
  final String comment;
  final bool isPublished;
  final DateTime date;

  Review copyWith({bool? isPublished}) => Review(
    id: id,
    reviewer: reviewer,
    serviceTitle: serviceTitle,
    rating: rating,
    comment: comment,
    isPublished: isPublished ?? this.isPublished,
    date: date,
  );
}

class UserRecord {
  const UserRecord({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.departmentId,
    required this.joinedAt,
    this.points = 0,
  });

  final String id;
  final String name;
  final String email;
  final UserRole role;
  final String departmentId;
  final DateTime joinedAt;
  final int points;

  UserRecord copyWith({UserRole? role}) => UserRecord(
    id: id,
    name: name,
    email: email,
    role: role ?? this.role,
    departmentId: departmentId,
    joinedAt: joinedAt,
    points: points,
  );
}

class SocialLink {
  const SocialLink({
    required this.platform,
    required this.url,
    this.handle = '',
  });

  final String platform;
  final String url;
  final String handle;
}

class UserProfile {
  const UserProfile({
    required this.name,
    required this.email,
    required this.role,
    required this.points,
    this.bio = '',
    this.skills = const [],
    this.departmentId,
  });

  final String name;
  final String email;
  final UserRole role;
  final int points;
  final String bio;
  final List<String> skills;
  final String? departmentId;
}

String localized(String ar, String en, AppLanguage lang) =>
    lang == AppLanguage.ar ? ar : en;

String tokenInitials(String name) {
  final clean = name.trim();
  if (clean.isEmpty) return '؟';
  final parts = clean.split(RegExp(r'\s+'));
  if (parts.length == 1) {
    return String.fromCharCodes(clean.runes.take(2));
  }
  return String.fromCharCodes([parts.first.runes.first, parts[1].runes.first]);
}
