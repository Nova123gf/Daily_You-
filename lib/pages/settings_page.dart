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
import 'package:easy_debounce/easy_debounce.dart';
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
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<SettingsCategory> _getAllSettingsCategories(BuildContext context) {
    final entriesProvider = Provider.of<EntriesProvider>(context, listen: false);
    return [
      SettingsCategory(
          title: AppLocalizations.of(context)!.settingsAppearanceTitle,
          icon: Icons.palette_rounded,
          page: AppearanceSettings()),
      SettingsCategory(
          title: AppLocalizations.of(context)!.settingsLanguageTitle,
          icon: Icons.language_rounded,
          page: LanguageSettings()),
      if (Platform.isAndroid)
        SettingsCategory(
            title: AppLocalizations.of(context)!.settingsNotificationsTitle,
            icon: Icons.notifications_rounded,
            page: NotificationSettings()),
      SettingsCategory(
          title: AppLocalizations.of(context)!.flashbacksTitle,
          icon: Icons.history_rounded,
          page: FlashbackSettings()),
      SettingsCategory(
          title: AppLocalizations.of(context)!.settingsTemplatesTitle,
          icon: Icons.description_rounded,
          page: TemplateSettings()),
      SettingsCategory(
          title: AppLocalizations.of(context)!.settingsStorageTitle,
          icon: Icons.storage_rounded,
          page: StorageSettings()),
      SettingsCategory(
          title: AppLocalizations.of(context)!.settingsSecurityTitle,
          icon: Icons.security_rounded,
          page: SecuritySettings()),
      SettingsCategory(
          title: AppLocalizations.of(context)!.settingsBackupRestoreTitle,
          icon: Icons.settings_backup_restore_rounded,
          page: BackupRestoreSettings()),
      SettingsCategory(
          title: AppLocalizations.of(context)!.settingsAboutTitle,
          icon: Icons.info_rounded,
          page: AboutSettings()),
    ];
  }

  List<SettingsCategory> _getFilteredSettingsCategories(BuildContext context) {
    if (_searchQuery.isEmpty) {
      return _getAllSettingsCategories(context);
    }
    
    final allCategories = _getAllSettingsCategories(context);
    final queryLower = _searchQuery.toLowerCase();
    
    return allCategories.where((category) {
      return category.title.toLowerCase().contains(queryLower);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final entriesProvider = Provider.of<EntriesProvider>(context);
    final filteredCategories = _getFilteredSettingsCategories(context);

    return Scaffold(
      appBar: AppBar(
        title: _searchQuery.isEmpty 
            ? Text(AppLocalizations.of(context)!.pageSettingsTitle)
            : null,
        centerTitle: true,
        leading: _searchQuery.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () {
                  setState(() {
                    _searchQuery = '';
                    _searchController.clear();
                  });
                },
              )
            : null,
        actions: [
          if (_searchQuery.isEmpty)
            IconButton(
              icon: const Icon(Icons.search_rounded),
              onPressed: () {
                setState(() {
                  _searchController.text = '';
                  FocusScope.of(context).requestFocus(FocusNode());
                });
                // Show search bar by replacing title with search field
                showDialog(
                  context: context,
                  builder: (dialogContext) => AlertDialog(
                    contentPadding: EdgeInsets.zero,
                    content: SizedBox(
                      height: 60,
                      child: SearchBar(
                        controller: _searchController,
                        autofocus: true,
                        leading: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Icon(
                            Icons.search_rounded,
                            color: Theme.of(context).colorScheme.secondary,
                          ),
                        ),
                        trailing: [
                          if (_searchController.text.isNotEmpty)
                            IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                setState(() {
                                  _searchQuery = '';
                                  _searchController.clear();
                                });
                              },
                            ),
                          IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () {
                              Navigator.of(dialogContext).pop();
                              setState(() {
                                _searchQuery = '';
                                _searchController.clear();
                              });
                            },
                          ),
                        ],
                        hintText: 'Search settings...',
                        onChanged: (query) {
                          setState(() {
                            _searchQuery = query;
                          });
                        },
                      ),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () {
                          Navigator.of(dialogContext).pop();
                          setState(() {
                            _searchQuery = '';
                            _searchController.clear();
                          });
                        },
                        child: Text(MaterialLocalizations.of(context).closeButtonLabel),
                      ),
                    ],
                  ),
                );
              },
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
