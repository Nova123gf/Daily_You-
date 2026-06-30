import 'dart:io';
import 'package:daily_you/pages/settings/about_settings.dart';
import 'package:daily_you/pages/settings/appearance_settings.dart';
import 'package:daily_you/pages/settings/backup_restore_settings.dart';
import 'package:daily_you/pages/settings/flashback_settings.dart';
import 'package:daily_you/pages/settings/language_settings.dart';
import 'package:daily_you/pages/settings/notification_settings.dart';
import 'package:daily_you/pages/settings/security_settings.dart';
import 'package:daily_you/pages/settings/storage_settings.dart';
import 'package:daily_you/pages/settings/templates_page.dart';
import 'package:daily_you/providers/entries_provider.dart';
import 'package:daily_you/widgets/settings_category.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:daily_you/l10n/generated/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  String _searchQuery = '';
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  List<SettingsCategory> _getAllSettingsCategories(BuildContext context) {
    return [
      SettingsCategory(
          title: AppLocalizations.of(context)!.settingsAppearanceTitle,
          hint:
              'Theme, colors, calendar, gallery images, flashback images, layout',
          icon: Icons.palette_rounded,
          page: AppearanceSettings()),
      SettingsCategory(
          title: AppLocalizations.of(context)!.settingsLanguageTitle,
          hint: 'App language, override language',
          icon: Icons.language_rounded,
          page: LanguageSettings()),
      if (Platform.isAndroid)
        SettingsCategory(
            title: AppLocalizations.of(context)!.settingsNotificationsTitle,
            hint:
                'Daily reminder, reminder time, on this day, customize notifications',
            icon: Icons.notifications_rounded,
            page: NotificationSettings()),
      SettingsCategory(
          title: AppLocalizations.of(context)!.flashbacksTitle,
          hint: 'Show flashbacks, exclude bad days, flashback layout',
          icon: Icons.history_rounded,
          page: FlashbackSettings()),
      SettingsCategory(
          title: AppLocalizations.of(context)!.settingsTemplatesTitle,
          hint: 'Default template, manage templates, add template',
          icon: Icons.description_rounded,
          page: TemplateSettings()),
      SettingsCategory(
          title: AppLocalizations.of(context)!.settingsStorageTitle,
          hint:
              'Image quality, log folder, image folder, external storage, delete logs',
          icon: Icons.storage_rounded,
          page: StorageSettings()),
      SettingsCategory(
          title: AppLocalizations.of(context)!.settingsSecurityTitle,
          hint: 'Password, biometric unlock, change password',
          icon: Icons.security_rounded,
          page: SecuritySettings()),
      SettingsCategory(
          title: AppLocalizations.of(context)!.settingsBackupRestoreTitle,
          hint: 'Backup, restore, import, export',
          icon: Icons.settings_backup_restore_rounded,
          page: BackupRestoreSettings()),
      SettingsCategory(
          title: AppLocalizations.of(context)!.settingsAboutTitle,
          hint: 'Version, source, licenses, support',
          icon: Icons.info_rounded,
          page: AboutSettings()),
    ];
  }

  List<SettingsCategory> _getFilteredSettingsCategories(BuildContext context) {
    final query = _searchQuery.trim();
    if (query.isEmpty) {
      return _getAllSettingsCategories(context);
    }

    final allCategories = _getAllSettingsCategories(context);
    final queryLower = query.toLowerCase();

    return allCategories.where((category) {
      return category.title.toLowerCase().contains(queryLower) ||
          (category.hint?.toLowerCase().contains(queryLower) ?? false);
    }).toList();
  }

  void _openSearch() {
    setState(() {
      _isSearching = true;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _searchFocusNode.requestFocus();
    });
  }

  void _closeSearch() {
    _searchFocusNode.unfocus();
    setState(() {
      _isSearching = false;
      _searchQuery = '';
      _searchController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final entriesProvider = Provider.of<EntriesProvider>(context);
    final filteredCategories = _getFilteredSettingsCategories(context);

    return Scaffold(
      appBar: AppBar(
        title: _isSearching
            ? TextField(
                controller: _searchController,
                focusNode: _searchFocusNode,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: 'Search settings...',
                  hintStyle: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                onChanged: (query) {
                  setState(() {
                    _searchQuery = query;
                  });
                },
                onSubmitted: (_) => _searchFocusNode.requestFocus(),
              )
            : Text(AppLocalizations.of(context)!.pageSettingsTitle),
        centerTitle: !_isSearching,
        leading: _isSearching
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: _closeSearch,
              )
            : null,
        actions: [
          if (_isSearching) ...[
            if (_searchController.text.isNotEmpty)
              IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () {
                  setState(() {
                    _searchQuery = '';
                    _searchController.clear();
                  });
                  _searchFocusNode.requestFocus();
                },
              ),
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: _closeSearch,
            ),
          ] else
            IconButton(
              icon: const Icon(Icons.search_rounded),
              onPressed: _openSearch,
            ),
        ],
      ),
      persistentFooterButtons: [
        Center(
          child: RichText(
            textAlign: TextAlign.center,
            text: TextSpan(
              children: [
                TextSpan(
                    text: AppLocalizations.of(context)!.settingsMadeWithLove,
                    style: TextStyle(
                        fontSize: 14,
                        color: Theme.of(context).colorScheme.secondary)),
                if (entriesProvider.entries.length > 30)
                  TextSpan(
                      text: " ",
                      style: TextStyle(
                          fontSize: 14,
                          color: Theme.of(context).colorScheme.secondary)),
                if (entriesProvider.entries.length > 30)
                  TextSpan(
                    text: AppLocalizations.of(context)!
                        .settingsConsiderSupporting,
                    style: TextStyle(
                      fontSize: 14,
                      color: Theme.of(context).colorScheme.primary,
                      decoration: TextDecoration.underline,
                    ),
                    recognizer: TapGestureRecognizer()
                      ..onTap = () async {
                        await launchUrl(
                            Uri(
                                scheme: "https",
                                host: "github.com",
                                path: "/Demizo/Daily_You",
                                queryParameters: {"tab": "readme-ov-file"},
                                fragment: "support-the-app"),
                            mode: LaunchMode.externalApplication);
                      },
                  ),
              ],
            ),
          ),
        )
      ],
      body: ListView(
        children: filteredCategories.map((category) {
          return ListTile(
            title: Text(
              category.title,
            ),
            subtitle: category.hint != null ? Text(category.hint!) : null,
            leading: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 0),
              child: Icon(
                category.icon,
              ),
            ),
            minVerticalPadding: 18,
            onTap: () async {
              await Navigator.of(context).push(MaterialPageRoute(
                allowSnapshotting: false,
                builder: (context) => category.page,
              ));
            },
          );
        }).toList(),
      ),
    );
  }
}
