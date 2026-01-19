import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/widgets/skeleton_loading.dart';
import '../../../dashboard/presentation/pages/main_shell.dart';
import '../../domain/entities/followup.dart';
import '../bloc/followup_bloc.dart';
import '../bloc/followup_event.dart';
import '../bloc/followup_state.dart';
import '../widgets/followup_card.dart';

class FollowupListPage extends StatefulWidget {
  const FollowupListPage({super.key});

  @override
  State<FollowupListPage> createState() => _FollowupListPageState();
}

class _FollowupListPageState extends State<FollowupListPage>
    with SingleTickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  late TabController _tabController;
  final Set<int> _loadedTabs = {};  // Track which tabs have been loaded

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(_onTabChanged);

    // Only load if no data exists (smart loading)
    final currentState = context.read<FollowupBloc>().state;
    if (currentState is! FollowupsLoaded) {
      _loadTabData(0);
      context.read<FollowupBloc>().add(const LoadFollowupCounts());
      _loadedTabs.add(0);
    } else {
      // Data exists, mark all tabs as potentially loaded
      _loadedTabs.addAll([0, 1, 2, 3]);
    }
  }

  @override
  void dispose() {
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    super.dispose();
  }

  void _onTabChanged() {
    if (_tabController.indexIsChanging) return;
    final index = _tabController.index;

    // Only load if this tab hasn't been loaded yet
    if (!_loadedTabs.contains(index)) {
      _loadTabData(index);
      _loadedTabs.add(index);
    }
  }

  void _loadTabData(int index) {
    final bloc = context.read<FollowupBloc>();
    switch (index) {
      case 0:
        bloc.add(const LoadTodayFollowups());
        break;
      case 1:
        bloc.add(const LoadOverdueFollowups());
        break;
      case 2:
        bloc.add(const LoadUpcomingFollowups());
        break;
      case 3:
        bloc.add(const LoadFollowups());
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required for AutomaticKeepAliveClientMixin
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () {
            MainShellScope.of(context)?.openDrawer();
          },
        ),
        title: const Text('Follow-ups'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => _loadTabData(_tabController.index),
            tooltip: 'Refresh',
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: [
            _buildTab('Today', 'today'),
            _buildTab('Overdue', 'overdue'),
            _buildTab('Upcoming', 'upcoming'),
            const Tab(text: 'All'),
          ],
        ),
      ),
      body: BlocConsumer<FollowupBloc, FollowupState>(
        // Only rebuild on content-related states, not operation states
        buildWhen: (previous, current) =>
            current is FollowupLoading ||
            current is FollowupsLoaded ||
            current is TodayFollowupsLoaded ||
            current is OverdueFollowupsLoaded ||
            current is UpcomingFollowupsLoaded ||
            current is FollowupOperationInProgress,
        listenWhen: (previous, current) =>
            current is FollowupCompleted ||
            current is FollowupSnoozed ||
            current is FollowupCancelled ||
            current is FollowupError,
        listener: (context, state) {
          if (state is FollowupCompleted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Follow-up completed'),
                backgroundColor: Colors.green,
              ),
            );
            _loadTabData(_tabController.index);
            context.read<FollowupBloc>().add(const LoadFollowupCounts());
          } else if (state is FollowupSnoozed) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Follow-up snoozed'),
                backgroundColor: Colors.orange,
              ),
            );
            _loadTabData(_tabController.index);
            context.read<FollowupBloc>().add(const LoadFollowupCounts());
          } else if (state is FollowupCancelled) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Follow-up cancelled'),
                backgroundColor: Colors.grey,
              ),
            );
            _loadTabData(_tabController.index);
            context.read<FollowupBloc>().add(const LoadFollowupCounts());
          } else if (state is FollowupCreated) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Follow-up created'),
                backgroundColor: Colors.green,
              ),
            );
            _loadTabData(_tabController.index);
            context.read<FollowupBloc>().add(const LoadFollowupCounts());
          } else if (state is FollowupError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        builder: (context, state) {
          return TabBarView(
            controller: _tabController,
            children: [
              _buildFollowupList(context, state, 'today'),
              _buildFollowupList(context, state, 'overdue'),
              _buildFollowupList(context, state, 'upcoming'),
              _buildFollowupList(context, state, 'all'),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/followups/create'),
        icon: const Icon(Icons.add),
        label: const Text('New Follow-up'),
      ),
    );
  }

  Widget _buildTab(String label, String countKey) {
    return BlocBuilder<FollowupBloc, FollowupState>(
      buildWhen: (previous, current) => current is FollowupCountsLoaded,
      builder: (context, state) {
        int count = 0;
        if (state is FollowupCountsLoaded) {
          count = state.counts[countKey] ?? 0;
        }

        return Tab(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label),
              if (count > 0) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: countKey == 'overdue' ? Colors.red : Theme.of(context).colorScheme.primary,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    count.toString(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildFollowupList(BuildContext context, FollowupState state, String type) {
    if (state is FollowupLoading || state is FollowupOperationInProgress) {
      return const Padding(
        padding: EdgeInsets.all(12),
        child: FollowupListSkeleton(itemCount: 5),
      );
    }

    List<Followup> followups = [];

    if (type == 'today' && state is TodayFollowupsLoaded) {
      followups = state.followups;
    } else if (type == 'overdue' && state is OverdueFollowupsLoaded) {
      followups = state.followups;
    } else if (type == 'upcoming' && state is UpcomingFollowupsLoaded) {
      followups = state.followups;
    } else if (type == 'all' && state is FollowupsLoaded) {
      followups = state.followups;
    }

    if (followups.isEmpty) {
      return _buildEmptyState(type);
    }

    return RefreshIndicator(
      onRefresh: () async {
        _loadTabData(_tabController.index);
      },
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 6),
        itemCount: followups.length,
        addAutomaticKeepAlives: false,
        itemBuilder: (context, index) {
          final followup = followups[index];
          return FollowupCard(
            key: ValueKey(followup.id),
            followup: followup,
            onTap: () => _showFollowupDetails(context, followup),
            onComplete: () => _showCompleteDialog(context, followup),
            onSnooze: () => _showSnoozeDialog(context, followup),
            onCancel: () => _showCancelDialog(context, followup),
            onCall: followup.leadPhone != null
                ? () => _makePhoneCall(followup.leadPhone!)
                : null,
          );
        },
      ),
    );
  }

  Widget _buildEmptyState(String type) {
    String message;
    IconData icon;

    switch (type) {
      case 'today':
        message = 'No follow-ups scheduled for today';
        icon = Icons.today;
        break;
      case 'overdue':
        message = 'No overdue follow-ups';
        icon = Icons.check_circle;
        break;
      case 'upcoming':
        message = 'No upcoming follow-ups';
        icon = Icons.event;
        break;
      default:
        message = 'No follow-ups found';
        icon = Icons.event_note;
    }

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 64,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 12),
          Text(
            message,
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey.shade600,
            ),
          ),
          if (type != 'overdue') ...[
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () => context.push('/followups/create'),
              icon: const Icon(Icons.add),
              label: const Text('Create Follow-up'),
            ),
          ],
        ],
      ),
    );
  }

  void _showFollowupDetails(BuildContext context, Followup followup) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => _FollowupDetailsSheet(
        followup: followup,
        onComplete: () {
          Navigator.pop(context);
          _showCompleteDialog(context, followup);
        },
        onSnooze: () {
          Navigator.pop(context);
          _showSnoozeDialog(context, followup);
        },
        onCancel: () {
          Navigator.pop(context);
          _showCancelDialog(context, followup);
        },
        onEdit: () {
          Navigator.pop(context);
          context.push('/followups/edit/${followup.id}', extra: followup);
        },
        onViewLead: () {
          Navigator.pop(context);
          context.push('/leads/${followup.leadId}');
        },
      ),
    );
  }

  void _showCompleteDialog(BuildContext context, Followup followup) {
    final notesController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Complete Follow-up'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Mark follow-up with ${followup.leadName} as completed?'),
            const SizedBox(height: 16),
            TextField(
              controller: notesController,
              decoration: const InputDecoration(
                labelText: 'Completion Notes (Optional)',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              context.read<FollowupBloc>().add(CompleteFollowupEvent(
                    id: followup.id,
                    completionNotes: notesController.text.isEmpty
                        ? null
                        : notesController.text,
                  ));
            },
            child: const Text('Complete'),
          ),
        ],
      ),
    );
  }

  void _showSnoozeDialog(BuildContext context, Followup followup) {
    DateTime selectedDate = DateTime.now().add(const Duration(hours: 1));

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Snooze Follow-up'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Snooze until:'),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildSnoozeOption(
                  context,
                  '1 Hour',
                  DateTime.now().add(const Duration(hours: 1)),
                  followup,
                  dialogContext,
                ),
                _buildSnoozeOption(
                  context,
                  '3 Hours',
                  DateTime.now().add(const Duration(hours: 3)),
                  followup,
                  dialogContext,
                ),
                _buildSnoozeOption(
                  context,
                  'Tomorrow',
                  DateTime.now().add(const Duration(days: 1)),
                  followup,
                  dialogContext,
                ),
                _buildSnoozeOption(
                  context,
                  'Next Week',
                  DateTime.now().add(const Duration(days: 7)),
                  followup,
                  dialogContext,
                ),
              ],
            ),
          ],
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

  Widget _buildSnoozeOption(
    BuildContext parentContext,
    String label,
    DateTime snoozeUntil,
    Followup followup,
    BuildContext dialogContext,
  ) {
    return ActionChip(
      label: Text(label),
      onPressed: () {
        Navigator.pop(dialogContext);
        parentContext.read<FollowupBloc>().add(SnoozeFollowupEvent(
              id: followup.id,
              snoozeUntil: snoozeUntil,
            ));
      },
    );
  }

  void _showCancelDialog(BuildContext context, Followup followup) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cancel Follow-up'),
        content: Text('Are you sure you want to cancel this follow-up with ${followup.leadName}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('No'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(dialogContext);
              context.read<FollowupBloc>().add(CancelFollowupEvent(followup.id));
            },
            child: const Text('Yes, Cancel'),
          ),
        ],
      ),
    );
  }

  Future<void> _makePhoneCall(String phoneNumber) async {
    final uri = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }
}

