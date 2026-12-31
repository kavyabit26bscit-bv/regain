import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../data/platform_catalog.dart';
import '../data/recovery_templates.dart';
import '../models/lock_reason.dart';
import '../models/platform_template.dart';
import '../models/recovery_case.dart';
import '../providers/regain_id_controller.dart';
import '../routes/app_routes.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_entrance.dart';
import '../widgets/case_card.dart';
import '../widgets/platform_avatar.dart';
import '../widgets/recovery_progress_bar.dart';
import '../widgets/regain_id_logo.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    required this.controller,
    required this.onStartRecovery,
    required this.onPlatformTap,
    required this.onProblemTap,
    required this.onCategoryTap,
    required this.onOpenCases,
  });

  final RegainIdController controller;
  final VoidCallback onStartRecovery;
  final ValueChanged<PlatformTemplate> onPlatformTap;
  final ValueChanged<LockReason> onProblemTap;
  final ValueChanged<PlatformCategory> onCategoryTap;
  final VoidCallback onOpenCases;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchScope = 'all'; // 'all', 'accounts', 'cases', 'guides'

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _showGuideSheet(GuideArticle article) async {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final accent = article.isWarning ? AppTheme.danger : colors.primary;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: accent.withValues(alpha: 0.14),
                    child: Icon(
                      article.isWarning
                          ? Icons.warning_amber_rounded
                          : Icons.menu_book_rounded,
                      color: accent,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          article.title,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          article.subtitle,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ...article.points.map(
                (point) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: accent,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          point,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Got it'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showAppealTemplateSheet(AppealTemplateItem tpl) async {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tpl.title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                tpl.scenario,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHighest.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: SelectableText(
                  tpl.body,
                  style: theme.textTheme.bodySmall?.copyWith(height: 1.45),
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () async {
                    final messenger = ScaffoldMessenger.of(this.context);
                    await Clipboard.setData(ClipboardData(text: tpl.body));
                    if (!context.mounted) {
                      return;
                    }
                    Navigator.of(context).pop();
                    messenger.showSnackBar(
                      SnackBar(content: Text('${tpl.title} copied.')),
                    );
                  },
                  icon: const Icon(Icons.copy_rounded, size: 18),
                  label: const Text('Copy template'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _greetingPrefix() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Good morning';
    }
    if (hour < 17) {
      return 'Good afternoon';
    }
    return 'Good evening';
  }

  String _welcomeTitle() {
    final fullName = widget.controller.currentUser?.fullName.trim() ?? '';
    if (fullName.isEmpty) {
      return _greetingPrefix();
    }
    final firstName = fullName.split(RegExp(r'\s+')).first;
    return '${_greetingPrefix()}, $firstName';
  }

  String _userInitials() {
    final fullName = widget.controller.currentUser?.fullName.trim() ?? '';
    if (fullName.isEmpty) {
      return 'ID';
    }
    final parts = fullName.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final query = _searchController.text.trim().toLowerCase();
    final isSearching = query.isNotEmpty;

    final matchedCases = isSearching
        ? widget.controller.cases.where((item) {
            return item.platformName.toLowerCase().contains(query) ||
                item.accountLabel.toLowerCase().contains(query) ||
                item.maskedHint.toLowerCase().contains(query) ||
                item.lockReason.label.toLowerCase().contains(query);
          }).toList()
        : widget.controller.cases
            .where((item) => item.status != CaseStatus.recovered)
            .take(3)
            .toList();

    const featuredIds = <String>[
      'google',
      'instagram',
      'facebook',
      'whatsapp',
      'snapchat',
    ];
    final featuredCategories = featuredIds
        .map(PlatformCatalog.byId)
        .toList();
    final morePlatforms = PlatformCatalog.platforms
        .where((p) => !featuredIds.contains(p.id) && p.id != 'custom')
        .toList();

    final matchedPlatforms = isSearching
        ? PlatformCatalog.platforms.where((platform) {
            return platform.name.toLowerCase().contains(query) ||
                platform.officialDomain.toLowerCase().contains(query) ||
                platform.category.label.toLowerCase().contains(query);
          }).toList()
        : morePlatforms;

    final matchedProblemGuides = isSearching
        ? LockReason.values.where((reason) {
            final guide = RecoveryTemplates.simpleGuideFor(reason);
            return reason.label.toLowerCase().contains(query) ||
                reason.description.toLowerCase().contains(query) ||
                guide.quickTip.toLowerCase().contains(query) ||
                guide.steps.any(
                  (s) =>
                      s.title.toLowerCase().contains(query) ||
                      s.summary.toLowerCase().contains(query),
                );
          }).toList()
        : const <LockReason>[];

    final matchedArticles = isSearching
        ? RecoveryTemplates.guideArticles.where((article) {
            return article.title.toLowerCase().contains(query) ||
                article.subtitle.toLowerCase().contains(query) ||
                article.category.toLowerCase().contains(query) ||
                article.points.any((p) => p.toLowerCase().contains(query));
          }).toList()
        : const <GuideArticle>[];

    final matchedTemplates = isSearching
        ? RecoveryTemplates.appealLibrary.where((tpl) {
            return tpl.title.toLowerCase().contains(query) ||
                tpl.scenario.toLowerCase().contains(query) ||
                tpl.body.toLowerCase().contains(query);
          }).toList()
        : const <AppealTemplateItem>[];

    final readinessPercent = (widget.controller.overallProgress * 100).round();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        children: [
          // Brand + Personalized Welcome Header
          Row(
            children: [
              const RegainIdLogo(size: 44, showGlow: false),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppConstants.appName,
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w900,
                        color: colors.primary,
                        letterSpacing: 0.3,
                      ),
                    ),
                    Text(
                      _welcomeTitle(),
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.4,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                tooltip: theme.brightness == Brightness.dark
                    ? 'Switch to light mode'
                    : 'Switch to dark mode',
                style: IconButton.styleFrom(
                  backgroundColor: colors.primaryContainer,
                  foregroundColor: colors.primary,
                  minimumSize: const Size(42, 42),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () => widget.controller.toggleThemeMode(
                  currentlyDark: theme.brightness == Brightness.dark,
                ),
                icon: Icon(
                  theme.brightness == Brightness.dark
                      ? Icons.light_mode_outlined
                      : Icons.dark_mode_outlined,
                  size: 21,
                ),
              ),
              const SizedBox(width: 8),
              Stack(
                clipBehavior: Clip.none,
                children: [
                  IconButton.filledTonal(
                    tooltip: 'Task notifications',
                    style: IconButton.styleFrom(
                      backgroundColor: colors.primaryContainer,
                      foregroundColor: colors.primary,
                      minimumSize: const Size(42, 42),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () => AppRoutes.openNotifications(
                      context,
                      controller: widget.controller,
                      onResumeWizard: widget.onStartRecovery,
                    ),
                    icon: const Icon(Icons.notifications_outlined, size: 22),
                  ),
                  if (widget.controller.unreadNotificationsCount > 0)
                    Positioned(
                      right: -2,
                      top: -2,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.danger,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: theme.scaffoldBackgroundColor,
                            width: 1.5,
                          ),
                        ),
                        child: Text(
                          '${widget.controller.unreadNotificationsCount}',
                          style: const TextStyle(
                            color: AppTheme.pureWhite,
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 8),
              InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => AppRoutes.openProfile(
                  context,
                  controller: widget.controller,
                  onResumeWizard: widget.onStartRecovery,
                  onStartPlatformRecovery: widget.onPlatformTap,
                ),
                child: Tooltip(
                  message: 'Open profile',
                  child: Container(
                    width: 42,
                    height: 42,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppTheme.obsidian,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppTheme.electricBlue.withValues(alpha: 0.5),
                        width: 1.3,
                      ),
                    ),
                    child: Text(
                      _userInitials(),
                      style: const TextStyle(
                        color: AppTheme.pureWhite,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Welcome back! Search a platform or track your locked-account recovery plans.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 16),
          // Search Bar
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.obsidian.withValues(
                    alpha: theme.brightness == Brightness.dark ? 0.25 : 0.05,
                  ),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search accounts, cases, or recovery guides...',
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: colors.primary,
                ),
                suffixIcon: isSearching
                    ? IconButton(
                        tooltip: 'Clear search',
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchScope = 'all');
                        },
                        icon: const Icon(Icons.close_rounded, size: 20),
                      )
                    : Container(
                        margin: const EdgeInsets.all(8),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: colors.primaryContainer,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.shield_outlined,
                          size: 16,
                          color: colors.primary,
                        ),
                      ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          if (isSearching) ...[
            _buildSearchResults(
              context,
              query: _searchController.text.trim(),
              matchedPlatforms: matchedPlatforms,
              matchedCases: matchedCases,
              matchedProblemGuides: matchedProblemGuides,
              matchedArticles: matchedArticles,
              matchedTemplates: matchedTemplates,
            ),
          ] else ...[
            // Hero Banner
            FadeSlideIn(
              child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppTheme.obsidian,
                    Color(0xFF0F2557),
                    AppTheme.royalBlue,
                  ],
                ),
                borderRadius: BorderRadius.circular(26),
                border: Border.all(
                  color: AppTheme.electricBlue.withValues(alpha: 0.35),
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.obsidian.withValues(alpha: 0.24),
                    blurRadius: 24,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.pureWhite.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: AppTheme.pureWhite.withValues(alpha: 0.22),
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.shield_rounded,
                          size: 13,
                          color: Color(0xFF93C5FD),
                        ),
                        SizedBox(width: 6),
                        Text(
                          'LOCKED OUT? START HERE',
                          style: TextStyle(
                            color: AppTheme.pureWhite,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.9,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Build a safe, step-by-step recovery plan in minutes',
                    style: TextStyle(
                      color: AppTheme.pureWhite,
                      fontSize: 22,
                      height: 1.22,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.4,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Pick your platform, log what proofs you have, and get a tailored checklist plus appeal draft—100% offline.',
                    style: TextStyle(
                      color: Color(0xFFDBEAFE),
                      fontSize: 13.5,
                      height: 1.42,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      FilledButton.icon(
                        onPressed: widget.onStartRecovery,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppTheme.pureWhite,
                          foregroundColor: AppTheme.obsidian,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 13,
                          ),
                        ),
                        icon: const Icon(Icons.add_moderator_rounded, size: 19),
                        label: const Text(
                          'Start recovery',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: widget.onOpenCases,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.pureWhite,
                          side: BorderSide(
                            color: AppTheme.pureWhite.withValues(alpha: 0.4),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 13,
                          ),
                        ),
                        icon: const Icon(Icons.folder_open_rounded, size: 18),
                        label: const Text('View cases'),
                      ),
                    ],
                  ),
                ],
              ),
              ),
            ),
            const SizedBox(height: 18),
            // Metrics Row
            FadeSlideIn(
              delay: const Duration(milliseconds: 55),
              child: Row(
              children: [
                Expanded(
                  child: _MetricTile(
                    label: 'Active cases',
                    value: '${widget.controller.activeCasesCount}',
                    icon: Icons.pending_actions_rounded,
                    accent: AppTheme.info,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _MetricTile(
                    label: 'Urgent',
                    value: '${widget.controller.urgentCasesCount}',
                    icon: Icons.priority_high_rounded,
                    accent: AppTheme.danger,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _MetricTile(
                    label: 'Avg progress',
                    value: '$readinessPercent%',
                    icon: Icons.insights_rounded,
                    accent: AppTheme.success,
                  ),
                ),
              ],
              ),
            ),
            if (widget.controller.cases.isNotEmpty) ...[
              const SizedBox(height: 14),
              FadeSlideIn(
                delay: const Duration(milliseconds: 100),
                child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: RecoveryProgressBar(
                    title: 'Recovery progress',
                    progress: widget.controller.overallProgress,
                    completedTasks: widget.controller.totalCompletedSteps,
                    totalTasks: widget.controller.totalStepsCount,
                    height: 11,
                    showMilestones: true,
                    subtitle:
                        '${widget.controller.totalCompletedSteps} of ${widget.controller.totalStepsCount} tasks completed across ${widget.controller.cases.length} case${widget.controller.cases.length == 1 ? '' : 's'}',
                  ),
                ),
                ),
              ),
            ],
            const SizedBox(height: 22),
            // Featured Recovery Categories (Gmail, Instagram, Facebook, WhatsApp, Snapchat)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Recovery categories',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                TextButton(
                  onPressed: () => AppRoutes.openOfficialLinks(
                    context,
                    onStartRecovery: widget.onPlatformTap,
                  ),
                  child: const Text('Official links'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            LayoutBuilder(
              builder: (context, constraints) {
                const gap = 10.0;
                final halfWidth = (constraints.maxWidth - gap) / 2;
                return Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: featuredCategories.asMap().entries.map((entry) {
                    final index = entry.key;
                    final platform = entry.value;
                    final isFullWidth = index == featuredCategories.length - 1;
                    final displayName = platform.id == 'google'
                        ? 'Gmail'
                        : platform.name;
                    final subtitle = platform.id == 'google'
                        ? 'Google Mail'
                        : platform.category.label;
                    return SizedBox(
                      width: isFullWidth ? constraints.maxWidth : halfWidth,
                      child: Card(
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => widget.onPlatformTap(platform),
                          child: Padding(
                            padding: const EdgeInsets.all(13),
                            child: Row(
                              children: [
                                PlatformAvatar(
                                  platform: platform,
                                  size: 40,
                                  iconSize: 20,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        displayName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style:
                                            theme.textTheme.titleSmall?.copyWith(
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      Text(
                                        isFullWidth
                                            ? '$subtitle · ${platform.officialDomain}'
                                            : subtitle,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style:
                                            theme.textTheme.labelSmall?.copyWith(
                                          color: colors.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (isFullWidth)
                                  Icon(
                                    Icons.arrow_forward_ios_rounded,
                                    size: 15,
                                    color: colors.primary,
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
            const SizedBox(height: 22),
            // Common Account Problems
            Text(
              'Common account problems',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            ...[
              (LockReason.forgotPassword, AppTheme.royalBlue),
              (LockReason.compromisedAccount, AppTheme.danger),
              (LockReason.lockedAccount, AppTheme.warning),
            ].map((entry) {
              final reason = entry.$1;
              final accent = entry.$2;
              final isDark = theme.brightness == Brightness.dark;
              final fg = isDark
                  ? Color.lerp(accent, Colors.white, 0.35)!
                  : accent;
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  onTap: () => AppRoutes.openProblemInstructions(
                    context,
                    reason: reason,
                    onStartRecovery: widget.onProblemTap,
                  ),
                  leading: Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: isDark ? 0.22 : 0.11),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(reason.icon, color: fg, size: 22),
                  ),
                  title: Text(
                    reason.label,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  subtitle: Text(
                    reason.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 15,
                    color: colors.primary,
                  ),
                ),
              );
            }),
            const SizedBox(height: 14),
            // More Platforms Strip
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'More platforms',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                TextButton(
                  onPressed: widget.onStartRecovery,
                  child: const Text('Browse all'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 106,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: matchedPlatforms.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final platform = matchedPlatforms[index];
                  return SizedBox(
                    width: 108,
                    child: Card(
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () => widget.onPlatformTap(platform),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 12,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              PlatformAvatar(
                                platform: platform,
                                size: 42,
                                iconSize: 21,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                platform.name.split(' / ').first,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 22),
            Text(
              'Quick start by category',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: PlatformCategory.values
                  .where((cat) => cat != PlatformCategory.other)
                  .map(
                    (category) => ActionChip(
                      avatar: Icon(category.icon, size: 17, color: colors.primary),
                      label: Text(category.label),
                      onPressed: () => widget.onCategoryTap(category),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Active recovery plans',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (widget.controller.cases.isNotEmpty)
                  TextButton(
                    onPressed: widget.onOpenCases,
                    child: const Text('See all'),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            if (matchedCases.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Icon(
                        Icons.shield_outlined,
                        size: 40,
                        color: colors.primary.withValues(alpha: 0.7),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'No active lockouts',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Start a guided recovery case whenever an account gets locked or compromised.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              ...matchedCases.map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: CaseCard(
                    recoveryCase: item,
                    onTap: () => AppRoutes.openCaseDetail(
                      context,
                      controller: widget.controller,
                      caseId: item.id,
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 10),
            // Daily Security Tip Highlight Card
            Builder(
              builder: (context) {
                final tipIndex = DateTime.now().day %
                    RecoveryTemplates.securityTips.length;
                final tip = RecoveryTemplates.securityTips[tipIndex];
                return Card(
                  color: colors.primaryContainer.withValues(alpha: 0.65),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                    side: BorderSide(
                      color: colors.primary.withValues(alpha: 0.22),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(15),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.shield_outlined,
                              size: 19,
                              color: colors.primary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Security tip: ${tip.title}',
                                style: theme.textTheme.labelLarge?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: colors.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          tip.summary,
                          style: theme.textTheme.bodySmall?.copyWith(
                            height: 1.38,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton.icon(
                            onPressed: () => AppRoutes.openSecurityTips(
                              context,
                              controller: widget.controller,
                            ),
                            icon: const Icon(
                              Icons.arrow_forward_rounded,
                              size: 16,
                            ),
                            label: Text(
                              'View all ${RecoveryTemplates.securityTips.length} tips',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: colors.primaryContainer.withValues(alpha: 0.65),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: colors.primary.withValues(alpha: 0.18),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.lock_outline_rounded, size: 18, color: colors.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      AppConstants.privacyNotice,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSearchResults(
    BuildContext context, {
    required String query,
    required List<PlatformTemplate> matchedPlatforms,
    required List<RecoveryCase> matchedCases,
    required List<LockReason> matchedProblemGuides,
    required List<GuideArticle> matchedArticles,
    required List<AppealTemplateItem> matchedTemplates,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final totalGuides = matchedProblemGuides.length +
        matchedArticles.length +
        matchedTemplates.length;

    final showAccounts =
        _searchScope == 'all' || _searchScope == 'accounts';
    final showCases = _searchScope == 'all' || _searchScope == 'cases';
    final showGuides = _searchScope == 'all' || _searchScope == 'guides';

    final visibleAccounts =
        showAccounts ? matchedPlatforms : const <PlatformTemplate>[];
    final visibleCases = showCases ? matchedCases : const <RecoveryCase>[];
    final visibleProblems =
        showGuides ? matchedProblemGuides : const <LockReason>[];
    final visibleArticles =
        showGuides ? matchedArticles : const <GuideArticle>[];
    final visibleTemplates =
        showGuides ? matchedTemplates : const <AppealTemplateItem>[];

    final hasAnyResult = visibleAccounts.isNotEmpty ||
        visibleCases.isNotEmpty ||
        visibleProblems.isNotEmpty ||
        visibleArticles.isNotEmpty ||
        visibleTemplates.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Search scope filter chips
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(
                    'All (${matchedPlatforms.length + matchedCases.length + totalGuides})',
                  ),
                  selected: _searchScope == 'all',
                  onSelected: (_) => setState(() => _searchScope = 'all'),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text('Accounts (${matchedPlatforms.length})'),
                  selected: _searchScope == 'accounts',
                  onSelected: (_) => setState(() => _searchScope = 'accounts'),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text('Cases (${matchedCases.length})'),
                  selected: _searchScope == 'cases',
                  onSelected: (_) => setState(() => _searchScope = 'cases'),
                ),
              ),
              ChoiceChip(
                label: Text('Guides ($totalGuides)'),
                selected: _searchScope == 'guides',
                onSelected: (_) => setState(() => _searchScope = 'guides'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (!hasAnyResult)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Icon(
                    Icons.search_off_rounded,
                    size: 42,
                    color: colors.onSurfaceVariant.withValues(alpha: 0.7),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'No matches for "$query"',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Try searching "Gmail", "Snapchat", "hacked", "scam", or "cooldown".',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 14),
                  FilledButton.icon(
                    onPressed: widget.onStartRecovery,
                    icon: const Icon(Icons.add_moderator_rounded, size: 18),
                    label: const Text('Start custom recovery'),
                  ),
                ],
              ),
            ),
          ),
        if (visibleAccounts.isNotEmpty) ...[
          Text(
            'Accounts & platforms (${visibleAccounts.length})',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          ...visibleAccounts.map(
            (platform) => Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: PlatformAvatar(platform: platform),
                title: Text(
                  platform.name,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                subtitle: Text(
                  '${platform.category.label} · ${platform.officialDomain}',
                ),
                trailing: Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 16,
                  color: colors.primary,
                ),
                onTap: () => widget.onPlatformTap(platform),
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (visibleProblems.isNotEmpty) ...[
          Text(
            'Simple problem guides (${visibleProblems.length})',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          ...visibleProblems.map(
            (reason) => Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: colors.primaryContainer,
                  child: Icon(reason.icon, color: colors.primary, size: 20),
                ),
                title: Text(
                  reason.label,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                subtitle: Text(
                  reason.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: Icon(
                  Icons.menu_book_rounded,
                  size: 18,
                  color: colors.primary,
                ),
                onTap: () => AppRoutes.openProblemInstructions(
                  context,
                  reason: reason,
                  onStartRecovery: widget.onProblemTap,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (visibleArticles.isNotEmpty) ...[
          Text(
            'Safety & recovery guides (${visibleArticles.length})',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          ...visibleArticles.map((article) {
            final accent = article.isWarning ? AppTheme.danger : colors.primary;
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: accent.withValues(alpha: 0.14),
                  child: Icon(
                    article.isWarning
                        ? Icons.warning_amber_rounded
                        : Icons.shield_outlined,
                    color: accent,
                    size: 20,
                  ),
                ),
                title: Text(
                  article.title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                subtitle: Text(article.subtitle),
                trailing: Icon(
                  Icons.open_in_new_rounded,
                  size: 17,
                  color: colors.primary,
                ),
                onTap: () => _showGuideSheet(article),
              ),
            );
          }),
          const SizedBox(height: 12),
        ],
        if (visibleTemplates.isNotEmpty) ...[
          Text(
            'Appeal templates (${visibleTemplates.length})',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          ...visibleTemplates.map(
            (tpl) => Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: colors.primaryContainer,
                  child: Icon(
                    Icons.mark_email_read_outlined,
                    color: colors.primary,
                    size: 20,
                  ),
                ),
                title: Text(
                  tpl.title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                subtitle: Text(
                  tpl.scenario,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: Icon(
                  Icons.copy_rounded,
                  size: 17,
                  color: colors.primary,
                ),
                onTap: () => _showAppealTemplateSheet(tpl),
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (visibleCases.isNotEmpty) ...[
          Text(
            'Your recovery cases (${visibleCases.length})',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          ...visibleCases.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: CaseCard(
                recoveryCase: item,
                onTap: () => AppRoutes.openCaseDetail(
                  context,
                  controller: widget.controller,
                  caseId: item.id,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.accent,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final fg = isDark ? Color.lerp(accent, Colors.white, 0.35)! : accent;

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: isDark ? 0.22 : 0.10),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 18, color: fg),
            ),
            const SizedBox(height: 10),
            Text(
              value,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w900,
                letterSpacing: -0.4,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
