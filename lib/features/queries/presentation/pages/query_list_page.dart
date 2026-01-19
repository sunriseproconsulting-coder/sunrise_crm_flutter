import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../domain/entities/query.dart';
import '../bloc/query_bloc.dart';
import '../bloc/query_event.dart';
import '../bloc/query_state.dart';
import '../widgets/query_card.dart';

class QueryListPage extends StatefulWidget {
  const QueryListPage({super.key});

  @override
  State<QueryListPage> createState() => _QueryListPageState();
}

class _QueryListPageState extends State<QueryListPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(_onTabChanged);
    _scrollController.addListener(_onScroll);
    context.read<QueryBloc>().add(const LoadQueries());
  }

  @override
  void dispose() {
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onTabChanged() {
    if (_tabController.indexIsChanging) return;

    QueryFilter? filter;
    switch (_tabController.index) {
      case 1:
        filter = const QueryFilter(status: 'open');
        break;
      case 2:
        filter = const QueryFilter(status: 'in_progress');
        break;
      case 3:
        filter = const QueryFilter(status: 'resolved');
        break;
      default:
        filter = null;
    }
    context.read<QueryBloc>().add(LoadQueries(filter: filter));
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      final state = context.read<QueryBloc>().state;
      if (state is QueryLoaded && state.hasMore) {
        context.read<QueryBloc>().add(const LoadMoreQueries());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/dashboard');
            }
          },
        ),
        title: const Text('Queries'),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: const [
            Tab(text: 'All'),
            Tab(text: 'Open'),
            Tab(text: 'In Progress'),
            Tab(text: 'Resolved'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterSheet,
          ),
        ],
      ),
      body: BlocConsumer<QueryBloc, QueryState>(
        buildWhen: (previous, current) =>
            current is QueryLoading ||
            current is QueryLoaded ||
            current is QueryLoadingMore ||
            current is QueryError,
        listenWhen: (previous, current) =>
            current is QueryError ||
            current is QueryOperationSuccess,
        listener: (context, state) {
          if (state is QueryError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
              ),
            );
          } else if (state is QueryOperationSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.success,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is QueryLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is QueryLoaded || state is QueryLoadingMore) {
            final queries = state is QueryLoaded
                ? state.queries
                : (state as QueryLoadingMore).currentQueries;

            if (queries.isEmpty) {
              return _buildEmptyState();
            }

            return RefreshIndicator(
              onRefresh: () async {
                context.read<QueryBloc>().add(const RefreshQueries());
              },
              child: ListView.builder(
                controller: _scrollController,
                itemCount: queries.length + (state is QueryLoadingMore ? 1 : 0),
                addAutomaticKeepAlives: false,
                itemBuilder: (context, index) {
                  if (index == queries.length) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: CircularProgressIndicator(),
                      ),
                    );
                  }

                  final query = queries[index];
                  return QueryCard(
                    key: ValueKey(query.id),
                    query: query,
                    onTap: () => _navigateToDetail(query),
                    onReply: () => _showReplyDialog(query),
                    onClose: () => _confirmClose(query),
                  );
                },
              ),
            );
          }

          if (state is QueryError) {
            return _buildErrorState(state.message);
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.help_outline,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No queries found',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Colors.grey[600],
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Queries raised on leads will appear here',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.grey[500],
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[600],
                ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              context.read<QueryBloc>().add(const LoadQueries());
            },
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  void _navigateToDetail(LeadQuery query) {
    context.push('/queries/${query.id}');
  }

  void _showReplyDialog(LeadQuery query) {
    final controller = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 16,
          right: 16,
          top: 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Reply to Query #${query.id}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Your reply',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                if (controller.text.trim().isNotEmpty) {
                  context.read<QueryBloc>().add(
                        ReplyToQueryEvent(
                          queryId: query.id,
                          replyText: controller.text.trim(),
                        ),
                      );
                  Navigator.pop(context);
                }
              },
              child: const Text('Send Reply'),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _confirmClose(LeadQuery query) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Close Query'),
        content: Text(
          'Are you sure you want to close query #${query.id}? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<QueryBloc>().add(CloseQueryEvent(query.id));
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.success,
            ),
            child: const Text('Close Query'),
          ),
        ],
      ),
    );
  }

  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      builder: (context) => const _QueryFilterSheet(),
    );
  }
}

class _QueryFilterSheet extends StatefulWidget {
  const _QueryFilterSheet();

  @override
  State<_QueryFilterSheet> createState() => _QueryFilterSheetState();
}

class _QueryFilterSheetState extends State<_QueryFilterSheet> {
  String? _selectedPriority;
  String? _selectedStatus;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Filter Queries',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String?>(
            value: _selectedStatus,
            decoration: const InputDecoration(
              labelText: 'Status',
              border: OutlineInputBorder(),
            ),
            items: [
              const DropdownMenuItem(value: null, child: Text('All Statuses')),
              ...QueryStatus.values.map(
                (s) => DropdownMenuItem(
                  value: s,
                  child: Text(s.replaceAll('_', ' ').toUpperCase()),
                ),
              ),
            ],
            onChanged: (value) => setState(() => _selectedStatus = value),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String?>(
            value: _selectedPriority,
            decoration: const InputDecoration(
              labelText: 'Priority',
              border: OutlineInputBorder(),
            ),
            items: [
              const DropdownMenuItem(value: null, child: Text('All Priorities')),
              ...QueryPriority.values.map(
                (p) => DropdownMenuItem(
                  value: p,
                  child: Text(p.toUpperCase()),
                ),
              ),
            ],
            onChanged: (value) => setState(() => _selectedPriority = value),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    context.read<QueryBloc>().add(const LoadQueries());
                    Navigator.pop(context);
                  },
                  child: const Text('Clear'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    context.read<QueryBloc>().add(
                          LoadQueries(
                            filter: QueryFilter(
                              status: _selectedStatus,
                              priority: _selectedPriority,
                            ),
                          ),
                        );
                    Navigator.pop(context);
                  },
                  child: const Text('Apply'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
