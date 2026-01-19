import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../domain/entities/notification.dart';
import '../bloc/notification_bloc.dart';
import '../bloc/notification_event.dart';
import '../bloc/notification_state.dart';

class NotificationSettingsPage extends StatefulWidget {
  const NotificationSettingsPage({super.key});

  @override
  State<NotificationSettingsPage> createState() =>
      _NotificationSettingsPageState();
}

class _NotificationSettingsPageState extends State<NotificationSettingsPage> {
  NotificationSettings _settings = const NotificationSettings();
  bool _hasChanges = false;

  @override
  void initState() {
    super.initState();
    context.read<NotificationBloc>().add(const LoadNotificationSettings());
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<NotificationBloc, NotificationState>(
      listener: (context, state) {
        if (state is NotificationSettingsLoaded) {
          setState(() {
            _settings = state.settings;
            _hasChanges = false;
          });
        } else if (state is NotificationError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.error,
            ),
          );
        } else if (state is NotificationOperationSuccess) {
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
            title: const Text('Notification Settings'),
            actions: [
              if (_hasChanges)
                TextButton(
                  onPressed: () {
                    context.read<NotificationBloc>().add(
                          UpdateNotificationSettingsEvent(_settings),
                        );
                  },
                  child: const Text(
                    'Save',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
            ],
          ),
          body: state is NotificationLoading
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                  children: [
                    _buildSectionHeader('General'),
                    _buildSwitchTile(
                      'Push Notifications',
                      'Receive push notifications',
                      Icons.notifications_active,
                      _settings.pushEnabled,
                      (value) => _updateSettings(
                          _settings.copyWith(pushEnabled: value)),
                    ),
                    _buildSwitchTile(
                      'Email Notifications',
                      'Receive email notifications',
                      Icons.email,
                      _settings.emailEnabled,
                      (value) => _updateSettings(
                          _settings.copyWith(emailEnabled: value)),
                    ),
                    const Divider(),
                    _buildSectionHeader('Notification Types'),
                    _buildSwitchTile(
                      'Lead Updates',
                      'New leads, assignments, status changes',
                      Icons.person_add,
                      _settings.leadNotifications,
                      (value) => _updateSettings(
                          _settings.copyWith(leadNotifications: value)),
                    ),
                    _buildSwitchTile(
                      'Follow-up Reminders',
                      'Upcoming and overdue follow-ups',
                      Icons.schedule,
                      _settings.followupNotifications,
                      (value) => _updateSettings(
                          _settings.copyWith(followupNotifications: value)),
                    ),
                    _buildSwitchTile(
                      'Activity Updates',
                      'New activities logged on leads',
                      Icons.event,
                      _settings.activityNotifications,
                      (value) => _updateSettings(
                          _settings.copyWith(activityNotifications: value)),
                    ),
                    _buildSwitchTile(
                      'Leave Notifications',
                      'Leave applications and approvals',
                      Icons.beach_access,
                      _settings.leaveNotifications,
                      (value) => _updateSettings(
                          _settings.copyWith(leaveNotifications: value)),
                    ),
                    _buildSwitchTile(
                      'Attendance Alerts',
                      'Check-in/out reminders',
                      Icons.access_time,
                      _settings.attendanceNotifications,
                      (value) => _updateSettings(
                          _settings.copyWith(attendanceNotifications: value)),
                    ),
                    _buildSwitchTile(
                      'System Notifications',
                      'System updates and announcements',
                      Icons.info_outline,
                      _settings.systemNotifications,
                      (value) => _updateSettings(
                          _settings.copyWith(systemNotifications: value)),
                    ),
                    const Divider(),
                    _buildSectionHeader('Sound & Vibration'),
                    _buildSwitchTile(
                      'Sound',
                      'Play sound for notifications',
                      Icons.volume_up,
                      _settings.soundEnabled,
                      (value) => _updateSettings(
                          _settings.copyWith(soundEnabled: value)),
                    ),
                    _buildSwitchTile(
                      'Vibration',
                      'Vibrate for notifications',
                      Icons.vibration,
                      _settings.vibrationEnabled,
                      (value) => _updateSettings(
                          _settings.copyWith(vibrationEnabled: value)),
                    ),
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

  Widget _buildSwitchTile(
    String title,
    String subtitle,
    IconData icon,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return SwitchListTile(
      title: Text(title),
      subtitle: Text(
        subtitle,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Colors.grey[600],
            ),
      ),
      secondary: Icon(icon, color: Colors.grey[600]),
      value: value,
      onChanged: onChanged,
    );
  }

  void _updateSettings(NotificationSettings newSettings) {
    setState(() {
      _settings = newSettings;
      _hasChanges = true;
    });
  }
}
