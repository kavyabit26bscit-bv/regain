import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/platform_catalog.dart';
import '../models/platform_template.dart';
import '../theme/app_theme.dart';
import '../widgets/platform_avatar.dart';

class OfficialLinksScreen extends StatefulWidget {
  const OfficialLinksScreen({
    super.key,
    required this.onStartRecovery,
  });

  final ValueChanged<PlatformTemplate> onStartRecovery;

  @override
  State<OfficialLinksScreen> createState() => _OfficialLinksScreenState();
}

class _OfficialLinksScreenState extends State<OfficialLinksScreen> {
  final TextEditingController _searchController = TextEditingController();
  PlatformCategory? _selectedCategory;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _copyLink(String url, String label) async {
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: url));
    messenger.showSnackBar(
      SnackBar(content: Text('$label copied to clipboard.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final query = _searchController.text.trim().toLowerCase();

    final platforms = PlatformCatalog.byCategory(_selectedCategory)
        .where((platform) => platform.hasVerifiedHttps)
        .where((platform) {
          if (query.isEmpty) {
            return true;
          }
          return platform.name.toLowerCase().contains(query) ||
              platform.officialDomain.toLowerCase().contains(query) ||
              platform.recoveryUrl.toLowerCase().contains(query) ||
              platform.category.label.toLowerCase().contains(query);
        })
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Official Recovery Links'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 6, 20, 28),
        children: [
          // Anti-phishing warning header
          Container(
            padding: const EdgeInsets.all(16),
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
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppTheme.electricBlue.withValues(alpha: 0.35),
              ),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.verified_user_rounded,
                  color: Color(0xFF93C5FD),
                  size: 24,
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Verified HTTPS Portals Only',
                        style: TextStyle(
                          color: AppTheme.pureWhite,
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Always copy and paste these official URLs directly into your browser. Never trust links sent via DMs or unexpected SMS.',
                        style: TextStyle(
                          color: Color(0xFFDBEAFE),
                          fontSize: 12.5,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _searchController,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              hintText: 'Search Gmail, Instagram, Snapchat, GitHub...',
              prefixIcon: Icon(Icons.search_rounded),
            ),
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: const Text('All'),
                    selected: _selectedCategory == null,
                    onSelected: (_) => setState(() => _selectedCategory = null),
                  ),
                ),
                ...PlatformCategory.values
                    .where((cat) => cat != PlatformCategory.other)
                    .map(
                      (category) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(category.label),
                          selected: _selectedCategory == category,
                          onSelected: (_) =>
                              setState(() => _selectedCategory = category),
                        ),
                      ),
                    ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          ...platforms.map((platform) {
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        PlatformAvatar(platform: platform),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                platform.name,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  Icon(
                                    Icons.lock_rounded,
                                    size: 12.5,
                                    color: colors.primary,
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text(
                                      platform.officialDomain,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.labelSmall?.copyWith(
                                        color: colors.primary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.of(context)
                                .popUntil((route) => route.isFirst);
                            widget.onStartRecovery(platform);
                          },
                          child: const Text('Recover'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _LinkRow(
                      label: 'Primary recovery portal',
                      url: platform.recoveryUrl,
                      onCopy: () => _copyLink(
                        platform.recoveryUrl,
                        '${platform.name} recovery link',
                      ),
                    ),
                    if (platform.secondaryUrl.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      _LinkRow(
                        label: platform.secondaryLabel.isNotEmpty
                            ? platform.secondaryLabel
                            : 'Official help page',
                        url: platform.secondaryUrl,
                        onCopy: () => _copyLink(
                          platform.secondaryUrl,
                          '${platform.name} help link',
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          }),
          if (platforms.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(22),
                child: Text(
                  'No official links match your search.',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _LinkRow extends StatelessWidget {
  const _LinkRow({
    required this.label,
    required this.url,
    required this.onCopy,
  });

  final String label;
  final String url;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 9, 6, 9),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                SelectableText(
                  url,
                  maxLines: 1,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Copy URL',
            onPressed: onCopy,
            icon: Icon(Icons.copy_rounded, size: 18, color: colors.primary),
          ),
        ],
      ),
    );
  }
}
