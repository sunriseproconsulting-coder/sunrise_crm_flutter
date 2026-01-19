import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../domain/entities/query.dart';
import '../bloc/query_bloc.dart';
import '../bloc/query_event.dart';
import '../bloc/query_state.dart';

class QueryDetailPage extends StatefulWidget {
  final int queryId;

  const QueryDetailPage({super.key, required this.queryId});

  @override
  State<QueryDetailPage> createState() => _QueryDetailPageState();
}

class _QueryDetailPageState extends State<QueryDetailPage> {
  final TextEditingController _replyController = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<QueryBloc>().add(GetQueryDetail(widget.queryId));
  }

  @override
  void dispose() {
    _replyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<QueryBloc, QueryState>(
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
          _replyController.clear();
        }
      },
      builder: (context, state) {
        if (state is QueryDetailLoading) {
          return Scaffold(
            appBar: AppBar(title: const Text('Query Details')),
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        if (state is QueryDetailLoaded) {
          return _buildContent(state.query);
        }

        if (state is QueryError) {
          return Scaffold(
            appBar: AppBar(title: const Text('Query Details')),
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.grey),
                  const SizedBox(height: 16),
                  Text(state.message),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      context
                          .read<QueryBloc>()
                          .add(GetQueryDetail(widget.queryId));
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(title: const Text('Query Details')),
          body: const Center(child: CircularProgressIndicator()),
        );
      },
    );
  }

  Widget _buildContent(LeadQuery query) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Query #${query.id}'),
        actions: [
          if (!query.isResolved)
            PopupMenuButton<String>(
              onSelected: (action) => _handleAction(action, query),
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'in_progress',
                  child: Text('Mark In Progress'),
                ),
                const PopupMenuItem(
                  value: 'resolve',
                  child: Text('Mark Resolved'),
                ),
                const PopupMenuItem(
                  value: 'close',
                  child: Text('Close Query'),
                ),
              ],
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(query),
                  const SizedBox(height: 16),
                  _buildQueryCard(query),
                  const SizedBox(height: 24),
                  if (query.replies.isNotEmpty) ...[
                    Text(
                      'Replies (${query.replies.length})',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 12),
                    ...query.replies.map((reply) => _buildReplyCard(reply)),
                  ],
                ],
              ),
            ),
          ),
          if (!query.isResolved) _buildReplyInput(query),
        ],
      ),
    );
  }

  Widget _buildHeader(LeadQuery query) {
    return Row(
      children: [
        _buildStatusChip(query.status),
        const SizedBox(width: 8),
        _buildPriorityChip(query.priority),
        const Spacer(),
        if (query.leadName != null)
          TextButton.icon(
            onPressed: () {
              context.push('/leads/${query.leadId}');
            },
            icon: const Icon(Icons.person, size: 16),
            label: Text(query.leadName!),
          ),
      ],
    );
  }

  Widget _buildStatusChip(String status) {
    Color color;
    String label;

    switch (status) {
      case 'open':
        color = AppColors.info;
        label = 'Open';
        break;
      case 'in_progress':
        color = AppColors.warning;
        label = 'In Progress';
        break;
      case 'resolved':
        color = AppColors.success;
        label = 'Resolved';
        break;
      case 'closed':
        color = Colors.grey;
        label = 'Closed';
        break;
      default:
        color = Colors.grey;
        label = status.toUpperCase();
    }

    return Chip(
      label: Text(label),
      backgroundColor: color.withValues(alpha: 0.1),
      labelStyle: TextStyle(color: color, fontWeight: FontWeight.w600),
      side: BorderSide(color: color.withValues(alpha: 0.3)),
    );
  }

  Widget _buildPriorityChip(String priority) {
    Color color;
    IconData icon;

    switch (priority) {
      case 'high':
        color = AppColors.error;
        icon = Icons.arrow_upward;
        break;
      case 'medium':
        color = AppColors.warning;
        icon = Icons.remove;
        break;
      default:
        color = AppColors.info;
        icon = Icons.arrow_downward;
    }

    return Chip(
      avatar: Icon(icon, size: 16, color: color),
      label: Text(priority.toUpperCase()),
      backgroundColor: color.withValues(alpha: 0.1),
      labelStyle: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 12),
      side: BorderSide.none,
    );
  }

  Widget _buildQueryCard(LeadQuery query) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                  child: Text(
                    query.raisedByName?.substring(0, 1).toUpperCase() ?? 'U',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        query.raisedByName ?? 'Unknown User',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      Text(
                        _formatDate(query.createdAt),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.grey,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              query.queryText,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            if (query.category != null) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.category, size: 14, color: Colors.grey),
                  const SizedBox(width: 4),
                  Text(
                    query.category!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey,
                        ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildReplyCard(QueryReply reply) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: Colors.grey.withValues(alpha: 0.1),
                  child: Text(
                    reply.repliedByName?.substring(0, 1).toUpperCase() ?? 'U',
                    style: const TextStyle(
                      color: Colors.grey,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        reply.repliedByName ?? 'Unknown User',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      Text(
                        _formatDate(reply.createdAt),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.grey,
                              fontSize: 11,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              reply.replyText,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            if (reply.attachments != null && reply.attachments!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: reply.attachments!.map((attachment) {
                  return Chip(
                    avatar: const Icon(Icons.attachment, size: 14),
                    label: Text(
                      attachment.split('/').last,
                      style: const TextStyle(fontSize: 11),
                    ),
                  );
                }).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildReplyInput(LeadQuery query) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _replyController,
                decoration: InputDecoration(
                  hintText: 'Type your reply...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
                maxLines: null,
              ),
            ),
            const SizedBox(width: 8),
            BlocBuilder<QueryBloc, QueryState>(
              builder: (context, state) {
                final isLoading = state is QueryOperationInProgress;
                return IconButton.filled(
                  onPressed: isLoading
                      ? null
                      : () {
                          if (_replyController.text.trim().isNotEmpty) {
                            context.read<QueryBloc>().add(
                                  ReplyToQueryEvent(
                                    queryId: query.id,
                                    replyText: _replyController.text.trim(),
                                  ),
                                );
                          }
                        },
                  icon: isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.send),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _handleAction(String action, LeadQuery query) {
    switch (action) {
      case 'in_progress':
        context.read<QueryBloc>().add(
              UpdateQueryStatusEvent(queryId: query.id, status: 'in_progress'),
            );
        break;
      case 'resolve':
        context.read<QueryBloc>().add(
              UpdateQueryStatusEvent(queryId: query.id, status: 'resolved'),
            );
        break;
      case 'close':
        _confirmClose(query);
        break;
    }
  }

  void _confirmClose(LeadQuery query) {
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

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      final hour = date.hour > 12 ? date.hour - 12 : date.hour;
      final period = date.hour >= 12 ? 'PM' : 'AM';
      return 'Today at ${hour == 0 ? 12 : hour}:${date.minute.toString().padLeft(2, '0')} $period';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}
