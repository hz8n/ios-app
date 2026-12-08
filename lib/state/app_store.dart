import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/localization/l10n.dart';
import '../data/demo_data.dart';
import '../data/models.dart';

class AppStore extends ChangeNotifier {
  AppStore(this._prefs) {
    _seed();
    _restore();
    l10n = L10n(language);
  }

  final SharedPreferences _prefs;

  late L10n l10n;

  AppLanguage language = AppLanguage.ar;
  AppThemeMode themeMode = AppThemeMode.dark;
  bool notificationsEnabled = true;
  double fontScale = 1.0;
  bool highContrast = false;
  bool reducedMotion = false;

  UserRole role = UserRole.client;
  String userName = 'سارة العتيبي';
  String userEmail = 'sara@example.com';
  String userBio = 'أحب تحويل الأفكار الجميلة إلى تجارب رقمية.';
  List<String> userSkills = const ['Brand Strategy', 'Product', 'Coffee'];
  int userPoints = 340;
  String? userDepartmentId;

  Set<String> favoriteServiceIds = {};
  Set<String> favoriteProjectIds = {};

  late List<Department> departments;
  late List<TeamMember> team;
  late List<Service> services;
  late List<PortfolioProject> portfolio;
  late List<NewsItem> news;
  late List<FaqItem> faqs;
  late List<Quiz> officialQuizzes;
  late List<Quiz> practiceQuizzes;
  late List<LeaderboardEntry> leaderboard;
  late List<ServiceRequest> requests;
  late List<Coupon> coupons;
  late List<AppNotification> notifications;
  late List<WorkspaceTask> tasks;
  late List<WorkspaceProject> projects;
  late List<ManagedFile> files;
  late List<ActivityLog> logs;
  late List<Review> reviews;
  late List<UserRecord> users;

  List<SocialLink> socials = List.of(DemoData.socials);
  String websiteUrl = DemoData.websiteUrl;
  List<int> weeklyRequests = [4, 7, 5, 9, 6, 11, 8];

  String? pendingServiceId;

  void _seed() {
    departments = List.of(DemoData.departments);
    team = List.of(DemoData.team);
    services = List.of(DemoData.services);
    portfolio = List.of(DemoData.portfolio);
    news = List.of(DemoData.news);
    faqs = List.of(DemoData.faqs);
    officialQuizzes = List.of(DemoData.officialQuizzes);
    practiceQuizzes = List.of(DemoData.practiceQuizzes);
    leaderboard = List.of(DemoData.leaderboard);
    requests = List.of(DemoData.requests);
    coupons = List.of(DemoData.coupons);
    notifications = List.of(DemoData.notifications);
    tasks = List.of(DemoData.tasks);
    projects = List.of(DemoData.projects);
    files = List.of(DemoData.files);
    logs = List.of(DemoData.logs);
    reviews = List.of(DemoData.reviews);
    users = List.of(DemoData.users);
  }

  void _restore() {
    language = AppLanguage.fromCode(_prefs.getString('language'));
    themeMode = AppThemeMode.fromKey(_prefs.getString('theme'));
    notificationsEnabled = _prefs.getBool('notifications') ?? true;
    fontScale = (_prefs.getDouble('fontScale') ?? 1.0).clamp(0.85, 1.4);
    highContrast = _prefs.getBool('highContrast') ?? false;
    reducedMotion = _prefs.getBool('reducedMotion') ?? false;
    favoriteServiceIds = (_prefs.getStringList('favoriteServices') ?? const [])
        .toSet();
    favoriteProjectIds = (_prefs.getStringList('favoriteProjects') ?? const [])
        .toSet();

    final storedRole = _prefs.getString('role');
    if (storedRole != null) {
      role = UserRole.values.firstWhere(
        (r) => r.name == storedRole,
        orElse: () => UserRole.client,
      );
    }
    userName = _prefs.getString('userName') ?? _personaName(role);
    userEmail = _prefs.getString('userEmail') ?? _personaEmail(role);
    userBio = _prefs.getString('userBio') ?? userBio;
    userSkills = _prefs.getStringList('userSkills') ?? userSkills;
    userPoints = _prefs.getInt('userPoints') ?? _personaPoints(role);
    userDepartmentId =
        _prefs.getString('userDepartment') ?? _personaDepartment(role);
  }

