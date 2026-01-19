import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../domain/entities/cold_calling.dart';
import '../bloc/cold_calling_bloc.dart';
import '../bloc/cold_calling_event.dart';
import '../bloc/cold_calling_state.dart';

class BulkAssignmentPage extends StatefulWidget {
  const BulkAssignmentPage({super.key});

  @override
  State<BulkAssignmentPage> createState() => _BulkAssignmentPageState();
}

class _BulkAssignmentPageState extends State<BulkAssignmentPage> {
  int? _selectedUserId;
  int _count = 10;
  int? _selectedSocietyId;
  String? _selectedStatus;

  List<Society> _societies = [];

  // Mock users list - in production, this would come from UserBloc
  final List<Map<String, dynamic>> _users = [
    {'id': 1, 'name': 'John Doe'},
    {'id': 2, 'name': 'Jane Smith'},
    {'id': 3, 'name': 'Bob Wilson'},
  ];

  @override
  void initState() {
    super.initState();
    context.read<ColdCallingBloc>().add(const LoadSocieties());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bulk Assignment'),
      ),
      body: BlocConsumer<ColdCallingBloc, ColdCallingState>(
        listener: (context, state) {
          if (state is SocietiesLoaded) {
            setState(() => _societies = state.societies);
          }
          if (state is AssignmentComplete) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('${state.assigned.length} records assigned'),
                backgroundColor: Colors.green,
              ),
            );
            context.pop();
          }
          if (state is AssignmentError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        builder: (context, state) {
          final isLoading = state is AssignmentLoading;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Info card
              Card(
                color: Colors.blue.withOpacity(0.1),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.blue[700]),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Bulk assign unassigned cold calling records to a team member based on filters.',
                          style: TextStyle(
                            color: Colors.blue[900],
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Select user
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Assign To',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<int>(
                        value: _selectedUserId,
                        decoration: const InputDecoration(
                          labelText: 'Select User *',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.person),
                        ),
                        items: _users.map((user) {
                          return DropdownMenuItem<int>(
                            value: user['id'],
                            child: Text(user['name']),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() => _selectedUserId = value);
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Assignment count
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Number of Records',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.remove_circle_outline),
                            onPressed: _count > 5
                                ? () => setState(() => _count -= 5)
                                : null,
                          ),
                          Expanded(
                            child: Slider(
                              value: _count.toDouble(),
                              min: 5,
                              max: 100,
                              divisions: 19,
                              label: '$_count',
                              onChanged: (value) {
                                setState(() => _count = value.round());
                              },
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.add_circle_outline),
                            onPressed: _count < 100
                                ? () => setState(() => _count += 5)
                                : null,
                          ),
                        ],
                      ),
                      Center(
                        child: Text(
                          '$_count records',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Filters
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Filters (Optional)',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<int>(
                        value: _selectedSocietyId,
                        decoration: const InputDecoration(
                          labelText: 'Society',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.apartment),
                        ),
                        items: [
                          const DropdownMenuItem<int>(
                            value: null,
                            child: Text('All Societies'),
                          ),
                          ..._societies.map((society) {
                            return DropdownMenuItem<int>(
                              value: society.id,
                              child: Text(society.name),
                            );
                          }),
                        ],
                        onChanged: (value) {
                          setState(() => _selectedSocietyId = value);
                        },
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        value: _selectedStatus,
                        decoration: const InputDecoration(
                          labelText: 'Status',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.flag),
                        ),
                        items: const [
                          DropdownMenuItem<String>(
                            value: null,
                            child: Text('Any Status'),
                          ),
                          DropdownMenuItem<String>(
                            value: 'pending',
                            child: Text('Pending'),
                          ),
                          DropdownMenuItem<String>(
                            value: 'unassigned',
                            child: Text('Unassigned'),
                          ),
                        ],
                        onChanged: (value) {
                          setState(() => _selectedStatus = value);
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Submit
              SizedBox(
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: isLoading || _selectedUserId == null
                      ? null
                      : _performBulkAssign,
                  icon: isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.assignment_ind),
                  label: Text(
                    isLoading ? 'Assigning...' : 'Assign $_count Records',
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _performBulkAssign() {
    if (_selectedUserId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a user')),
      );
      return;
    }

    context.read<ColdCallingBloc>().add(
          BulkAssignEvent(
            userId: _selectedUserId!,
            count: _count,
            societyId: _selectedSocietyId,
            status: _selectedStatus,
          ),
        );
  }
}
