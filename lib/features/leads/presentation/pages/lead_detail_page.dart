import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/network/api_client.dart';
import '../../../../injection_container.dart';
import '../../../../services/lead_cache_service.dart';
import '../../../../services/local_notification_service.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../queries/presentation/bloc/query_bloc.dart';
import '../../../queries/presentation/bloc/query_event.dart';
import '../../../queries/presentation/bloc/query_state.dart';
import '../../domain/entities/lead.dart';
import '../bloc/lead_bloc.dart';
import '../bloc/lead_event.dart';
import '../bloc/lead_state.dart';
import '../widgets/lead_filter_sheet.dart';

class LeadDetailPage extends StatefulWidget {
  final int leadId;

  const LeadDetailPage({
    super.key,
    required this.leadId,
  });

  @override
  State<LeadDetailPage> createState() => _LeadDetailPageState();
}

class _LeadDetailPageState extends State<LeadDetailPage> {
  LeadCacheService? _cacheService;
  bool _isNotesExpanded = false;
  bool _isTimelineExpanded = false;
  List<dynamic>? _timelineActivities;
  bool _isLoadingTimeline = false;
  final TextEditingController _noteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _initCacheService();
    context.read<LeadBloc>().add(GetLeadDetail(widget.leadId));
  }

  void _initCacheService() {
    try {
      _cacheService = sl<LeadCacheService>();
    } catch (_) {
      // Cache service not registered, continue without caching
    }
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return BlocConsumer<LeadBloc, LeadState>(
      buildWhen: (previous, current) {
        return current is LeadDetailLoading ||
            current is LeadDetailLoaded ||
            current is LeadOperationInProgress ||
            (current is LeadOperationSuccess && current.lead != null) ||
            current is LeadError;
      },
      listener: (context, state) {
        debugPrint('LeadBloc state changed: ${state.runtimeType}');
        if (state is LeadOperationSuccess) {
          debugPrint('LeadOperationSuccess: ${state.message}');
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.success,
              duration: const Duration(milliseconds: 500),
            ),
          );
          if (state.message.contains('deleted')) {
            context.pop();
          }
        } else if (state is LeadError) {
          debugPrint('LeadError: ${state.message}');
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
      builder: (context, state) {
        if (state is LeadDetailLoading || state is LeadOperationInProgress) {
          return Scaffold(
            appBar: AppBar(title: const Text('Lead Details')),
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        Lead? leadData;
        if (state is LeadDetailLoaded) {
          leadData = state.lead;
          _cacheService?.cacheLead(leadData);
        } else if (state is LeadOperationSuccess && state.lead != null) {
          leadData = state.lead;
        }

        if (leadData != null) {
          return _buildContent(leadData, isDark);
        }

        return Scaffold(
          appBar: AppBar(title: const Text('Lead Details')),
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 64, color: Colors.grey),
                const SizedBox(height: 16),
                const Text('Failed to load lead'),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    context.read<LeadBloc>().add(GetLeadDetail(widget.leadId));
                  },
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildContent(Lead lead, bool isDark) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lead Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit, size: 22),
            onPressed: () => _showContactEditDialog(lead),
            tooltip: 'Edit contact',
          ),
          PopupMenuButton<String>(
            onSelected: (value) => _handleMenuAction(value, lead),
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'delete',
                child: ListTile(
                  leading: Icon(Icons.delete, color: AppColors.error),
                  title: Text('Delete', style: TextStyle(color: AppColors.error)),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Card (Contact + Actions + Status)
            _buildHeaderCard(lead, isDark),
            const SizedBox(height: 12),

            // Quick Actions Card
            _buildQuickActionsCard(lead, isDark),
            const SizedBox(height: 12),

            // Lead Details Card with Expandable Notes
            _buildLeadDetailsCard(lead, isDark),
            const SizedBox(height: 12),

            // Activity Card (Simplified)
            _buildActivityCard(lead, isDark),
          ],
        ),
      ),
    );
  }

  // ===== Header Card =====
  Widget _buildHeaderCard(Lead lead, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.borderDark : AppColors.borderLight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Name + Contact Info (without avatar)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                lead.name,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: isDark
                      ? AppColors.textPrimaryDark
                      : AppColors.textPrimaryLight,
                ),
              ),
              const SizedBox(height: 4),
              // Tappable phone
              InkWell(
                onTap: () => _makePhoneCall(lead.phone),
                child: Row(
                  children: [
                    Icon(Icons.phone, size: 16, color: AppColors.primary),
                    const SizedBox(width: 6),
                    Text(
                      lead.phone,
                      style: TextStyle(
                        fontSize: 15,
                        color: AppColors.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              // Tappable email (if available)
              if (lead.email != null && lead.email!.isNotEmpty) ...[
                const SizedBox(height: 4),
                InkWell(
                  onTap: () => _sendEmail(lead.email!),
                  child: Row(
                    children: [
                      Icon(Icons.email, size: 16, color: Colors.grey[600]),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          lead.email!,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 16),

          // Action Buttons: Star, Call, WhatsApp
          Row(
            children: [
              // Favorite button
              _buildActionButton(
                icon: lead.isFavorite ? Icons.star : Icons.star_border,
                color: lead.isFavorite ? Colors.amber : Colors.grey,
                label: 'Star',
                onTap: () => context.read<LeadBloc>().add(ToggleFavorite(lead.id)),
              ),
              const SizedBox(width: 10),
              // Call button
              Expanded(
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.phone, size: 18),
                  label: const Text('Call'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.success,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: () => _makePhoneCall(lead.phone),
                ),
              ),
              const SizedBox(width: 10),
              // WhatsApp button
              Expanded(
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.chat, size: 18),
                  label: const Text('WhatsApp'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF25D366),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: () => _openWhatsApp(lead.phone),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Status and Priority chips (tappable)
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => _showStatusPicker(lead),
                  borderRadius: BorderRadius.circular(8),
                  child: _buildStatusChip(lead),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: InkWell(
                  onTap: () => _showPriorityPicker(lead),
                  borderRadius: BorderRadius.circular(8),
                  child: _buildPriorityChip(lead),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required Color color,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: color, size: 24),
      ),
    );
  }

  // ===== Quick Actions Card =====
  Widget _buildQuickActionsCard(Lead lead, bool isDark) {
    return BlocBuilder<AuthBloc, AuthState>(
      buildWhen: (previous, current) =>
          previous.runtimeType != current.runtimeType ||
          (previous is AuthAuthenticated && current is AuthAuthenticated &&
           previous.user.id != current.user.id),
      builder: (context, authState) {
        final currentUser = authState is AuthAuthenticated ? authState.user : null;
        // Show Query button for ADMIN and Team Lead (LEVEL2) only when viewing someone else's lead
        final canQuery = currentUser != null &&
            (currentUser.isAdmin || currentUser.isTeamLead) &&
            lead.assignedTo != currentUser.id;

        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isDark ? AppColors.cardDark : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isDark ? AppColors.borderDark : AppColors.borderLight,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.notifications_active, size: 18),
                  label: const Text('Followup'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: () => _showFollowupPicker(lead),
                ),
              ),
              if (canQuery) ...[
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.help_outline, size: 18),
                    label: const Text('Query'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      foregroundColor: Colors.orange,
                      side: const BorderSide(color: Colors.orange),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed: () => _showQueryDialog(lead),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  // ===== Lead Details Card =====
  Widget _buildLeadDetailsCard(Lead lead, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.borderDark : AppColors.borderLight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Lead Details',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
            ),
          ),
          const SizedBox(height: 12),

          // Source with color coding
          Row(
            children: [
              Icon(Icons.source, size: 20, color: Colors.grey),
              const SizedBox(width: 12),
              Text(
                'Source',
                style: TextStyle(
                  fontSize: 14,
                  color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                ),
              ),
              const Spacer(),
              _buildSourceChip(lead.source, onTap: () => _showSourcePicker(lead)),
            ],
          ),
          const Divider(height: 20),

          // Requirements
          _buildDetailRow(
            icon: Icons.home_work,
            label: 'Requirements',
            value: lead.requirements?.isNotEmpty == true
                ? lead.requirements!
                : 'Not specified',
            onTap: () => _showTextEditDialog(
              'Requirements',
              lead.requirements ?? '',
              (value) => _updateField(lead, 'requirements', value),
            ),
            isDark: isDark,
          ),
          const Divider(height: 20),

          // Assigned To
          BlocBuilder<AuthBloc, AuthState>(
            buildWhen: (previous, current) =>
                previous.runtimeType != current.runtimeType ||
                (previous is AuthAuthenticated && current is AuthAuthenticated &&
                 previous.user.id != current.user.id),
            builder: (context, authState) {
              final canAssign = authState is AuthAuthenticated &&
                  !authState.user.isRegularUser;
              return _buildDetailRow(
                icon: Icons.person_outline,
                label: 'Assigned To',
                value: lead.assignedToName ?? 'Unassigned',
                onTap: canAssign
                    ? () => _showAssignDialog(lead, (authState as AuthAuthenticated).user)
                    : null,
                isDark: isDark,
              );
            },
          ),
          const Divider(height: 20),

          // Created
          _buildDetailRow(
            icon: Icons.calendar_today,
            label: 'Created',
            value: _formatDate(lead.createdAt),
            onTap: null,
            isDark: isDark,
          ),
          const Divider(height: 20),

          // Inline Notes Section
          _buildNotesSection(lead, isDark),
        ],
      ),
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
    required VoidCallback? onTap,
    required bool isDark,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Icon(icon, size: 20, color: Colors.grey),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark
                          ? AppColors.textSecondaryDark
                          : AppColors.textSecondaryLight,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 15,
                      color: isDark
                          ? AppColors.textPrimaryDark
                          : AppColors.textPrimaryLight,
                    ),
                  ),
                ],
              ),
            ),
            if (onTap != null)
              Icon(
                Icons.chevron_right,
                size: 20,
                color: Colors.grey,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotesSection(Lead lead, bool isDark) {
    final notes = lead.notes;
    final notesList = _parseNotes(notes);
    final noteCount = notesList.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header row
        Row(
          children: [
            Icon(Icons.sticky_note_2, size: 20, color: Colors.grey),
            const SizedBox(width: 12),
            Text(
              'Notes',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isDark
                    ? AppColors.textPrimaryDark
                    : AppColors.textPrimaryLight,
              ),
            ),
            const Spacer(),
            if (noteCount > 0)
              Text(
                '$noteCount previous',
                style: TextStyle(
                  fontSize: 12,
                  color: isDark
                      ? AppColors.textSecondaryDark
                      : AppColors.textSecondaryLight,
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),

        // Text input field
        TextField(
          controller: _noteController,
          decoration: InputDecoration(
            hintText: 'Write a note...',
            hintStyle: TextStyle(
              color: isDark ? Colors.grey[500] : Colors.grey[400],
            ),
            filled: true,
            fillColor: isDark
                ? Colors.grey.shade800.withOpacity(0.5)
                : Colors.grey.shade100,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.all(12),
          ),
          maxLines: 3,
          minLines: 2,
          style: TextStyle(
            fontSize: 14,
            color: isDark
                ? AppColors.textPrimaryDark
                : AppColors.textPrimaryLight,
          ),
        ),
        const SizedBox(height: 8),

        // Add Note button
        Align(
          alignment: Alignment.centerRight,
          child: ElevatedButton.icon(
            onPressed: () => _addNote(lead),
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Add Note'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),

        // Previous notes section (expandable)
        if (noteCount > 0) ...[
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),

          // Previous Notes header
          InkWell(
            onTap: () => setState(() => _isNotesExpanded = !_isNotesExpanded),
            borderRadius: BorderRadius.circular(6),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Text(
                    'Previous Notes',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: isDark
                          ? AppColors.textSecondaryDark
                          : AppColors.textSecondaryLight,
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    _isNotesExpanded ? Icons.expand_less : Icons.expand_more,
                    size: 20,
                    color: Colors.grey,
                  ),
                ],
              ),
            ),
          ),

          // Expanded notes content
          if (_isNotesExpanded) ...[
            const SizedBox(height: 8),
            ...notesList.map((note) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '• ',
                      style: TextStyle(
                        fontSize: 14,
                        color: isDark
                            ? AppColors.textSecondaryDark
                            : AppColors.textSecondaryLight,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        note,
                        style: TextStyle(
                          fontSize: 14,
                          color: isDark
                              ? AppColors.textPrimaryDark
                              : AppColors.textPrimaryLight,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ],
      ],
    );
  }

  void _addNote(Lead lead) {
    final newNote = _noteController.text.trim();
    if (newNote.isEmpty) return;

    _noteController.clear();
    _saveNoteAndLogActivity(lead, newNote);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Note added'), duration: Duration(seconds: 1)),
    );
  }

  List<String> _parseNotes(String? notes) {
    if (notes == null || notes.isEmpty) return [];
    // Split by double newline (paragraph) or by date prefix pattern
    final notesList = notes
        .split(RegExp(r'\n\n|\n(?=\[)'))
        .where((n) => n.trim().isNotEmpty)
        .toList();
    return notesList;
  }

  // ===== Activity Timeline (Expandable) =====
  Future<void> _loadTimeline(int leadId) async {
    if (_isLoadingTimeline) return;
    setState(() => _isLoadingTimeline = true);

    try {
      final apiClient = sl<ApiClient>();
      final response = await apiClient.get('/leads/$leadId/timeline');
      final data = response.data as Map<String, dynamic>;

      if (data['success'] == true && data['data'] != null) {
        setState(() {
          _timelineActivities = data['data'] as List<dynamic>;
          _isLoadingTimeline = false;
        });
      } else {
        setState(() => _isLoadingTimeline = false);
      }
    } catch (e) {
      debugPrint('Failed to load timeline: $e');
      setState(() => _isLoadingTimeline = false);
    }
  }

  Widget _buildActivityCard(Lead lead, bool isDark) {
    final activityCount = lead.activityCount ?? 0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.borderDark : AppColors.borderLight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header - tappable to expand
          InkWell(
            onTap: () {
              setState(() => _isTimelineExpanded = !_isTimelineExpanded);
              if (_isTimelineExpanded && _timelineActivities == null) {
                _loadTimeline(lead.id);
              }
            },
            borderRadius: BorderRadius.circular(8),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.info.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.timeline, color: AppColors.info, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Activity Timeline',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isDark
                              ? AppColors.textPrimaryDark
                              : AppColors.textPrimaryLight,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        activityCount > 0
                            ? '$activityCount activit${activityCount == 1 ? 'y' : 'ies'}'
                            : 'No activities yet',
                        style: TextStyle(
                          fontSize: 13,
                          color: isDark
                              ? AppColors.textSecondaryDark
                              : AppColors.textSecondaryLight,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  _isTimelineExpanded ? Icons.expand_less : Icons.expand_more,
                  color: AppColors.info,
                ),
              ],
            ),
          ),

          // Expanded Timeline Content
          if (_isTimelineExpanded) ...[
            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 12),

            if (_isLoadingTimeline)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              )
            else if (_timelineActivities == null || _timelineActivities!.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Center(
                  child: Column(
                    children: [
                      Icon(Icons.history, size: 40, color: Colors.grey[400]),
                      const SizedBox(height: 8),
                      Text(
                        'No activities recorded',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
              )
            else
              ..._timelineActivities!.take(10).map((activity) {
                return _buildTimelineItem(activity, isDark);
              }),

            // View All / Log Activity buttons
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Log Activity'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                    onPressed: () => context.push(
                      '/leads/${lead.id}/activity?name=${Uri.encodeComponent(lead.name)}',
                    ),
                  ),
                ),
                if (_timelineActivities != null && _timelineActivities!.length > 10) ...[
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.history, size: 18),
                      label: const Text('View All'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                      onPressed: () => context.push(
                        '/leads/${lead.id}/activity?name=${Uri.encodeComponent(lead.name)}',
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTimelineItem(Map<String, dynamic> activity, bool isDark) {
    final type = activity['type']?.toString() ?? 'other';
    final notes = activity['notes']?.toString() ?? '';
    final createdAt = activity['created_at'] != null
        ? DateTime.tryParse(activity['created_at'].toString())
        : null;
    final createdBy = activity['created_by_name']?.toString();

    // Get icon and color based on type
    IconData icon;
    Color color;
    String displayType;

    switch (type.toLowerCase()) {
      case 'lead_created':
        icon = Icons.add_circle;
        color = AppColors.success;
        displayType = 'Lead Created';
        break;
      case 'status_change':
        icon = Icons.flag;
        color = AppColors.warning;
        displayType = 'Status Changed';
        break;
      case 'call':
        icon = Icons.phone;
        color = AppColors.info;
        displayType = 'Call';
        break;
      case 'whatsapp':
        icon = Icons.chat;
        color = const Color(0xFF25D366);
        displayType = 'WhatsApp';
        break;
      case 'sms':
        icon = Icons.sms;
        color = AppColors.primary;
        displayType = 'SMS';
        break;
      case 'email':
        icon = Icons.email;
        color = AppColors.secondary;
        displayType = 'Email';
        break;
      case 'site_visit':
        icon = Icons.location_on;
        color = AppColors.warning;
        displayType = 'Site Visit';
        break;
      case 'meeting':
        icon = Icons.people;
        color = AppColors.primary;
        displayType = 'Meeting';
        break;
      case 'note':
        icon = Icons.note;
        color = Colors.grey;
        displayType = 'Note';
        break;
      case 'priority_change':
        icon = Icons.priority_high;
        color = AppColors.error;
        displayType = 'Priority Changed';
        break;
      case 'lead_assigned':
        icon = Icons.assignment_ind;
        color = AppColors.info;
        displayType = 'Lead Assigned';
        break;
      default:
        icon = Icons.event;
        color = Colors.grey;
        displayType = type.replaceAll('_', ' ').split(' ').map((w) =>
            w.isNotEmpty ? '${w[0].toUpperCase()}${w.substring(1)}' : w).join(' ');
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(icon, size: 16, color: color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      displayType,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                        color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                      ),
                    ),
                    const Spacer(),
                    if (createdAt != null)
                      Text(
                        _formatTimeAgo(createdAt),
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark ? AppColors.textTertiaryDark : AppColors.textTertiaryLight,
                        ),
                      ),
                  ],
                ),
                if (notes.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    notes,
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                if (createdBy != null && createdBy.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    'by $createdBy',
                    style: TextStyle(
                      fontSize: 11,
                      fontStyle: FontStyle.italic,
                      color: isDark ? AppColors.textTertiaryDark : AppColors.textTertiaryLight,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatTimeAgo(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays > 30) {
      return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
    } else if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }

  // ===== Status & Priority Chips =====
  Widget _buildStatusChip(Lead lead) {
    Color backgroundColor;
    Color textColor;

    switch (lead.status.toLowerCase()) {
      case 'new':
        backgroundColor = AppColors.info.withOpacity(0.1);
        textColor = AppColors.info;
        break;
      case 'contacted':
      case 'interested':
        backgroundColor = AppColors.primary.withOpacity(0.1);
        textColor = AppColors.primary;
        break;
      case 'qualified':
      case 'site_visit_planned':
        backgroundColor = AppColors.warning.withOpacity(0.1);
        textColor = AppColors.warning;
        break;
      case 'site_visit_done':
        backgroundColor = AppColors.success.withOpacity(0.1);
        textColor = AppColors.success;
        break;
      case 'negotiation':
        backgroundColor = AppColors.warning.withOpacity(0.1);
        textColor = AppColors.warning;
        break;
      case 'won':
      case 'converted':
        backgroundColor = AppColors.success.withOpacity(0.1);
        textColor = AppColors.success;
        break;
      case 'lost':
        backgroundColor = AppColors.error.withOpacity(0.1);
        textColor = AppColors.error;
        break;
      default:
        backgroundColor = Colors.grey.withOpacity(0.1);
        textColor = Colors.grey;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            lead.displayStatus,
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
          const SizedBox(width: 6),
          Icon(Icons.arrow_drop_down, color: textColor, size: 20),
        ],
      ),
    );
  }

  Widget _buildPriorityChip(Lead lead) {
    Color color;
    IconData icon;

    switch (lead.priority.toLowerCase()) {
      case 'hot':
        color = AppColors.error;
        icon = Icons.whatshot;
        break;
      case 'warm':
        color = AppColors.warning;
        icon = Icons.wb_sunny;
        break;
      default:
        color = AppColors.info;
        icon = Icons.ac_unit;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 6),
          Text(
            lead.priority.toUpperCase(),
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
          const SizedBox(width: 4),
          Icon(Icons.arrow_drop_down, color: color, size: 20),
        ],
      ),
    );
  }

  // ===== Source Color Coding =====
  Color _getSourceColor(String source) {
    switch (source.toLowerCase()) {
      case 'website':
        return const Color(0xFF2196F3); // Blue
      case 'referral':
        return const Color(0xFF4CAF50); // Green
      case 'walk-in':
        return const Color(0xFF9C27B0); // Purple
      case 'social media':
        return const Color(0xFFE91E63); // Pink
      case 'magicbricks':
        return const Color(0xFFFF5722); // Deep Orange
      case '99acres':
        return const Color(0xFF795548); // Brown
      case 'housing.com':
        return const Color(0xFF00BCD4); // Cyan
      case 'facebook':
        return const Color(0xFF1877F2); // Facebook Blue
      case 'instagram':
        return const Color(0xFFE4405F); // Instagram Pink
      case 'google ads':
        return const Color(0xFF34A853); // Google Green
      case 'cold call':
        return const Color(0xFF607D8B); // Blue Grey
      default:
        return const Color(0xFF9E9E9E); // Grey
    }
  }

  IconData _getSourceIcon(String source) {
    switch (source.toLowerCase()) {
      case 'website':
        return Icons.language;
      case 'referral':
        return Icons.people;
      case 'walk-in':
        return Icons.store;
      case 'social media':
        return Icons.share;
      case 'magicbricks':
      case '99acres':
      case 'housing.com':
        return Icons.apartment;
      case 'facebook':
        return Icons.facebook;
      case 'instagram':
        return Icons.camera_alt;
      case 'google ads':
        return Icons.ads_click;
      case 'cold call':
        return Icons.phone_callback;
      default:
        return Icons.source;
    }
  }

  Widget _buildSourceChip(String source, {VoidCallback? onTap}) {
    final color = _getSourceColor(source);
    final icon = _getSourceIcon(source);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 6),
            Text(
              source,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
            if (onTap != null) ...[
              const SizedBox(width: 4),
              Icon(Icons.edit, size: 14, color: color.withOpacity(0.7)),
            ],
          ],
        ),
      ),
    );
  }

  // ===== Followup Picker =====
  void _showFollowupPicker(Lead lead) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Schedule Follow-up Reminder',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'You\'ll get a notification to follow up with ${lead.name}',
              style: TextStyle(color: Colors.grey[600], fontSize: 14),
            ),
            const SizedBox(height: 16),
            _buildFollowupOption(
              icon: Icons.timer,
              label: 'In 30 minutes',
              onTap: () => _scheduleFollowupNotification(lead, const Duration(minutes: 30)),
            ),
            _buildFollowupOption(
              icon: Icons.schedule,
              label: 'In 1 hour',
              onTap: () => _scheduleFollowupNotification(lead, const Duration(hours: 1)),
            ),
            _buildFollowupOption(
              icon: Icons.access_time,
              label: 'In 2 hours',
              onTap: () => _scheduleFollowupNotification(lead, const Duration(hours: 2)),
            ),
            _buildFollowupOption(
              icon: Icons.wb_sunny,
              label: 'Tomorrow 9 AM',
              onTap: () => _scheduleFollowupNotificationForTomorrow(lead),
            ),
            const SizedBox(height: 8),
            // Also show option to go to full followup scheduling page
            SizedBox(
              width: double.infinity,
              child: TextButton.icon(
                icon: const Icon(Icons.calendar_month),
                label: const Text('Schedule for specific date...'),
                onPressed: () {
                  Navigator.pop(context);
                  this.context.push(
                    '/leads/${lead.id}/followups?name=${Uri.encodeComponent(lead.name)}',
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _buildFollowupOption({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(label),
      onTap: () {
        Navigator.pop(context);
        onTap();
      },
      contentPadding: EdgeInsets.zero,
    );
  }

  Future<void> _scheduleFollowupNotification(Lead lead, Duration duration) async {
    final scheduledTime = DateTime.now().add(duration);
    await _scheduleNotification(lead, scheduledTime);
  }

  Future<void> _scheduleFollowupNotificationForTomorrow(Lead lead) async {
    final now = DateTime.now();
    final tomorrow = DateTime(now.year, now.month, now.day + 1, 9, 0);
    await _scheduleNotification(lead, tomorrow);
  }

  Future<void> _scheduleNotification(Lead lead, DateTime scheduledTime) async {
    try {
      final notificationService = LocalNotificationService();
      await notificationService.initialize();

      // Generate unique notification ID based on lead ID and time
      final notificationId = 30000 + lead.id + scheduledTime.millisecondsSinceEpoch % 10000;

      await notificationService.scheduleNotification(
        id: notificationId,
        title: 'Follow up with ${lead.name}',
        body: 'Tap to view lead details',
        scheduledTime: scheduledTime,
        payload: 'lead:${lead.id}',
      );

      if (mounted) {
        final timeDesc = _formatScheduledTime(scheduledTime);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Reminder set for $timeDesc'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to schedule reminder: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  String _formatScheduledTime(DateTime time) {
    final now = DateTime.now();
    final diff = time.difference(now);

    if (diff.inMinutes < 60) {
      return '${diff.inMinutes} minutes';
    } else if (diff.inHours < 24 && time.day == now.day) {
      return '${time.hour}:${time.minute.toString().padLeft(2, '0')} today';
    } else {
      return '${time.day}/${time.month} at ${time.hour}:${time.minute.toString().padLeft(2, '0')}';
    }
  }

  // ===== Edit Dialogs =====

  void _showContactEditDialog(Lead lead) {
    final nameController = TextEditingController(text: lead.name);
    final phoneController = TextEditingController(text: lead.phone);
    final emailController = TextEditingController(text: lead.email ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 16,
          right: 16,
          top: 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Edit Contact Details',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Name *',
                prefixIcon: Icon(Icons.person),
              ),
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: phoneController,
              decoration: const InputDecoration(
                labelText: 'Phone *',
                prefixIcon: Icon(Icons.phone),
              ),
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: emailController,
              decoration: const InputDecoration(
                labelText: 'Email',
                prefixIcon: Icon(Icons.email),
              ),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  final updatedLead = lead.copyWith(
                    name: nameController.text.trim(),
                    phone: phoneController.text.trim(),
                    email: emailController.text.trim().isEmpty
                        ? null
                        : emailController.text.trim(),
                  );
                  this.context.read<LeadBloc>().add(UpdateLeadEvent(updatedLead));
                },
                child: const Text('Save'),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _showStatusPicker(Lead lead) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Update Status',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: LeadStatus.values.map((status) {
                final isSelected = lead.status.toLowerCase() == status;
                return ChoiceChip(
                  label: Text(LeadStatus.displayNames[status] ?? status),
                  selected: isSelected,
                  onSelected: isSelected
                      ? null
                      : (_) {
                          Navigator.pop(context);
                          if (status == 'lost') {
                            _cacheService?.clearTimelineForLostLead(lead.id);
                          }
                          this.context.read<LeadBloc>().add(
                                UpdateLeadStatusEvent(
                                  id: lead.id,
                                  status: status,
                                ),
                              );
                        },
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _showPriorityPicker(Lead lead) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Update Priority',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ...LeadPriority.values.map((priority) {
              final isSelected = lead.priority.toLowerCase() == priority;
              IconData icon;
              Color color;
              switch (priority) {
                case 'hot':
                  icon = Icons.whatshot;
                  color = AppColors.error;
                  break;
                case 'warm':
                  icon = Icons.wb_sunny;
                  color = AppColors.warning;
                  break;
                default:
                  icon = Icons.ac_unit;
                  color = AppColors.info;
              }
              return ListTile(
                leading: Icon(icon, color: color),
                title: Text(LeadPriority.displayNames[priority] ?? priority),
                trailing: isSelected ? const Icon(Icons.check, color: AppColors.success) : null,
                onTap: isSelected
                    ? null
                    : () {
                        Navigator.pop(context);
                        final updatedLead = lead.copyWith(priority: priority);
                        this.context.read<LeadBloc>().add(UpdateLeadEvent(updatedLead));
                      },
              );
            }),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _showSourcePicker(Lead lead) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Update Source',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 300,
              child: ListView.builder(
                itemCount: LeadSource.values.length,
                itemBuilder: (context, index) {
                  final source = LeadSource.values[index];
                  final isSelected = lead.source == source;
                  return ListTile(
                    title: Text(source),
                    trailing: isSelected
                        ? const Icon(Icons.check, color: AppColors.success)
                        : null,
                    onTap: isSelected
                        ? null
                        : () {
                            Navigator.pop(context);
                            final updatedLead = lead.copyWith(source: source);
                            this.context.read<LeadBloc>().add(UpdateLeadEvent(updatedLead));
                          },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showTextEditDialog(String title, String initialValue, Function(String) onSave) {
    final controller = TextEditingController(text: initialValue);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 16,
          right: 16,
          top: 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Edit $title',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              decoration: InputDecoration(
                labelText: title,
                border: const OutlineInputBorder(),
              ),
              maxLines: 4,
              autofocus: true,
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  onSave(controller.text.trim());
                },
                child: const Text('Save'),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _showAddNoteDialog(Lead lead) {
    final controller = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 16,
          right: 16,
          top: 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Add Note',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              decoration: const InputDecoration(
                hintText: 'Enter your note...',
                border: OutlineInputBorder(),
              ),
              maxLines: 4,
              autofocus: true,
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  final newNote = controller.text.trim();
                  if (newNote.isNotEmpty) {
                    _saveNoteAndLogActivity(lead, newNote);
                  }
                },
                child: const Text('Save Note'),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Future<void> _saveNoteAndLogActivity(Lead lead, String newNote) async {
    // Update lead notes
    final existingNotes = lead.notes ?? '';
    final timestamp = _formatDate(DateTime.now());
    final updatedNotes = existingNotes.isEmpty
        ? '[$timestamp] $newNote'
        : '$existingNotes\n\n[$timestamp] $newNote';
    final updatedLead = lead.copyWith(notes: updatedNotes);
    context.read<LeadBloc>().add(UpdateLeadEvent(updatedLead));

    // Log note activity to timeline
    try {
      final apiClient = sl<ApiClient>();
      await apiClient.post('/activities', data: {
        'lead_id': lead.id,
        'type': 'note',
        'notes': newNote,
      });

      // Refresh timeline if expanded
      if (_isTimelineExpanded) {
        _timelineActivities = null;
        _loadTimeline(lead.id);
      }
    } catch (e) {
      debugPrint('Failed to log note activity: $e');
    }
  }

  void _updateField(Lead lead, String field, String value) {
    Lead updatedLead;
    switch (field) {
      case 'requirements':
        updatedLead = lead.copyWith(
          requirements: value.isEmpty ? null : value,
        );
        break;
      case 'notes':
        updatedLead = lead.copyWith(
          notes: value.isEmpty ? null : value,
        );
        break;
      default:
        return;
    }
    context.read<LeadBloc>().add(UpdateLeadEvent(updatedLead));
  }

  // ===== Assignment =====

  Future<void> _showAssignDialog(Lead lead, dynamic currentUser) async {
    List<FilterUser> assignableUsers = [];

    try {
      final apiClient = sl<ApiClient>();

      if (currentUser.isAdmin || currentUser.isHR) {
        final response = await apiClient.get('/users');
        if (response.data['success'] == true) {
          final data = response.data['data'];
          List<dynamic> usersData = [];
          if (data is List) {
            usersData = data;
          } else if (data is Map) {
            usersData = data['users'] as List? ?? [];
          }
          assignableUsers = usersData.map((u) => FilterUser(
            id: u['id'] as int,
            name: u['name'] as String,
          )).toList();
        }
      } else if (currentUser.isTeamLead) {
        assignableUsers.add(FilterUser(id: currentUser.id, name: '${currentUser.name} (Me)'));
        final response = await apiClient.get('/users/team/${currentUser.id}');
        if (response.data['success'] == true) {
          final data = response.data['data'];
          List<dynamic> usersData = [];
          if (data is List) {
            usersData = data;
          } else if (data is Map) {
            usersData = data['team'] as List? ?? data['members'] as List? ?? data['users'] as List? ?? [];
          }
          for (final u in usersData) {
            final userId = u['id'] as int;
            if (userId != currentUser.id) {
              assignableUsers.add(FilterUser(id: userId, name: u['name'] as String));
            }
          }
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading users: $e')),
        );
      }
      return;
    }

    if (assignableUsers.isEmpty || !mounted) return;

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Assign Lead'),
        content: SizedBox(
          width: double.maxFinite,
          height: 300,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: assignableUsers.length,
            itemBuilder: (context, index) {
              final user = assignableUsers[index];
              final isCurrentAssignee = lead.assignedTo == user.id;

              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: isCurrentAssignee
                      ? AppColors.success
                      : AppColors.primary.withOpacity(0.2),
                  child: Text(
                    user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                    style: TextStyle(
                      color: isCurrentAssignee ? Colors.white : AppColors.primary,
                    ),
                  ),
                ),
                title: Text(user.name),
                trailing: isCurrentAssignee
                    ? const Icon(Icons.check_circle, color: AppColors.success)
                    : null,
                onTap: isCurrentAssignee
                    ? null
                    : () {
                        Navigator.pop(dialogContext);
                        _assignLead(lead.id, user.id, user.name);
                      },
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  Future<void> _assignLead(int leadId, int userId, String userName) async {
    try {
      final apiClient = sl<ApiClient>();
      await apiClient.post('/leads/$leadId/assign', data: {'user_id': userId});

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lead assigned to $userName'),
            backgroundColor: AppColors.success,
          ),
        );
        context.read<LeadBloc>().add(GetLeadDetail(leadId));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to assign lead: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  // ===== Menu Actions =====

  void _handleMenuAction(String action, Lead lead) {
    switch (action) {
      case 'delete':
        _showDeleteConfirmation(lead);
        break;
    }
  }

  void _showDeleteConfirmation(Lead lead) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Lead'),
        content: Text('Are you sure you want to delete "${lead.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _cacheService?.invalidateLeadCache(lead.id);
              this.context.read<LeadBloc>().add(DeleteLeadEvent(lead.id));
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  // ===== Query Dialog =====
  void _showQueryDialog(Lead lead) {
    // Check if lead is assigned
    if (lead.assignedTo == null || lead.assignedTo == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('This lead is not assigned to anyone. Please assign the lead first.'),
          backgroundColor: AppColors.warning,
          duration: Duration(seconds: 3),
        ),
      );
      return;
    }

    final queryController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (sheetContext) => BlocProvider(
        create: (_) => sl<QueryBloc>(),
        child: BlocConsumer<QueryBloc, QueryState>(
          listener: (context, state) {
            if (state is QueryOperationSuccess) {
              Navigator.pop(sheetContext);
              ScaffoldMessenger.of(this.context).showSnackBar(
                SnackBar(
                  content: Text('Query sent to ${lead.assignedToName ?? "Assignee"}'),
                  backgroundColor: AppColors.success,
                ),
              );
            } else if (state is QueryError) {
              ScaffoldMessenger.of(this.context).showSnackBar(
                SnackBar(
                  content: Text('Failed to send query: ${state.message}'),
                  backgroundColor: AppColors.error,
                ),
              );
            }
          },
          builder: (context, state) {
            final isLoading = state is QueryOperationInProgress;

            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
                left: 16,
                right: 16,
                top: 16,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.orange.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.help_outline, color: Colors.orange, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Query to ${lead.assignedToName ?? "Assignee"}',
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'About: ${lead.name}',
                              style: TextStyle(color: Colors.grey[600], fontSize: 14),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: queryController,
                    maxLines: 3,
                    enabled: !isLoading,
                    decoration: const InputDecoration(
                      hintText: 'What is the current status of this lead?',
                      border: OutlineInputBorder(),
                      labelText: 'Your query',
                    ),
                    autofocus: true,
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: isLoading
                          ? null
                          : () {
                              final message = queryController.text.trim();
                              if (message.isEmpty) {
                                ScaffoldMessenger.of(this.context).showSnackBar(
                                  const SnackBar(content: Text('Please enter a query message')),
                                );
                                return;
                              }
                              context.read<QueryBloc>().add(RaiseQueryEvent(
                                leadId: lead.id,
                                queryText: message,
                                priority: 'normal',
                              ));
                            },
                      icon: isLoading
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.send),
                      label: Text(isLoading ? 'Sending...' : 'Send Query'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // ===== Utility Methods =====

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }

  Future<void> _makePhoneCall(String phone) async {
    final uri = Uri(scheme: 'tel', path: phone);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> _openWhatsApp(String phone) async {
    if (phone.isEmpty || phone == 'N/A') {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Invalid phone number')),
        );
      }
      return;
    }

    String cleanPhone = phone.replaceAll(RegExp(r'[^\d]'), '');
    cleanPhone = cleanPhone.replaceFirst(RegExp(r'^0+'), '');

    if (cleanPhone.length < 10) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Phone number too short')),
        );
      }
      return;
    }

    if (cleanPhone.length == 10) {
      cleanPhone = '91$cleanPhone';
    }

    final uri = Uri.parse('https://wa.me/$cleanPhone');

    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not open WhatsApp: $e')),
        );
      }
    }
  }

  Future<void> _sendEmail(String email) async {
    final uri = Uri(scheme: 'mailto', path: email);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }
}
