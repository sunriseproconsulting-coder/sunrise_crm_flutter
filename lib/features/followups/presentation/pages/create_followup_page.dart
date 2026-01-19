import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../domain/entities/followup.dart';
import '../bloc/followup_bloc.dart';
import '../bloc/followup_event.dart';
import '../bloc/followup_state.dart';

class CreateFollowupPage extends StatefulWidget {
  final int? leadId;
  final String? leadName;
  final Followup? existingFollowup;

  const CreateFollowupPage({
    super.key,
    this.leadId,
    this.leadName,
    this.existingFollowup,
  });

  @override
  State<CreateFollowupPage> createState() => _CreateFollowupPageState();
}

class _CreateFollowupPageState extends State<CreateFollowupPage> {
  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();

  int? _selectedLeadId;
  String? _selectedLeadName;
  DateTime _scheduledDate = DateTime.now().add(const Duration(hours: 1));
  TimeOfDay _scheduledTime = TimeOfDay.now();
  String _selectedType = FollowupType.call;
  String _selectedPriority = FollowupPriority.medium;

  bool get isEditing => widget.existingFollowup != null;

  @override
  void initState() {
    super.initState();
    if (widget.existingFollowup != null) {
      final f = widget.existingFollowup!;
      _selectedLeadId = f.leadId;
      _selectedLeadName = f.leadName;
      _scheduledDate = f.scheduledAt;
      _scheduledTime = TimeOfDay.fromDateTime(f.scheduledAt);
      _selectedType = f.type;
      _selectedPriority = f.priority;
      _notesController.text = f.notes ?? '';
    } else if (widget.leadId != null) {
      _selectedLeadId = widget.leadId;
      _selectedLeadName = widget.leadName;
    }
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  DateTime get _combinedDateTime {
    return DateTime(
      _scheduledDate.year,
      _scheduledDate.month,
      _scheduledDate.day,
      _scheduledTime.hour,
      _scheduledTime.minute,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Follow-up' : 'New Follow-up'),
      ),
      body: BlocListener<FollowupBloc, FollowupState>(
        listener: (context, state) {
          if (state is FollowupCreated || state is FollowupUpdated) {
            context.pop(true);
          } else if (state is FollowupError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Lead Selection
              if (!isEditing && widget.leadId == null) ...[
                Text(
                  'Select Lead',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                InkWell(
                  onTap: _selectLead,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border.all(color: theme.colorScheme.outline),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.person,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            _selectedLeadName ?? 'Tap to select a lead',
                            style: TextStyle(
                              color: _selectedLeadName != null
                                  ? null
                                  : theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.chevron_right,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ] else ...[
                // Show selected lead info
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.person,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        _selectedLeadName ?? 'Lead #${_selectedLeadId}',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],

              // Follow-up Type
              Text(
                'Type',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _buildTypeChip(FollowupType.call, 'Call', Icons.phone),
                  _buildTypeChip(FollowupType.meeting, 'Meeting', Icons.people),
                  _buildTypeChip(FollowupType.siteVisit, 'Site Visit', Icons.location_on),
                  _buildTypeChip(FollowupType.whatsapp, 'WhatsApp', Icons.chat),
                  _buildTypeChip(FollowupType.email, 'Email', Icons.email),
                ],
              ),

              const SizedBox(height: 24),

              // Date & Time
              Text(
                'Schedule',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: _selectDate,
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          border: Border.all(color: theme.colorScheme.outline),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.calendar_today,
                              size: 20,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 8),
                            Text(DateFormat('MMM d, y').format(_scheduledDate)),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: InkWell(
                      onTap: _selectTime,
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          border: Border.all(color: theme.colorScheme.outline),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.access_time,
                              size: 20,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 8),
                            Text(_scheduledTime.format(context)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Quick schedule options
              Wrap(
                spacing: 8,
                children: [
                  ActionChip(
                    label: const Text('In 1 hour'),
                    onPressed: () {
                      final newTime = DateTime.now().add(const Duration(hours: 1));
                      setState(() {
                        _scheduledDate = newTime;
                        _scheduledTime = TimeOfDay.fromDateTime(newTime);
                      });
                    },
                  ),
                  ActionChip(
                    label: const Text('Tomorrow 10 AM'),
                    onPressed: () {
                      final tomorrow = DateTime.now().add(const Duration(days: 1));
                      setState(() {
                        _scheduledDate = DateTime(tomorrow.year, tomorrow.month, tomorrow.day, 10, 0);
                        _scheduledTime = const TimeOfDay(hour: 10, minute: 0);
                      });
                    },
                  ),
                  ActionChip(
                    label: const Text('Next Week'),
                    onPressed: () {
                      final nextWeek = DateTime.now().add(const Duration(days: 7));
                      setState(() {
                        _scheduledDate = DateTime(nextWeek.year, nextWeek.month, nextWeek.day, 10, 0);
                        _scheduledTime = const TimeOfDay(hour: 10, minute: 0);
                      });
                    },
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Priority
              Text(
                'Priority',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(child: _buildPriorityChip(FollowupPriority.low, 'Low', Colors.green)),
                  const SizedBox(width: 8),
                  Expanded(child: _buildPriorityChip(FollowupPriority.medium, 'Medium', Colors.orange)),
                  const SizedBox(width: 8),
                  Expanded(child: _buildPriorityChip(FollowupPriority.high, 'High', Colors.red)),
                ],
              ),

              const SizedBox(height: 24),

              // Notes
              Text(
                'Notes (Optional)',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _notesController,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: 'Add any notes for this follow-up...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // Submit Button
              BlocBuilder<FollowupBloc, FollowupState>(
                builder: (context, state) {
                  final isLoading = state is FollowupOperationInProgress;

                  return FilledButton(
                    onPressed: isLoading ? null : _submit,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.all(16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: isLoading
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            isEditing ? 'Update Follow-up' : 'Create Follow-up',
                            style: const TextStyle(fontSize: 16),
                          ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTypeChip(String type, String label, IconData icon) {
    final isSelected = _selectedType == type;
    final theme = Theme.of(context);

    return FilterChip(
      selected: isSelected,
      showCheckmark: false,
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 18,
            color: isSelected ? theme.colorScheme.onPrimaryContainer : null,
          ),
          const SizedBox(width: 6),
          Text(label),
        ],
      ),
      onSelected: (selected) {
        if (selected) {
          setState(() => _selectedType = type);
        }
      },
    );
  }

  Widget _buildPriorityChip(String priority, String label, Color color) {
    final isSelected = _selectedPriority == priority;

    return InkWell(
      onTap: () => setState(() => _selectedPriority = priority),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.2) : null,
          border: Border.all(
            color: isSelected ? color : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? color : null,
              fontWeight: isSelected ? FontWeight.w600 : null,
            ),
          ),
        ),
      ),
    );
  }

  void _selectLead() {
    // Navigate to lead selection page
    context.push('/leads/select').then((result) {
      if (result != null && result is Map<String, dynamic>) {
        setState(() {
          _selectedLeadId = result['id'] as int;
          _selectedLeadName = result['name'] as String;
        });
      }
    });
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _scheduledDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (picked != null) {
      setState(() => _scheduledDate = picked);
    }
  }

  Future<void> _selectTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _scheduledTime,
    );

    if (picked != null) {
      setState(() => _scheduledTime = picked);
    }
  }

  void _submit() {
    if (_selectedLeadId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a lead'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_combinedDateTime.isBefore(DateTime.now())) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Scheduled time must be in the future'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final bloc = context.read<FollowupBloc>();

    if (isEditing) {
      bloc.add(UpdateFollowupEvent(
        id: widget.existingFollowup!.id,
        scheduledAt: _combinedDateTime,
        type: _selectedType,
        priority: _selectedPriority,
        notes: _notesController.text.isEmpty ? null : _notesController.text,
      ));
    } else {
      bloc.add(CreateFollowupEvent(
        leadId: _selectedLeadId!,
        scheduledAt: _combinedDateTime,
        type: _selectedType,
        priority: _selectedPriority,
        notes: _notesController.text.isEmpty ? null : _notesController.text,
      ));
    }
  }
}