  // ---------------------------------------------------------------------------
  // Session & profile
  // ---------------------------------------------------------------------------

  UserProfile get profile => UserProfile(
    name: userName,
    email: userEmail,
    role: role,
    points: userPoints,
    bio: userBio,
    skills: userSkills,
    departmentId: userDepartmentId,
  );

  bool get isSignedIn => role != UserRole.guest;
  bool get isStaff => role.isStaff;
  bool get isAdmin => role.isAdmin;

  String _personaName(UserRole value) => switch (value) {
    UserRole.guest => 'زائر',
    UserRole.client => 'سارة العتيبي',
    UserRole.member => 'جنى',
    UserRole.lead => 'ملك',
    UserRole.admin => 'رغد الخليفة',
  };

  String _personaEmail(UserRole value) => switch (value) {
    UserRole.guest => '',
    UserRole.client => 'sara@example.com',
    UserRole.member => 'jana@robotit.sa',
    UserRole.lead => 'malak@robotit.sa',
    UserRole.admin => 'raghad@robotit.sa',
  };

  int _personaPoints(UserRole value) => switch (value) {
    UserRole.guest => 0,
    UserRole.client => 340,
    UserRole.member => 860,
    UserRole.lead => 720,
    UserRole.admin => 980,
  };

  String? _personaDepartment(UserRole value) => switch (value) {
    UserRole.member => DemoData.progDev,
    UserRole.lead => DemoData.design,
    UserRole.admin => DemoData.progDev,
    _ => null,
  };

  Future<void> setRole(UserRole next) async {
    role = next;
    userName = _personaName(next);
    userEmail = _personaEmail(next);
    userPoints = _personaPoints(next);
    userDepartmentId = _personaDepartment(next);
    userBio = next.isStaff
        ? 'أصنع منتجات رقمية يحبها الناس.'
        : 'أحب تحويل الأفكار الجميلة إلى تجارب رقمية.';
    userSkills = next.isStaff
        ? const ['Product', 'Design', 'Execution']
        : const ['Brand Strategy', 'Product', 'Coffee'];
    _saveSession();
    notifyListeners();
  }

  Future<void> signOut() async {
    await setRole(UserRole.guest);
  }

