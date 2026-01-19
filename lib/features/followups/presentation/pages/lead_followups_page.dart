import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../domain/entities/followup.dart';
import '../bloc/followup_bloc.dart';
import '../bloc/followup_event.dart';
import '../bloc/followup_state.dart';
import '../widgets/followup_card.dart';

class LeadFollowupsPage extends StatefulWidget {
  final int leadId;
  final String? leadName;

  const LeadFollowupsPage({
    super.key,
    required this.leadId,
    this.leadName,
  });

  @override
  State<LeadFollowupsPage> createState() => _LeadFollowupsPageState();
}

class _LeadFollowupsPageState extends State<LeadFollowupsPage> {
  @override
  void initState() {
    super.initState();
    context.read<FollowupBloc>().add(LoadLeadFollowups(widget.leadId));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.leadName != null
            ? '${widget.leadName}\'s Follow-ups'
            : 'Lead Follow-ups'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<FollowupBloc>().add(LoadLeadFollowups(widget.leadId));
            },
          ),
        ],
      ),
      body: BlocConsumer<FollowupBloc, FollowupState>(
        listener: (context, state) {
          if (state is FollowupCompleted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Follow-up completed'),
                backgroundColor: Colors.green,
              ),
            );
            context.read<FollowupBloc>().add(LoadLeadFollowups(widget.leadId));
          } else if (state is FollowupSnoozed) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Follow-up snoozed'),
                backgroundColor: Colors.orange,
              ),
            );
            context.read<FollowupBloc>().add(LoadLeadFollowups(widget.leadId));
          } else if (state is FollowupCancelled) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Follow-up cancelled'),
                backgroundColor: Colors.grey,
              ),
            );
            context.read<FollowupBloc>().add(LoadLeadFollowups(widget.leadId));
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
          if (state is FollowupLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is LeadFollowupsLoaded) {
            if (state.followups.isEmpty) {
              return _buildEmptyState();
            }

            return RefreshIndicator(
              onRefresh: () async {
                context.read<FollowupBloc>().add(LoadLeadFollowups(widget.leadId));
              },
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: state.followups.length,
                itemBuilder: (context, index) {
                  final followup = state.followups[index];
                  return FollowupCard(
                    followup: followup,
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

          if (state is FollowupError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 48, color: Colors.red.shade300),
                  const SizedBox(height: 16),
                  Text(state.message),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      context.read<FollowupBloc>().add(LoadLeadFollowups(widget.leadId));
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          return const Center(child: CircularProgressIndicator());
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(
          '/followups/create?leadId=${widget.leadId}&leadName=${widget.leadName ?? ''}',
        ),
        icon: const Icon(Icons.add),
        label: const Text('New Follow-up'),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.event_note,
            size: 64,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            'No follow-ups for this lead',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => context.push(
              '/followups/create?leadId=${widget.leadId}&leadName=${widget.leadName ?? ''}',
            ),
            icon: const Icon(Icons.add),
            label: const Text('Create Follow-up'),
          ),
        ],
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
        content: Text('Are you sure you want to cancel this follow-up?'),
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
