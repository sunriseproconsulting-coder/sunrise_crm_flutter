import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_colors.dart';
import '../../domain/entities/user.dart';
import '../bloc/user_bloc.dart';
import '../bloc/user_event.dart';
import '../bloc/user_state.dart';

class EditUserPage extends StatefulWidget {
  final int userId;

  const EditUserPage({super.key, required this.userId});

  @override
  State<EditUserPage> createState() => _EditUserPageState();
}

class _EditUserPageState extends State<EditUserPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _designationController = TextEditingController();
  final _departmentController = TextEditingController();

  String _selectedRole = 'LEVEL1';
  int? _selectedTeamLeadId;
  DateTime? _dateOfJoining;
  User? _user;
  List<User> _teamLeads = [];

  @override
  void initState() {
    super.initState();
    context.read<UserBloc>().add(LoadUserDetail(widget.userId));
    context.read<UserBloc>().add(const LoadTeamLeads());
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _designationController.dispose();
    _departmentController.dispose();
    super.dispose();
  }

  void _populateFields(User user) {
    if (_user == null) {
      _user = user;
      _nameController.text = user.name;
      _emailController.text = user.email;
      _phoneController.text = user.phone ?? '';
      _designationController.text = user.designation ?? '';
      _departmentController.text = user.department ?? '';
      _selectedRole = user.role;
      _selectedTeamLeadId = user.teamLeadId;
      _dateOfJoining = user.dateOfJoining;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<UserBloc, UserState>(
      listener: (context, state) {
        if (state is UserDetailLoaded) {
          _populateFields(state.user);
        } else if (state is TeamLeadsLoaded) {
          setState(() => _teamLeads = state.teamLeads);
        } else if (state is UsersLoaded) {
          _teamLeads = state.teamLeads;
        } else if (state is UserOperationSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.success,
            ),
          );
          context.pop();
        } else if (state is UserError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
      builder: (context, state) {
        if (state is UserLoading && _user == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Edit User')),
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('Edit User'),
          ),
          body: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildBasicInfoSection(),
                const SizedBox(height: 24),
                _buildRoleSection(),
                const SizedBox(height: 24),
                _buildWorkInfoSection(),
                const SizedBox(height: 32),
                _buildSubmitButton(state),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBasicInfoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Basic Information',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _nameController,
          decoration: const InputDecoration(
            labelText: 'Full Name *',
            prefixIcon: Icon(Icons.person),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter the name';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(
            labelText: 'Email *',
            prefixIcon: Icon(Icons.email),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter the email';
            }
            if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
              return 'Please enter a valid email';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _phoneController,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(
            labelText: 'Phone',
            prefixIcon: Icon(Icons.phone),
          ),
        ),
      ],
    );
  }

  Widget _buildRoleSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Role & Team',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          value: _selectedRole,
          decoration: const InputDecoration(
            labelText: 'Role *',
            prefixIcon: Icon(Icons.admin_panel_settings),
          ),
          items: Roles.all.map((role) {
            return DropdownMenuItem(
              value: role,
              child: Text(Roles.getDisplayName(role)),
            );
          }).toList(),
          onChanged: (value) {
            if (value != null) {
              setState(() => _selectedRole = value);
            }
          },
        ),
        // Show team lead dropdown for all roles except ADMIN
        if (_selectedRole != 'ADMIN') ...[
          const SizedBox(height: 16),
          Builder(
            builder: (context) {
              // Filter team leads (exclude self)
              final availableLeads = _teamLeads
                  .where((lead) => lead.id != widget.userId)
                  .toList();

              // Check if selected value exists in the list
              final validValue = _selectedTeamLeadId == null ||
                  availableLeads.any((lead) => lead.id == _selectedTeamLeadId)
                  ? _selectedTeamLeadId
                  : null;

              return DropdownButtonFormField<int?>(
                value: validValue,
                decoration: InputDecoration(
                  labelText: _selectedRole == 'LEVEL1' ? 'Team Lead' : 'Reports To',
                  prefixIcon: const Icon(Icons.supervisor_account),
                ),
                items: [
                  const DropdownMenuItem(
                    value: null,
                    child: Text('None'),
                  ),
                  ...availableLeads.map((lead) {
                    return DropdownMenuItem(
                      value: lead.id,
                      child: Text('${lead.name} (${lead.roleName})'),
                    );
                  }),
                ],
                onChanged: (value) {
                  setState(() => _selectedTeamLeadId = value);
                },
              );
            },
          ),
        ],
      ],
    );
  }

  Widget _buildWorkInfoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Work Information',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _designationController,
          decoration: const InputDecoration(
            labelText: 'Designation',
            prefixIcon: Icon(Icons.work),
          ),
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _departmentController,
          decoration: const InputDecoration(
            labelText: 'Department',
            prefixIcon: Icon(Icons.business),
          ),
        ),
        const SizedBox(height: 16),
        InkWell(
          onTap: _selectDateOfJoining,
          child: InputDecorator(
            decoration: const InputDecoration(
              labelText: 'Date of Joining',
              prefixIcon: Icon(Icons.calendar_today),
            ),
            child: Text(
              _dateOfJoining != null
                  ? DateFormat('MMM dd, yyyy').format(_dateOfJoining!)
                  : 'Select date',
              style: TextStyle(
                color: _dateOfJoining != null ? null : Colors.grey,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSubmitButton(UserState state) {
    final isLoading = state is UserOperationInProgress;

    return ElevatedButton(
      onPressed: isLoading ? null : _updateUser,
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 16),
      ),
      child: isLoading
          ? const SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Text('Save Changes'),
    );
  }

  Future<void> _selectDateOfJoining() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dateOfJoining ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() => _dateOfJoining = picked);
    }
  }

  void _updateUser() {
    if (_formKey.currentState!.validate()) {
      context.read<UserBloc>().add(UpdateUserEvent(
            id: widget.userId,
            name: _nameController.text.trim(),
            email: _emailController.text.trim(),
            phone: _phoneController.text.trim().isNotEmpty
                ? _phoneController.text.trim()
                : null,
            role: _selectedRole,
            teamLeadId: _selectedTeamLeadId,
            designation: _designationController.text.trim().isNotEmpty
                ? _designationController.text.trim()
                : null,
            department: _departmentController.text.trim().isNotEmpty
                ? _departmentController.text.trim()
                : null,
            dateOfJoining: _dateOfJoining,
          ));
    }
  }
}
