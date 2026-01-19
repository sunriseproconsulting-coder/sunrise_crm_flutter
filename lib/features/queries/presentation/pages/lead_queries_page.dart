import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../bloc/query_bloc.dart';
import '../bloc/query_event.dart';
import '../bloc/query_state.dart';
import '../widgets/query_card.dart';

class LeadQueriesPage extends StatefulWidget {
  final int leadId;
  final String? leadName;

  const LeadQueriesPage({
    super.key,
    required this.leadId,
    this.leadName,
  });

  @override
  State<LeadQueriesPage> createState() => _LeadQueriesPageState();
}

class _LeadQueriesPageState extends State<LeadQueriesPage> {
  @override
  void initState() {
    super.initState();
    context.read<QueryBloc>().add(LoadQueriesByLead(widget.leadId));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.leadName != null
            ? '${widget.leadName}\'s Queries'
            : 'Lead Queries'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          context.push(
            '/leads/${widget.leadId}/queries/raise',
            extra: {'leadName': widget.leadName},
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Raise Query'),
      ),
      body: BlocConsumer<QueryBloc, QueryState>(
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
            // Refresh the list
            context.read<QueryBloc>().add(LoadQueriesByLead(widget.leadId));
          }
        },
        builder: (context, state) {
          if (state is QueryLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is LeadQueriesLoaded) {
            if (state.queries.isEmpty) {
              return _buildEmptyState();
            }

            return RefreshIndicator(
              onRefresh: () async {
                context.read<QueryBloc>().add(LoadQueriesByLead(widget.leadId));
              },
              child: ListView.builder(
                padding: const EdgeInsets.only(bottom: 80),
                itemCount: state.queries.length,
                itemBuilder: (context, index) {
                  final query = state.queries[index];
                  return QueryCard(
                    query: query,
                    onTap: () => context.push('/queries/${query.id}'),
                    onReply: query.isResolved
                        ? null
                        : () => _showReplyDialog(query.id),
                    onClose:
                        query.isResolved ? null : () => _confirmClose(query.id),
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
            'No queries yet',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Colors.grey[600],
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Raise a query to get started',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.grey[500],
                ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () {
              context.push(
                '/leads/${widget.leadId}/queries/raise',
                extra: {'leadName': widget.leadName},
              );
            },
            icon: const Icon(Icons.add),
            label: const Text('Raise Query'),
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
              context.read<QueryBloc>().add(LoadQueriesByLead(widget.leadId));
            },
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  void _showReplyDialog(int queryId) {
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
              'Reply to Query',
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
                          queryId: queryId,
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

  void _confirmClose(int queryId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Close Query'),
        content: const Text(
          'Are you sure you want to close this query? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<QueryBloc>().add(CloseQueryEvent(queryId));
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
}
