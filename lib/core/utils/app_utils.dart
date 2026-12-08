import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../data/models.dart';
import '../theme/app_colors.dart';

abstract final class AppUtils {
  static IconData serviceIcon(String key) => switch (key) {
    'palette' => Icons.palette_rounded,
    'design_services' => Icons.design_services_rounded,
    'web' => Icons.language_rounded,
    'android' => Icons.phone_android_rounded,
    'code' => Icons.code_rounded,
    'sports_esports' => Icons.sports_esports_rounded,
    'share' => Icons.share_rounded,
    'campaign' => Icons.campaign_rounded,
    'branding' => Icons.auto_awesome_rounded,
    _ => Icons.auto_awesome_rounded,
  };

  static IconData departmentIcon(String key) => switch (key) {
    'code' => Icons.terminal_rounded,
    'palette' => Icons.palette_rounded,
    'campaign' => Icons.campaign_rounded,
    _ => Icons.groups_rounded,
  };

  static IconData categoryIcon(CompetitionCategory category) =>
      switch (category) {
        CompetitionCategory.techTrivia => Icons.psychology_rounded,
        CompetitionCategory.mcq => Icons.checklist_rounded,
        CompetitionCategory.logic => Icons.extension_rounded,
        CompetitionCategory.coding => Icons.code_rounded,
        CompetitionCategory.bugHunt => Icons.bug_report_rounded,
        CompetitionCategory.speed => Icons.bolt_rounded,
        CompetitionCategory.weekly => Icons.calendar_view_week_rounded,
        CompetitionCategory.monthly => Icons.calendar_month_rounded,
      };

  static IconData newsIcon(NewsCategory category) => switch (category) {
    NewsCategory.news => Icons.newspaper_rounded,
    NewsCategory.project => Icons.rocket_launch_rounded,
    NewsCategory.service => Icons.design_services_rounded,
    NewsCategory.achievement => Icons.emoji_events_rounded,
    NewsCategory.offer => Icons.local_offer_rounded,
    NewsCategory.competition => Icons.sports_esports_rounded,
    NewsCategory.important => Icons.priority_high_rounded,
  };

  static IconData fileIcon(FileKind kind) => switch (kind) {
    FileKind.document => Icons.description_rounded,
    FileKind.design => Icons.draw_rounded,
    FileKind.image => Icons.image_rounded,
    FileKind.code => Icons.code_rounded,
    FileKind.video => Icons.movie_rounded,
    FileKind.archive => Icons.folder_zip_rounded,
  };

  static IconData socialIcon(String platform) => switch (platform) {
    'instagram' => Icons.camera_alt_rounded,
    'x' => Icons.alternate_email_rounded,
    'tiktok' => Icons.music_note_rounded,
    'linkedin' => Icons.work_rounded,
    'youtube' => Icons.play_circle_fill_rounded,
    'snapchat' => Icons.bolt_rounded,
    'facebook' => Icons.facebook_rounded,
    'email' => Icons.mail_rounded,
    _ => Icons.public_rounded,
  };

  static LinearGradient toneGradient(int index) {
    final colors =
        AppColors.coverGradients[index % AppColors.coverGradients.length];
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: colors,
    );
  }

  static Color toneColor(int index) =>
      AppColors.coverGradients[index % AppColors.coverGradients.length].first;

  static Color statusColor(RequestStatus status) => switch (status) {
    RequestStatus.newRequest => AppColors.blue,
    RequestStatus.inReview => AppColors.cyan,
    RequestStatus.awaitingApproval => AppColors.amber,
    RequestStatus.inProgress => AppColors.primaryBright,
    RequestStatus.needsRevision => AppColors.rose,
    RequestStatus.completed => AppColors.emerald,
    RequestStatus.cancelled => AppColors.textFaint,
  };

  static Color taskColor(TaskStatus status) => switch (status) {
    TaskStatus.todo => AppColors.blue,
    TaskStatus.inProgress => AppColors.primaryBright,
    TaskStatus.review => AppColors.amber,
    TaskStatus.revision => AppColors.rose,
    TaskStatus.done => AppColors.emerald,
  };

  static Color priorityColor(TaskPriority priority) => switch (priority) {
    TaskPriority.low => AppColors.emerald,
    TaskPriority.medium => AppColors.cyan,
    TaskPriority.high => AppColors.amber,
    TaskPriority.urgent => AppColors.rose,
  };

  static Color roleColor(UserRole role) => switch (role) {
    UserRole.guest => AppColors.textMuted,
    UserRole.client => AppColors.cyan,
    UserRole.member => AppColors.primaryBright,
    UserRole.lead => AppColors.amber,
    UserRole.admin => AppColors.pink,
  };

  static IconData roleIcon(UserRole role) => switch (role) {
    UserRole.guest => Icons.person_outline_rounded,
    UserRole.client => Icons.workspace_premium_rounded,
    UserRole.member => Icons.groups_rounded,
    UserRole.lead => Icons.stars_rounded,
    UserRole.admin => Icons.admin_panel_settings_rounded,
  };

  static String number(int value) {
    final digits = value.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }

  static String price(double? value, String currency) {
    if (value == null) return '';
    final whole = value.round();
    return '${number(whole)} $currency';
  }

  static String initials(String name) => tokenInitials(name);

  static Future<bool> openUrl(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return false;
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }
}
