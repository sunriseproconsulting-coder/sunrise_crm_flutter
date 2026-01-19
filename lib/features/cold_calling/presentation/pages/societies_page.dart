import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../bloc/cold_calling_bloc.dart';
import '../bloc/cold_calling_event.dart';
import '../bloc/cold_calling_state.dart';
import '../widgets/society_card.dart';

class SocietiesPage extends StatefulWidget {
  const SocietiesPage({super.key});

  @override
  State<SocietiesPage> createState() => _SocietiesPageState();
}

class _SocietiesPageState extends State<SocietiesPage> {
  @override
  void initState() {
    super.initState();
    _loadSocieties();
  }

  void _loadSocieties() {
    context.read<ColdCallingBloc>().add(const LoadSocieties());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Societies'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/cold-calling/societies/create'),
        icon: const Icon(Icons.add),
        label: const Text('Add Society'),
      ),
      body: BlocConsumer<ColdCallingBloc, ColdCallingState>(
        listener: (context, state) {
          if (state is ImportedFromSociety) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Imported ${state.count} records'),
                backgroundColor: Colors.green,
              ),
            );
          }
          if (state is ImportFromSocietyError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          }
          if (state is SocietyCreated) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Society created successfully'),
                backgroundColor: Colors.green,
              ),
            );
            _loadSocieties();
          }
        },
        builder: (context, state) {
          if (state is SocietiesLoading || state is ImportingFromSociety) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is SocietiesError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(state.message),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _loadSocieties,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (state is SocietiesLoaded) {
            if (state.societies.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.apartment_outlined,
                      size: 64,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No societies found',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: () => context.push('/cold-calling/societies/create'),
                      icon: const Icon(Icons.add),
                      label: const Text('Add Society'),
                    ),
                  ],
                ),
              );
            }

            return RefreshIndicator(
              onRefresh: () async => _loadSocieties(),
              child: ListView.builder(
                padding: const EdgeInsets.only(top: 8, bottom: 80),
                itemCount: state.societies.length,
                itemBuilder: (context, index) {
                  final society = state.societies[index];
                  return SocietyCard(
                    society: society,
                    onTap: () => _showSocietyDetails(society),
                    onViewOwners: () => context.push(
                      '/cold-calling/societies/${society.id}/owners',
                    ),
                    onImport: () => _importFromSociety(society),
                  );
                },
              ),
            );
          }

          return const SizedBox();
        },
      ),
    );
  }

  void _showSocietyDetails(dynamic society) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.3,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) => SingleChildScrollView(
          controller: scrollController,
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                society.name,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (society.area != null || society.city != null)
                Text(
                  [society.area, society.city].where((e) => e != null).join(', '),
                  style: TextStyle(color: Colors.grey[600]),
                ),
              const SizedBox(height: 24),
              if (society.address != null) ...[
                _buildDetailRow('Address', society.address!),
              ],
              _buildDetailRow('Total Flats', '${society.totalFlats ?? 0}'),
              _buildDetailRow('Occupied', '${society.occupiedFlats ?? 0}'),
              _buildDetailRow('Vacant', '${society.vacantFlats}'),
              if (society.builderName != null)
                _buildDetailRow('Builder', society.builderName!),
              if (society.yearBuilt != null)
                _buildDetailRow('Year Built', '${society.yearBuilt}'),
              if (society.amenities != null)
                _buildDetailRow('Amenities', society.amenities!),
              _buildDetailRow('Status', society.isActive ? 'Active' : 'Inactive'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(color: Colors.grey[600]),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  void _importFromSociety(dynamic society) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Import from Society'),
        content: Text(
          'Import all flat owners from "${society.name}" to cold calling data?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<ColdCallingBloc>().add(
                    ImportFromSocietyEvent(society.id),
                  );
            },
            child: const Text('Import'),
          ),
        ],
      ),
    );
  }
}