  Future<void> updateProfile({
    required String name,
    required String bio,
    required List<String> skills,
  }) async {
    if (name.trim().isNotEmpty) userName = name.trim();
    userBio = bio.trim();
    userSkills = skills.where((s) => s.trim().isNotEmpty).toList();
    _saveSession();
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Preferences
  // ---------------------------------------------------------------------------

  Future<void> setLanguage(AppLanguage value) async {
    language = value;
    l10n = L10n(value);
    await _prefs.setString('language', value.code);
    notifyListeners();
  }

  Future<void> setThemeMode(AppThemeMode value) async {
    themeMode = value;
    await _prefs.setString('theme', value.key);
    notifyListeners();
  }

  Future<void> setNotificationsEnabled(bool value) async {
    notificationsEnabled = value;
    await _prefs.setBool('notifications', value);
    notifyListeners();
  }

  Future<void> setFontScale(double value) async {
    fontScale = value.clamp(0.85, 1.4);
    await _prefs.setDouble('fontScale', fontScale);
    notifyListeners();
  }

  Future<void> setHighContrast(bool value) async {
    highContrast = value;
    await _prefs.setBool('highContrast', value);
    notifyListeners();
  }

  Future<void> setReducedMotion(bool value) async {
    reducedMotion = value;
    await _prefs.setBool('reducedMotion', value);
    notifyListeners();
  }

  bool isServiceFavorite(String id) => favoriteServiceIds.contains(id);
  bool isProjectFavorite(String id) => favoriteProjectIds.contains(id);

  Future<void> toggleFavoriteService(String id) async {
    if (!favoriteServiceIds.remove(id)) {
      favoriteServiceIds.add(id);
    }
    await _prefs.setStringList('favoriteServices', favoriteServiceIds.toList());
    notifyListeners();
  }

  Future<void> toggleFavoriteProject(String id) async {
    if (!favoriteProjectIds.remove(id)) {
      favoriteProjectIds.add(id);
    }
    await _prefs.setStringList('favoriteProjects', favoriteProjectIds.toList());
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Requests
  // ---------------------------------------------------------------------------

  Service? serviceById(String id) {
    for (final service in services) {
      if (service.id == id) return service;
    }
    return null;
  }

  void setPendingService(String id) {
    pendingServiceId = id;
    notifyListeners();
  }

  String? consumePendingService() {
    final id = pendingServiceId;
    pendingServiceId = null;
    return id;
  }

  Future<ServiceRequest> submitRequest({
    required Service service,
    required String name,
    required String contact,
    required String description,
    required String requirements,
    required String notes,
    Coupon? coupon,
    String? attachmentName,
  }) async {
    final base = service.price ?? 0;
    final discount = coupon == null
        ? 0.0
        : (coupon.isPercent ? base * coupon.value / 100 : coupon.value);
    final request = ServiceRequest(
      id: DemoData.newId('req'),
      trackingCode: DemoData.newTrackingCode(),
      serviceId: service.id,
      serviceTitleAr: service.titleAr,
      serviceTitleEn: service.titleEn,
      requesterName: name.trim(),
      contact: contact.trim(),
      description: description.trim(),
      requirements: requirements.trim(),
      status: RequestStatus.newRequest,
      createdAt: DateTime.now(),
      couponCode: coupon?.code,
      discountAmount: discount,
      attachmentName: attachmentName,
    );
    requests.insert(0, request);
    if (coupon != null) {
      final index = coupons.indexWhere((c) => c.code == coupon.code);
      if (index != -1) {
        coupons[index] = coupons[index].copyWith(used: true);
      }
    }
    weeklyRequests[weeklyRequests.length - 1] += 1;
    _notify(
      titleAr: 'تم استلام طلبك',
      titleEn: 'Request received',
      bodyAr: 'طلبك ${request.trackingCode} وصلنا، وسيتواصل معك الفريق قريبًا.',
      bodyEn:
          'Your request ${request.trackingCode} is in. The team will reach out soon.',
      category: 'requests',
    );
    _addLog(
      actionAr: 'أرسلت طلب خدمة جديد',
      actionEn: 'submitted a new service request',
      target: request.trackingCode,
      tone: 0,
    );
    notifyListeners();
    return request;
  }

  Coupon? validateCoupon(String code, String? serviceId) {
    final clean = code.trim().toUpperCase();
    for (final coupon in coupons) {
      if (coupon.code.toUpperCase() != clean) continue;
      if (!coupon.isActive) return null;
      if (coupon.serviceIds.isNotEmpty &&
          serviceId != null &&
          !coupon.serviceIds.contains(serviceId)) {
        return null;
      }
      return coupon;
    }
    return null;
  }

  void approveQuote(String requestId) {
    _updateRequest(
      requestId,
      (request) => request.copyWith(
        status: RequestStatus.inProgress,
        finalPrice: request.quotePrice,
      ),
    );
    _addLog(
      actionAr: 'وافقت على عرض السعر',
      actionEn: 'approved a quote',
      target: requestId,
      tone: 3,
    );
  }

  void declineQuote(String requestId) {
    _updateRequest(
      requestId,
      (request) => request.copyWith(status: RequestStatus.cancelled),
    );
    _addLog(
      actionAr: 'ألغت طلب الخدمة',
      actionEn: 'cancelled a service request',
      target: requestId,
      tone: 6,
    );
  }

  void requestRevision(String requestId, String feedback) {
    _updateRequest(
      requestId,
      (request) => request.copyWith(
        status: RequestStatus.needsRevision,
        clientFeedback: feedback,
      ),
    );
    _addLog(
      actionAr: 'طلبت تعديلًا على التسليم',
      actionEn: 'requested a revision',
      target: requestId,
      tone: 4,
    );
  }

  void completeRequest(String requestId) {
    _updateRequest(
      requestId,
      (request) => request.copyWith(status: RequestStatus.completed),
    );
    _addLog(
      actionAr: 'أكملت تسليم الطلب',
      actionEn: 'marked a request as completed',
      target: requestId,
      tone: 1,
    );
  }

  void updateRequestStatus(
    String requestId,
    RequestStatus status, {
    double? quotePrice,
    String? quoteDuration,
    String? adminNotes,
  }) {
    _updateRequest(
      requestId,
      (request) => request.copyWith(
        status: status,
        quotePrice: quotePrice,
        finalPrice: status == RequestStatus.completed
            ? (request.finalPrice ?? quotePrice ?? request.quotePrice)
            : request.finalPrice,
        quoteDuration: quoteDuration,
        adminNotes: adminNotes,
      ),
    );
    _addLog(
      actionAr: 'حدّثت حالة طلب',
      actionEn: 'updated a request status',
      target: requestId,
      tone: 0,
    );
  }

  void submitReview(String requestId, int rating, String comment) {
    final index = requests.indexWhere((r) => r.id == requestId);
    if (index == -1) return;
    final request = requests[index];
    requests[index] = request.copyWith(
      reviewRating: rating,
      reviewComment: comment,
    );
    reviews.insert(
      0,
      Review(
        id: DemoData.newId('rev'),
        reviewer: userName,
        serviceTitle: request.serviceTitle(language),
        rating: rating,
        comment: comment.trim(),
        isPublished: false,
        date: DateTime.now(),
      ),
    );
    _addLog(
      actionAr: 'أضافت تقييمًا للخدمة',
      actionEn: 'left a service review',
      target: request.trackingCode,
      tone: 1,
    );
    notifyListeners();
  }

  void _updateRequest(
    String requestId,
    ServiceRequest Function(ServiceRequest) update,
  ) {
    final index = requests.indexWhere((r) => r.id == requestId);
    if (index == -1) return;
    requests[index] = update(requests[index]);
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Competitions
  // ---------------------------------------------------------------------------

  QuizOutcome submitQuiz(Quiz quiz, Map<String, int> answers) {
    var score = 0;
    var correct = 0;
    for (final question in quiz.questions) {
      if (answers[question.id] == question.correctIndex) {
        correct += 1;
        score += question.points;
      }
    }
    final passed = quiz.isOfficial && score >= quiz.passingPoints;
    Coupon? wonCoupon;

    if (quiz.isOfficial) {
      final index = officialQuizzes.indexWhere((q) => q.id == quiz.id);
      if (index != -1) {
        officialQuizzes[index] = officialQuizzes[index].copyWith(
          attemptsUsed: officialQuizzes[index].attemptsUsed + 1,
        );
      }

      final alreadyWon = coupons.any(
        (coupon) => coupon.source == quiz.id && coupon.isActive,
      );
      if (passed && !alreadyWon) {
        wonCoupon = Coupon(
          code:
              'ROBOT${quiz.prizePercent.toInt()}-${DateTime.now().millisecondsSinceEpoch % 9000 + 1000}',
          discountType: 'percent',
          value: quiz.prizePercent,
          expiresAt: DateTime.now().add(const Duration(days: 14)),
          source: quiz.id,
        );
        coupons.insert(0, wonCoupon);
        userPoints += score;
        _upsertMyPoints(userName, score, won: true);
        _notify(
          titleAr: 'كوبون جديد في حسابك',
          titleEn: 'A new coupon is waiting',
          bodyAr:
              'مبروك! ربحت خصم ${quiz.prizePercent.toInt()}% على خدمات ROBOT IT.',
          bodyEn:
              'Congrats! You earned ${quiz.prizePercent.toInt()}% off ROBOT IT services.',
          category: 'coupons',
        );
      } else if (score > 0) {
        userPoints += score;
        _upsertMyPoints(userName, score, won: false);
      }
      _addLog(
        actionAr: 'شارك في مسابقة',
        actionEn: 'entered a competition',
        target: quiz.title(language),
        tone: 4,
      );
    }

    _saveSession();
    notifyListeners();
    return QuizOutcome(
      score: score,
      correct: correct,
      total: quiz.questions.length,
      passed: passed,
      coupon: wonCoupon,
    );
  }

  void _upsertMyPoints(String name, int score, {required bool won}) {
    final index = leaderboard.indexWhere((entry) => entry.id == 'me');
    if (index == -1) {
      leaderboard.add(
        LeaderboardEntry(
          id: 'me',
          nameAr: name,
          nameEn: name,
          points: score,
          wins: won ? 1 : 0,
          colorIndex: 7,
        ),
      );
      return;
    }
    final current = leaderboard[index];
    leaderboard[index] = current.copyWith(
      points: current.points + score,
      wins: current.wins + (won ? 1 : 0),
    );
    leaderboard.sort((a, b) => b.points.compareTo(a.points));
  }

  // ---------------------------------------------------------------------------
  // Workspace
  // ---------------------------------------------------------------------------

  void addTask({
    required String title,
    required String description,
    required String assignee,
    required String departmentId,
    required TaskPriority priority,
    required TaskStatus status,
    required DateTime dueDate,
  }) {
    tasks.insert(
      0,
      WorkspaceTask(
        id: DemoData.newId('task'),
        title: title.trim(),
        description: description.trim(),
        assignee: assignee,
        departmentId: departmentId,
        priority: priority,
        status: status,
        dueDate: dueDate,
      ),
    );
    _addLog(
      actionAr: 'أنشأ مهمة جديدة',
      actionEn: 'created a new task',
      target: title,
      tone: 0,
    );
    notifyListeners();
  }

  void updateTaskStatus(String taskId, TaskStatus status) {
    final index = tasks.indexWhere((task) => task.id == taskId);
    if (index == -1) return;
    tasks[index] = tasks[index].copyWith(status: status);
    _addLog(
      actionAr: 'حدّث حالة مهمة',
      actionEn: 'updated a task status',
      target: tasks[index].title,
      tone: 1,
    );
    notifyListeners();
  }

  void updateProjectProgress(String projectId, double progress) {
    final index = projects.indexWhere((project) => project.id == projectId);
    if (index == -1) return;
    projects[index] = projects[index].copyWith(
      progress: progress.clamp(0, 1),
      status: progress >= 1 ? 'completed' : 'active',
    );
    _addLog(
      actionAr: 'حدّث تقدم مشروع',
      actionEn: 'updated project progress',
      target: projects[index].title,
      tone: 2,
    );
    notifyListeners();
  }

  void addFile({
    required String name,
    required FileKind kind,
    required String departmentId,
  }) {
    files.insert(
      0,
      ManagedFile(
        id: DemoData.newId('file'),
        name: name.trim(),
        kind: kind,
        sizeLabel: '1.2 MB',
        departmentId: departmentId,
        uploadedBy: userName,
        date: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Admin
  // ---------------------------------------------------------------------------

  Future<void> saveService(Service service) async {
    final index = services.indexWhere((item) => item.id == service.id);
    if (index == -1) {
      services.add(service);
    } else {
      services[index] = service;
    }
    _addLog(
      actionAr: 'حفظت خدمة',
      actionEn: 'saved a service',
      target: service.title(language),
      tone: 2,
    );
    notifyListeners();
  }

  void deleteService(String id) {
    services.removeWhere((service) => service.id == id);
    _addLog(
      actionAr: 'حذفت خدمة',
      actionEn: 'deleted a service',
      target: id,
      tone: 6,
    );
    notifyListeners();
  }

  void savePortfolio(PortfolioProject project) {
    final index = portfolio.indexWhere((item) => item.id == project.id);
    if (index == -1) {
      portfolio.insert(0, project);
    } else {
      portfolio[index] = project;
    }
    _addLog(
      actionAr: 'حفظت عملًا جديدًا',
      actionEn: 'saved a portfolio project',
      target: project.title(language),
      tone: 2,
    );
    notifyListeners();
  }

  void deletePortfolio(String id) {
    portfolio.removeWhere((project) => project.id == id);
    favoriteProjectIds.remove(id);
    _addLog(
      actionAr: 'حذفت عملًا من المكتبة',
      actionEn: 'deleted a portfolio project',
      target: id,
      tone: 6,
    );
    notifyListeners();
  }

  void saveNews(NewsItem item) {
    final index = news.indexWhere((entry) => entry.id == item.id);
    if (index == -1) {
      news.insert(0, item);
    } else {
      news[index] = item;
    }
    _addLog(
      actionAr: 'نشرت خبرًا',
      actionEn: 'published a news post',
      target: item.title(language),
      tone: 3,
    );
    notifyListeners();
  }

  void deleteNews(String id) {
    news.removeWhere((item) => item.id == id);
    notifyListeners();
  }

  void saveCoupon(Coupon coupon) {
    if (coupons.any((item) => item.code == coupon.code)) {
      final index = coupons.indexWhere((item) => item.code == coupon.code);
      coupons[index] = coupon;
    } else {
      coupons.insert(0, coupon);
    }
    _addLog(
      actionAr: 'أنشأت كوبونًا',
      actionEn: 'created a coupon',
      target: coupon.code,
      tone: 4,
    );
    notifyListeners();
  }

  void updateUserRole(String userId, UserRole nextRole) {
    final index = users.indexWhere((user) => user.id == userId);
    if (index == -1) return;
    users[index] = users[index].copyWith(role: nextRole);
    _addLog(
      actionAr: 'حدّثت دور مستخدم',
      actionEn: 'updated a user role',
      target: users[index].name,
      tone: 0,
    );
    notifyListeners();
  }

  void moderateReview(String reviewId, bool published) {
    final index = reviews.indexWhere((review) => review.id == reviewId);
    if (index == -1) return;
    reviews[index] = reviews[index].copyWith(isPublished: published);
    notifyListeners();
  }

  void markNotificationRead(String id) {
    final index = notifications.indexWhere((item) => item.id == id);
    if (index == -1) return;
    notifications[index] = notifications[index].copyWith(isRead: true);
    notifyListeners();
  }

  void markAllNotificationsRead() {
    notifications = notifications
        .map((item) => item.copyWith(isRead: true))
        .toList();
    notifyListeners();
  }

  void sendNotification({
    required String titleAr,
    required String titleEn,
    required String bodyAr,
    required String bodyEn,
    required String category,
  }) {
    notifications.insert(
      0,
      AppNotification(
        id: DemoData.newId('notif'),
        titleAr: titleAr,
        titleEn: titleEn,
        bodyAr: bodyAr,
        bodyEn: bodyEn,
        category: category,
        date: DateTime.now(),
      ),
    );
    _addLog(
      actionAr: 'أرسلت إشعارًا',
      actionEn: 'sent a notification',
      target: titleAr,
      tone: 3,
    );
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Derived admin stats
  // ---------------------------------------------------------------------------

  int get newRequestsCount =>
      requests.where((r) => r.status == RequestStatus.newRequest).length;

  int get clientsCount =>
      users.where((user) => user.role == UserRole.client).length;

  int get activeProjectsCount =>
      projects.where((project) => project.status == 'active').length;

  double get averageRating {
    final published = reviews.where((review) => review.isPublished).toList();
    if (published.isEmpty) return 0;
    final total = published.fold<int>(0, (sum, review) => sum + review.rating);
    return total / published.length;
  }

  int get unreadNotificationsCount =>
      notifications.where((item) => !item.isRead).length;

  List<Service> get favoriteServices => services
      .where((service) => favoriteServiceIds.contains(service.id))
      .toList();

  List<PortfolioProject> get favoriteProjects => portfolio
      .where((project) => favoriteProjectIds.contains(project.id))
      .toList();

  String get departmentName {
    if (userDepartmentId == null) return '';
    return departments
        .firstWhere(
          (dept) => dept.id == userDepartmentId,
          orElse: () => departments.first,
        )
        .name(language);
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  void _notify({
    required String titleAr,
    required String titleEn,
    required String bodyAr,
    required String bodyEn,
    required String category,
  }) {
    notifications.insert(
      0,
      AppNotification(
        id: DemoData.newId('notif'),
        titleAr: titleAr,
        titleEn: titleEn,
        bodyAr: bodyAr,
        bodyEn: bodyEn,
        category: category,
        date: DateTime.now(),
      ),
    );
  }

  void _addLog({
    required String actionAr,
    required String actionEn,
    required String target,
    required int tone,
  }) {
    logs.insert(
      0,
      ActivityLog(
        id: DemoData.newId('log'),
        actor: userName,
        actionAr: actionAr,
        actionEn: actionEn,
        target: target,
        date: DateTime.now(),
        tone: tone,
      ),
    );
  }

  void _saveSession() {
    _prefs.setString('role', role.name);
    _prefs.setString('userName', userName);
    _prefs.setString('userEmail', userEmail);
    _prefs.setString('userBio', userBio);
    _prefs.setStringList('userSkills', userSkills);
    _prefs.setInt('userPoints', userPoints);
    if (userDepartmentId != null) {
      _prefs.setString('userDepartment', userDepartmentId!);
    } else {
      _prefs.remove('userDepartment');
    }
  }
}
