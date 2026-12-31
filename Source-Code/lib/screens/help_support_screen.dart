import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../data/recovery_templates.dart';
import '../models/platform_template.dart';
import '../providers/regain_id_controller.dart';
import '../routes/app_routes.dart';
import '../theme/app_theme.dart';

class HelpSupportScreen extends StatefulWidget {
  const HelpSupportScreen({
    super.key,
    required this.controller,
    required this.onStartPlatformRecovery,
  });

  final RegainIdController controller;
  final ValueChanged<PlatformTemplate> onStartPlatformRecovery;

  @override
  State<HelpSupportScreen> createState() => _HelpSupportScreenState();
}

class _HelpSupportScreenState extends State<HelpSupportScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'All';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _copyDiagnostics() async {
    final messenger = ScaffoldMessenger.of(context);
    final summary = '''RegainID Support Summary
App Version: ${AppConstants.appVersion}
Package ID: ${AppConstants.packageId}
Theme Mode: ${widget.controller.themeMode.name}
Tracked Cases: ${widget.controller.cases.length}
Active Cases: ${widget.controller.activeCasesCount}
Completed Tasks: ${widget.controller.totalCompletedSteps}/${widget.controller.totalStepsCount}
Security Score: ${(widget.controller.securityScore * 100).round()}%
Storage: Local offline (SharedPreferences)''';
    await Clipboard.setData(ClipboardData(text: summary));
    messenger.showSnackBar(
      const SnackBar(
        content: Text('Non-sensitive diagnostic summary copied.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final query = _searchController.text.trim().toLowerCase();

    final categories = <String>[
      'All',
      ...RecoveryTemplates.faqItems.map((item) => item.category).toSet(),
    ];

    final filteredFaqs = RecoveryTemplates.faqItems.where((faq) {
      if (_selectedCategory != 'All' && faq.category != _selectedCategory) {
        return false;
      }
      if (query.isEmpty) {
        return true;
      }
      return faq.question.toLowerCase().contains(query) ||
          faq.answer.toLowerCase().contains(query) ||
          faq.category.toLowerCase().contains(query);
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Help & Support')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          // Header Card
          Container(
            padding: const EdgeInsets.all(20),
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
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: AppTheme.electricBlue.withValues(alpha: 0.35),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppTheme.pureWhite.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.support_agent_rounded,
                        color: Color(0xFF93C5FD),
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'How can we help?',
                            style: TextStyle(
                              color: AppTheme.pureWhite,
                              fontSize: 19,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.3,
                            ),
                          ),
                          Text(
                            'Quick answers about account recovery & privacy',
                            style: TextStyle(
                              color: Color(0xFFDBEAFE),
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _searchController,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Search frequently asked questions...',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: query.isNotEmpty
                  ? IconButton(
                      tooltip: 'Clear search',
                      onPressed: () {
                        _searchController.clear();
                        setState(() {});
                      },
                      icon: const Icon(Icons.close_rounded, size: 19),
                    )
                  : null,
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: categories
                  .map(
                    (cat) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(cat),
                        selected: _selectedCategory == cat,
                        onSelected: (_) =>
                            setState(() => _selectedCategory = cat),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Frequently asked questions (${filteredFaqs.length})',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          if (filteredFaqs.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Text(
                  'No FAQs match "$query". Try another keyword.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
            )
          else
            ...filteredFaqs.map(
              (faq) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ExpansionTile(
                  shape: const Border(),
                  collapsedShape: const Border(),
                  leading: CircleAvatar(
                    radius: 17,
                    backgroundColor: colors.primaryContainer,
                    child: Icon(
                      Icons.help_outline_rounded,
                      size: 18,
                      color: colors.primary,
                    ),
                  ),
                  title: Text(
                    faq.question,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      height: 1.3,
                    ),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 3),
                    child: Text(
                      faq.category,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  childrenPadding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
                  children: [
                    Text(
                      faq.answer,
                      style: theme.textTheme.bodySmall?.copyWith(
                        height: 1.45,
                        fontSize: 13,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 16),
          Text(
            'Support resources',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.link_rounded, color: colors.primary),
                  title: const Text('Official recovery websites'),
                  subtitle: const Text('Verified HTTPS portals for 13 platforms'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => AppRoutes.openOfficialLinks(
                    context,
                    onStartRecovery: widget.onStartPlatformRecovery,
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.shield_outlined, color: colors.primary),
                  title: const Text('Account security tips'),
                  subtitle: const Text('8 practical habits to prevent lockouts'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => AppRoutes.openSecurityTips(
                    context,
                    controller: widget.controller,
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.copy_all_rounded, color: colors.primary),
                  title: const Text('Copy app diagnostic summary'),
                  subtitle: const Text('Version, case count & theme (no personal data)'),
                  trailing: const Icon(Icons.copy_rounded, size: 18),
                  onTap: _copyDiagnostics,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: colors.surfaceContainerHighest.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              'Disclaimer: RegainID (${AppConstants.appVersion}) is an independent offline recovery guide and is not affiliated with or endorsed by Google, Apple, Microsoft, Meta, WhatsApp, or Snap Inc.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
