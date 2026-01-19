import 'package:equatable/equatable.dart';

import '../../domain/entities/activity.dart';

abstract class ActivityEvent extends Equatable {
  const ActivityEvent();

  @override
  List<Object?> get props => [];
}

/// Load activities with optional filter
class LoadActivities extends ActivityEvent {
  final int page;
  final ActivityFilter? filter;
  final bool refresh;

  const LoadActivities({
    this.page = 1,
    this.filter,
    this.refresh = false,
  });

  @override
  List<Object?> get props => [page, filter, refresh];
}

/// Load more activities (pagination)
class LoadMoreActivities extends ActivityEvent {
  const LoadMoreActivities();
}

/// Refresh activities list
class RefreshActivities extends ActivityEvent {
  const RefreshActivities();
}

/// Load activities for a specific lead
class LoadLeadActivities extends ActivityEvent {
  final int leadId;

  const LoadLeadActivities(this.leadId);

  @override
  List<Object?> get props => [leadId];
}

/// Load today's activities
class LoadTodayActivities extends ActivityEvent {
  const LoadTodayActivities();
}

/// Log a phone call
class LogCallActivity extends ActivityEvent {
  final int leadId;
  final int duration;
  final String outcome;
  final String? notes;

  const LogCallActivity({
    required this.leadId,
    required this.duration,
    required this.outcome,
    this.notes,
  });

  @override
  List<Object?> get props => [leadId, duration, outcome, notes];
}

/// Log a WhatsApp message
class LogWhatsAppActivity extends ActivityEvent {
  final int leadId;
  final String? notes;

  const LogWhatsAppActivity({
    required this.leadId,
    this.notes,
  });

  @override
  List<Object?> get props => [leadId, notes];
}

/// Log an SMS
class LogSmsActivity extends ActivityEvent {
  final int leadId;
  final String? notes;

  const LogSmsActivity({
    required this.leadId,
    this.notes,
  });

  @override
  List<Object?> get props => [leadId, notes];
}

/// Log an email
class LogEmailActivity extends ActivityEvent {
  final int leadId;
  final String? notes;

  const LogEmailActivity({
    required this.leadId,
    this.notes,
  });

  @override
  List<Object?> get props => [leadId, notes];
}

/// Log a site visit
class LogSiteVisitActivity extends ActivityEvent {
  final int leadId;
  final String? notes;
  final String? location;
  final double? latitude;
  final double? longitude;
  final List<String>? images;

  const LogSiteVisitActivity({
    required this.leadId,
    this.notes,
    this.location,
    this.latitude,
    this.longitude,
    this.images,
  });

  @override
  List<Object?> get props => [leadId, notes, location, latitude, longitude, images];
}

/// Log a meeting
class LogMeetingActivity extends ActivityEvent {
  final int leadId;
  final String? notes;
  final String? location;

  const LogMeetingActivity({
    required this.leadId,
    this.notes,
    this.location,
  });

  @override
  List<Object?> get props => [leadId, notes, location];
}

/// Log a note
class LogNoteActivity extends ActivityEvent {
  final int leadId;
  final String notes;

  const LogNoteActivity({
    required this.leadId,
    required this.notes,
  });

  @override
  List<Object?> get props => [leadId, notes];
}

/// Delete an activity
class DeleteActivityEvent extends ActivityEvent {
  final int id;

  const DeleteActivityEvent(this.id);

  @override
  List<Object?> get props => [id];
}
