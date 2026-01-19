import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../domain/entities/lead.dart';
import '../bloc/lead_bloc.dart';
import '../bloc/lead_event.dart';
import '../bloc/lead_state.dart';

class CreateLeadPage extends StatefulWidget {
  final Lead? editLead;

  const CreateLeadPage({
    super.key,
    this.editLead,
  });

  @override
  State<CreateLeadPage> createState() => _CreateLeadPageState();
}

class _CreateLeadPageState extends State<CreateLeadPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _requirementsController = TextEditingController();
  final _notesController = TextEditingController();

  String _selectedStatus = 'new';
  String _selectedPriority = 'cold';
  String _selectedSource = 'Walk-in';

  bool get isEditing => widget.editLead != null;

  @override
  void initState() {
    super.initState();
    if (widget.editLead != null) {
      _populateFields(widget.editLead!);
    }
  }

  void _populateFields(Lead lead) {
    _nameController.text = lead.name;
    _phoneController.text = lead.phone;
    _emailController.text = lead.email ?? '';
    _requirementsController.text = lead.requirements ?? '';
    _notesController.text = lead.notes ?? '';
    _selectedStatus = lead.status;
    _selectedPriority = lead.priority;
    _selectedSource = lead.source;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _requirementsController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<LeadBloc, LeadState>(
      listener: (context, state) {
        if (state is LeadOperationSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.success,
              duration: const Duration(milliseconds: 500),
            ),
          );
          context.pop();
        } else if (state is LeadError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(isEditing ? 'Edit Lead' : 'Create Lead'),
        ),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(12),
            children: [
              _buildSectionTitle('Contact Information'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Name *',
                  prefixIcon: Icon(Icons.person),
                  isDense: true,
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(
                  labelText: 'Phone *',
                  hintText: '10 digit mobile number',
                  prefixIcon: Icon(Icons.phone),
                  isDense: true,
                ),
                keyboardType: TextInputType.phone,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter phone number';
                  }
                  final digits = value.replaceAll(RegExp(r'[^0-9]'), '');
                  if (digits.length != 10) {
                    return 'Phone must be 10 digits';
                  }
                  if (!RegExp(r'^[6-9]').hasMatch(digits)) {
                    return 'Phone must start with 6, 7, 8 or 9';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.email),
                  isDense: true,
                ),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 16),
              _buildSectionTitle('Lead Status'),
              const SizedBox(height: 8),
              _buildStatusDropdown(),
              const SizedBox(height: 10),
              _buildPrioritySelector(),
              const SizedBox(height: 16),
              _buildSectionTitle('Lead Source'),
              const SizedBox(height: 8),
              _buildSourceDropdown(),
              const SizedBox(height: 16),
              _buildSectionTitle('Requirements'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _requirementsController,
                decoration: const InputDecoration(
                  labelText: 'Requirements',
                  hintText: 'E.g., 2BHK in Baner, Budget 50-70L',
                  prefixIcon: Icon(Icons.description),
                  alignLabelWithHint: true,
                  isDense: true,
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 16),
              _buildSectionTitle('Additional Notes'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(
                  labelText: 'Notes',
                  alignLabelWithHint: true,
                  isDense: true,
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 20),
              BlocBuilder<LeadBloc, LeadState>(
                // Only rebuild when operation in progress changes
                buildWhen: (previous, current) =>
                    (previous is LeadOperationInProgress) != (current is LeadOperationInProgress),
                builder: (context, state) {
                  final isLoading = state is LeadOperationInProgress;
                  return ElevatedButton(
                    onPressed: isLoading ? null : _submitForm,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(isEditing ? 'Update Lead' : 'Create Lead'),
                  );
                },
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
    );
  }

  Widget _buildStatusDropdown() {
    return DropdownButtonFormField<String>(
      value: _selectedStatus,
      decoration: const InputDecoration(
        labelText: 'Status',
        prefixIcon: Icon(Icons.flag),
      ),
      items: LeadStatus.values.map((status) {
        return DropdownMenuItem(
          value: status,
          child: Text(status.replaceAll('_', ' ').toUpperCase()),
        );
      }).toList(),
      onChanged: (value) {
        if (value != null) {
          setState(() => _selectedStatus = value);
        }
      },
    );
  }

  Widget _buildPrioritySelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Priority',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 8),
        Row(
          children: LeadPriority.values.map((priority) {
            final isSelected = _selectedPriority == priority;
            Color color;
            IconData icon;

            switch (priority) {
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

            return Expanded(
              child: Padding(
                padding: const EdgeInsets.only(right: 8),
                child: InkWell(
                  onTap: () => setState(() => _selectedPriority = priority),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? color.withValues(alpha: 0.2)
                          : Colors.grey.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isSelected ? color : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: Column(
                      children: [
                        Icon(icon, color: isSelected ? color : Colors.grey),
                        const SizedBox(height: 4),
                        Text(
                          priority.toUpperCase(),
                          style: TextStyle(
                            color: isSelected ? color : Colors.grey,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildSourceDropdown() {
    return DropdownButtonFormField<String>(
      value: _selectedSource,
      decoration: const InputDecoration(
        labelText: 'Source',
        prefixIcon: Icon(Icons.source),
      ),
      items: LeadSource.values.map((source) {
        return DropdownMenuItem(
          value: source,
          child: Text(source),
        );
      }).toList(),
      onChanged: (value) {
        if (value != null) {
          setState(() => _selectedSource = value);
        }
      },
    );
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      final lead = Lead(
        id: widget.editLead?.id ?? 0,
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        email: _emailController.text.trim().isNotEmpty
            ? _emailController.text.trim()
            : null,
        status: _selectedStatus,
        priority: _selectedPriority,
        source: _selectedSource,
        requirements: _requirementsController.text.trim().isNotEmpty
            ? _requirementsController.text.trim()
            : null,
        notes: _notesController.text.trim().isNotEmpty
            ? _notesController.text.trim()
            : null,
        assignedTo: widget.editLead?.assignedTo,
        assignedToName: widget.editLead?.assignedToName,
        isFavorite: widget.editLead?.isFavorite ?? false,
        createdAt: widget.editLead?.createdAt ?? DateTime.now(),
        updatedAt: widget.editLead?.updatedAt,
        lastActivityAt: widget.editLead?.lastActivityAt,
        activityCount: widget.editLead?.activityCount ?? 0,
        followupCount: widget.editLead?.followupCount ?? 0,
      );

      if (isEditing) {
        context.read<LeadBloc>().add(UpdateLeadEvent(lead));
      } else {
        context.read<LeadBloc>().add(CreateLeadEvent(lead));
      }
    }
  }
}
