import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../domain/entities/cold_calling.dart';
import '../bloc/cold_calling_bloc.dart';
import '../bloc/cold_calling_event.dart';
import '../bloc/cold_calling_state.dart';
import '../widgets/cold_calling_card.dart';

class ColdCallingListPage extends StatefulWidget {
  const ColdCallingListPage({super.key});

  @override
  State<ColdCallingListPage> createState() => _ColdCallingListPageState();
}

class _ColdCallingListPageState extends State<ColdCallingListPage> {
  final _searchController = TextEditingController();
  String? _statusFilter;
  String? _outcomeFilter;
  final Set<int> _selectedIds = {};
  bool _isSelectionMode = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _loadData() {
    context.read<ColdCallingBloc>().add(
          LoadColdCallingData(
            ColdCallingFilter(
              status: _statusFilter,
              callOutcome: _outcomeFilter,
              searchQuery: _searchController.text.isNotEmpty
                  ? _searchController.text
                  : null,
            ),
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: _isSelectionMode
            ? Text('${_selectedIds.length} selected')
            : const Text('Cold Calling Data'),
        leading: _isSelectionMode
            ? IconButton(
                icon: const Icon(Icons.close),
                onPressed: () {
                  setState(() {
                    _isSelectionMode = false;
                    _selectedIds.clear();
                  });
                },
              )
            : null,
        actions: [
          if (_isSelectionMode && _selectedIds.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.assignment_ind),
              onPressed: _assignSelected,
              tooltip: 'Assign Selected',
            ),
          if (!_isSelectionMode)
            IconButton(
              icon: const Icon(Icons.filter_list),
              onPressed: _showFilterDialog,
            ),
          if (!_isSelectionMode)
            IconButton(
              icon: const Icon(Icons.checklist),
              onPressed: () {
                setState(() => _isSelectionMode = true);
              },
              tooltip: 'Select Multiple',
            ),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search by name or phone...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                filled: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _loadData();
                        },
                      )
                    : null,
              ),
              onSubmitted: (_) => _loadData(),
            ),
          ),
          // Active filters
          if (_hasActiveFilters())
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  const Text('Filters: '),
                  if (_statusFilter != null)
                    Chip(
                      label: Text(_statusFilter!),
                      onDeleted: () {
                        setState(() => _statusFilter = null);
                        _loadData();
                      },
                    ),
                  const SizedBox(width: 4),
                  if (_outcomeFilter != null)
                    Chip(
                      label: Text(CallOutcome.getDisplayName(_outcomeFilter!)),
                      onDeleted: () {
                        setState(() => _outcomeFilter = null);
                        _loadData();
                      },
                    ),
                  const Spacer(),
                  TextButton(
                    onPressed: _clearFilters,
                    child: const Text('Clear All'),
                  ),
                ],
              ),
            ),
          // List
          Expanded(
            child: BlocConsumer<ColdCallingBloc, ColdCallingState>(
              listener: (context, state) {
                if (state is CallLogged) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Call logged successfully'),
                      backgroundColor: Colors.green,
                    ),
                  );
                  _loadData();
                }
                if (state is ConvertedToLead) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Converted to lead successfully'),
                      backgroundColor: Colors.green,
                    ),
                  );
                  _loadData();
                }
              },
              builder: (context, state) {
                if (state is ColdCallingDataLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (state is ColdCallingDataError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(state.message),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _loadData,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  );
                }

                if (state is ColdCallingDataLoaded) {
                  if (state.data.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.phone_outlined,
                            size: 64,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No cold calling data found',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: () async => _loadData(),
                    child: ListView.builder(
                      padding: const EdgeInsets.only(bottom: 80),
                      itemCount: state.data.length,
                      addAutomaticKeepAlives: false,
                      itemBuilder: (context, index) {
                        final item = state.data[index];
                        return ColdCallingCard(
                          data: item,
                          isSelected: _selectedIds.contains(item.id),
                          onSelect: _isSelectionMode
                              ? (selected) {
                                  setState(() {
                                    if (selected) {
                                      _selectedIds.add(item.id);
                                    } else {
                                      _selectedIds.remove(item.id);
                                    }
                                  });
                                }
                              : null,
                          onTap: () => context.push('/cold-calling/${item.id}'),
                          onCall: () => _makeCall(item.phone),
                          onLogCall: () => _showLogCallDialog(item),
                        );
                      },
                    ),
                  );
                }

                return const SizedBox();
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/cold-calling/create'),
        child: const Icon(Icons.add),
      ),
    );
  }

  bool _hasActiveFilters() {
    return _statusFilter != null || _outcomeFilter != null;
  }

  void _clearFilters() {
    setState(() {
      _statusFilter = null;
      _outcomeFilter = null;
    });
    _loadData();
  }

  void _showFilterDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Filter Data',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              const Text('Status'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('All'),
                    selected: _statusFilter == null,
                    onSelected: (_) => setModalState(() => _statusFilter = null),
                  ),
                  ChoiceChip(
                    label: const Text('Pending'),
                    selected: _statusFilter == 'pending',
                    onSelected: (_) =>
                        setModalState(() => _statusFilter = 'pending'),
                  ),
                  ChoiceChip(
                    label: const Text('Assigned'),
                    selected: _statusFilter == 'assigned',
                    onSelected: (_) =>
                        setModalState(() => _statusFilter = 'assigned'),
                  ),
                  ChoiceChip(
                    label: const Text('Called'),
                    selected: _statusFilter == 'called',
                    onSelected: (_) =>
                        setModalState(() => _statusFilter = 'called'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text('Call Outcome'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('All'),
                    selected: _outcomeFilter == null,
                    onSelected: (_) =>
                        setModalState(() => _outcomeFilter = null),
                  ),
                  ...CallOutcome.all.map((outcome) => ChoiceChip(
                        label: Text(CallOutcome.getDisplayName(outcome)),
                        selected: _outcomeFilter == outcome,
                        onSelected: (_) =>
                            setModalState(() => _outcomeFilter = outcome),
                      )),
                ],
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    setState(() {});
                    _loadData();
                  },
                  child: const Text('Apply Filters'),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  void _makeCall(String phone) async {
    final uri = Uri.parse('tel:$phone');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  void _showLogCallDialog(ColdCallingData data) {
    String? selectedOutcome;
    final remarksController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Log Call'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Logging call for ${data.name}'),
                const SizedBox(height: 16),
                const Text('Call Outcome *'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: CallOutcome.all.map((outcome) {
                    return ChoiceChip(
                      label: Text(CallOutcome.getDisplayName(outcome)),
                      selected: selectedOutcome == outcome,
                      onSelected: (_) =>
                          setDialogState(() => selectedOutcome = outcome),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: remarksController,
                  decoration: const InputDecoration(
                    labelText: 'Remarks',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 2,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: selectedOutcome == null
                  ? null
                  : () {
                      Navigator.pop(context);
                      context.read<ColdCallingBloc>().add(
                            LogCallEvent(
                              id: data.id,
                              callOutcome: selectedOutcome!,
                              remarks: remarksController.text.isNotEmpty
                                  ? remarksController.text
                                  : null,
                            ),
                          );
                    },
              child: const Text('Log Call'),
            ),
          ],
        ),
      ),
    );
  }

  void _assignSelected() {
    // Navigate to bulk assignment or show assignment dialog
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${_selectedIds.length} records selected for assignment'),
      ),
    );
  }
}