class _FollowupDetailsSheet extends StatelessWidget {
  final Followup followup;
  final VoidCallback onComplete;
  final VoidCallback onSnooze;
  final VoidCallback onCancel;
  final VoidCallback onEdit;
  final VoidCallback onViewLead;

  const _FollowupDetailsSheet({
    required this.followup,
    required this.onComplete,
    required this.onSnooze,
    required this.onCancel,
    required this.onEdit,
    required this.onViewLead,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isCompleted = followup.status == FollowupStatus.completed;
    final isCancelled = followup.status == FollowupStatus.cancelled;
    final isPending = !isCompleted && !isCancelled;

    return DraggableScrollableSheet(
      initialChildSize: 0.5,
      minChildSize: 0.3,
      maxChildSize: 0.9,
      expand: false,
      builder: (context, scrollController) {
        return SingleChildScrollView(
          controller: scrollController,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Header
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          followup.leadName,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (followup.leadPhone != null)
                          Text(
                            followup.leadPhone!,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                  TextButton.icon(
                    onPressed: onViewLead,
                    icon: const Icon(Icons.open_in_new, size: 18),
                    label: const Text('View Lead'),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Details
              _buildDetailRow(context, Icons.event, 'Type', _formatType(followup.type)),
              _buildDetailRow(context, Icons.flag, 'Priority', followup.priority),
              _buildDetailRow(context, Icons.schedule, 'Scheduled', _formatDateTime(followup.scheduledAt)),
              _buildDetailRow(context, Icons.info_outline, 'Status', followup.status),

              if (followup.notes != null && followup.notes!.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(
                  'Notes',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  followup.notes!,
                  style: theme.textTheme.bodyMedium,
                ),
              ],

              if (followup.completionNotes != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.check_circle, color: Colors.green.shade700, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            'Completion Notes',
                            style: TextStyle(
                              color: Colors.green.shade700,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(followup.completionNotes!),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 32),

              // Actions
              if (isPending) ...[
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: onComplete,
                        icon: const Icon(Icons.check),
                        label: const Text('Complete'),
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.green,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: onSnooze,
                        icon: const Icon(Icons.snooze),
                        label: const Text('Snooze'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: onEdit,
                        icon: const Icon(Icons.edit),
                        label: const Text('Edit'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: onCancel,
                        icon: const Icon(Icons.close),
                        label: const Text('Cancel'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,
                        ),
                      ),
                    ),
                  ],
                ),
              ],

              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(BuildContext context, IconData icon, String label, String value) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 12),
          Text(
            '$label:',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  String _formatType(String type) {
    return type.replaceAll('_', ' ').split(' ').map((word) {
      if (word.isEmpty) return word;
      return word[0].toUpperCase() + word.substring(1);
    }).join(' ');
  }

  String _formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = dateTime.difference(now);

    if (difference.isNegative) {
      return 'Overdue';
    }

    if (difference.inDays == 0) {
      final hour = dateTime.hour > 12 ? dateTime.hour - 12 : dateTime.hour;
      final period = dateTime.hour >= 12 ? 'PM' : 'AM';
      return 'Today at ${hour == 0 ? 12 : hour}:${dateTime.minute.toString().padLeft(2, '0')} $period';
    }

    if (difference.inDays == 1) {
      return 'Tomorrow';
    }

    return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
  }
}
