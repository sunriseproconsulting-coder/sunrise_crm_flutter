import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../domain/entities/settings.dart';
import '../bloc/settings_bloc.dart';
import '../bloc/settings_event.dart';
import '../bloc/settings_state.dart';

class AppSettingsPage extends StatefulWidget {
  const AppSettingsPage({super.key});

  @override
  State<AppSettingsPage> createState() => _AppSettingsPageState();
}

class _AppSettingsPageState extends State<AppSettingsPage> {
  AppSettings _settings = const AppSettings();
  bool _biometricAvailable = false;
  bool _hasChanges = false;

  @override
  void initState() {
    super.initState();
    context.read<SettingsBloc>().add(const LoadAppSettings());
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SettingsBloc, SettingsState>(
      listener: (context, state) {
        if (state is AppSettingsLoaded) {
          setState(() {
            _settings = state.settings;
            _biometricAvailable = state.biometricAvailable;
            _hasChanges = false;
          });
        } else if (state is SettingsError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.error,
            ),
          );
        } else if (state is SettingsOperationSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.success,
            ),
          );
          setState(() => _hasChanges = false);
        }
      },
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Settings'),
            actions: [
              if (_hasChanges)
                TextButton(
                  onPressed: () {
                    context.read<SettingsBloc>().add(
                          UpdateAppSettingsEvent(_settings),
                        );
                  },
                  child: const Text(
                    'Save',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
            ],
          ),
          body: state is SettingsLoading
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                  children: [
                    _buildSectionHeader('Appearance'),
                    _buildThemeTile(),
                    _buildLanguageTile(),
                    const Divider(),
                    _buildSectionHeader('Security'),
                    if (_biometricAvailable) _buildBiometricTile(),
                    _buildPasswordTile(),
                    const Divider(),
                    _buildSectionHeader('Data & Sync'),
                    _buildAutoSyncTile(),
                    _buildOfflineModeTile(),
                    const Divider(),
                    _buildSectionHeader('Notifications'),
                    _buildNotificationSettingsTile(),
                    const Divider(),
                    _buildSectionHeader('Storage'),
                    _buildClearDataTile(),
                    const Divider(),
                    _buildSectionHeader('About'),
                    _buildAboutTile(),
                    _buildVersionTile(),
                    const SizedBox(height: 32),
                  ],
                ),
        );
      },
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }

  Widget _buildThemeTile() {
    return ListTile(
      leading: const Icon(Icons.palette),
      title: const Text('Theme'),
      subtitle: Text(ThemeModes.getDisplayName(_settings.themeMode)),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => _showThemeDialog(),
    );
  }

  Widget _buildLanguageTile() {
    return ListTile(
      leading: const Icon(Icons.language),
      title: const Text('Language'),
      subtitle: Text(Languages.getDisplayName(_settings.language)),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => _showLanguageDialog(),
    );
  }

  Widget _buildBiometricTile() {
    return SwitchListTile(
      secondary: const Icon(Icons.fingerprint),
      title: const Text('Biometric Login'),
      subtitle: const Text('Use fingerprint or face ID to login'),
      value: _settings.biometricEnabled,
      onChanged: (value) {
        context.read<SettingsBloc>().add(SetBiometricEvent(value));
      },
    );
  }

  Widget _buildPasswordTile() {
    return ListTile(
      leading: const Icon(Icons.lock),
      title: const Text('Change Password'),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => context.push('/profile/change-password'),
    );
  }

  Widget _buildAutoSyncTile() {
    return SwitchListTile(
      secondary: const Icon(Icons.sync),
      title: const Text('Auto Sync'),
      subtitle: const Text('Automatically sync data in background'),
      value: _settings.autoSync,
      onChanged: (value) {
        _updateSettings(_settings.copyWith(autoSync: value));
      },
    );
  }

  Widget _buildOfflineModeTile() {
    return SwitchListTile(
      secondary: const Icon(Icons.cloud_off),
      title: const Text('Offline Mode'),
      subtitle: const Text('Work offline and sync when connected'),
      value: _settings.offlineMode,
      onChanged: (value) {
        _updateSettings(_settings.copyWith(offlineMode: value));
      },
    );
  }

  Widget _buildNotificationSettingsTile() {
    return ListTile(
      leading: const Icon(Icons.notifications),
      title: const Text('Notification Settings'),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => context.push('/notifications/settings'),
    );
  }

  Widget _buildClearDataTile() {
    return ListTile(
      leading: const Icon(Icons.delete_outline, color: AppColors.error),
      title: const Text('Clear Local Data'),
      subtitle: const Text('Remove cached data from device'),
      onTap: () => _confirmClearData(),
    );
  }

  Widget _buildAboutTile() {
    return ListTile(
      leading: const Icon(Icons.info_outline),
      title: const Text('About App'),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => _showAboutDialog(),
    );
  }

  Widget _buildVersionTile() {
    return const ListTile(
      leading: Icon(Icons.code),
      title: Text('Version'),
      subtitle: Text('1.0.0'),
    );
  }

  void _showThemeDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Choose Theme'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: ThemeModes.values.map((mode) {
            return RadioListTile<String>(
              title: Text(ThemeModes.getDisplayName(mode)),
              value: mode,
              groupValue: _settings.themeMode,
              onChanged: (value) {
                if (value != null) {
                  _updateSettings(_settings.copyWith(themeMode: value));
                  Navigator.pop(context);
                }
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  void _showLanguageDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Choose Language'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: Languages.values.map((lang) {
            return RadioListTile<String>(
              title: Text(Languages.getDisplayName(lang)),
              value: lang,
              groupValue: _settings.language,
              onChanged: (value) {
                if (value != null) {
                  _updateSettings(_settings.copyWith(language: value));
                  Navigator.pop(context);
                }
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  void _confirmClearData() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear Local Data'),
        content: const Text(
          'This will remove all cached data from your device. You will need to re-login after this action. Are you sure?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<SettingsBloc>().add(const ClearLocalDataEvent());
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            child: const Text('Clear Data'),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog() {
    showAboutDialog(
      context: context,
      applicationName: 'Sunrise CRM',
      applicationVersion: '1.0.0',
      applicationLegalese: '© 2024 Sunrise Pro. All rights reserved.',
      children: [
        const SizedBox(height: 16),
        const Text('A complete CRM solution for real estate businesses.'),
      ],
    );
  }

  void _updateSettings(AppSettings newSettings) {
    setState(() {
      _settings = newSettings;
      _hasChanges = true;
    });
  }
}
