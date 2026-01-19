import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../domain/entities/leave.dart';
import '../bloc/leave_bloc.dart';
import '../bloc/leave_event.dart';
import '../bloc/leave_state.dart';
import '../widgets/leave_card.dart';

class TeamLeavesPage extends StatefulWidget {
  const TeamLeavesPage({super.key});

  @override
  State<TeamLeavesPage> createState() => _TeamLeavesPageState();
}

class _TeamLeavesPageState extends State<TeamLeavesPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(_onTabChanged);
    _scrollController.addListener(_onScroll);
    context.read<LeaveBloc>().add(const LoadTeamLeaves(
          filter: LeaveFilter(status: 'pending'),
        ));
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

    LeaveFilter? filter;
    switch (_tabController.index) {
      case 0:
        filter = const LeaveFilter(status: 'pending');
        break;
      case 1:
        filter = const LeaveFilter(status: 'approved');
        break;
      case 2:
        filter = const LeaveFilter(status: 'rejected');
        break;
    }
    context.read<LeaveBloc>().add(LoadTeamLeaves(filter: filter));
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      final state = context.read<LeaveBloc>().state;
      if (state is LeaveLoaded && state.hasMore) {
        context.read<LeaveBloc>().add(const LoadMoreLeaves());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Team Leaves'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Pending'),
            Tab(text: 'Approved'),
            Tab(text: 'Rejected'),
          ],
        ),
      ),
      body: BlocConsumer<LeaveBloc, LeaveState>(
        listener: (context, state) {
          if (state is LeaveError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
              ),
            );
          } else if (state is LeaveOperationSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.success,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is LeaveLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is LeaveLoaded || state is LeaveLoadingMore) {
            final leaves = state is LeaveLoaded
                ? state.leaves
                : (state as LeaveLoadingMore).currentLeaves;

            if (leaves.isEmpty) {
              return _buildEmptyState();
            }

            return RefreshIndicator(
              onRefresh: () async {
                context.read<LeaveBloc>().add(const RefreshLeaves());
              },
              child: ListView.builder(
                controller: _scrollController,
                itemCount: leaves.length + (state is LeaveLoadingMore ? 1 : 0),
                addAutomaticKeepAlives: false,
                itemBuilder: (context, index) {
                  if (index == leaves.length) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: CircularProgressIndicator(),
                      ),
                    );
                  }

                  final leave = leaves[index];
                  return LeaveCard(
                    leave: leave,
                    showUserName: true,
                    onTap: () => context.push('/leaves/${leave.id}'),
                    onApprove: leave.isPending
                        ? () => _confirmApprove(leave)
                        : null,
                    onReject: leave.isPending
                        ? () => _showRejectDialog(leave)
                        : null,
                  );
                },
              ),
            );
          }

          if (state is LeaveError) {
            return _buildErrorState(state.message);
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    String message;
    switch (_tabController.index) {
      case 0:
        message = 'No pending leave requests';
        break;
      case 1:
        message = 'No approved leave requests';
        break;
      case 2:
        message = 'No rejected leave requests';
        break;
      default:
        message = 'No leave requests';
    }

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.check_circle_outline,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Colors.grey[600],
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
              context.read<LeaveBloc>().add(const LoadTeamLeaves());
            },
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  void _confirmApprove(Leave leave) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Approve Leave'),
        content: Text(
          'Are you sure you want to approve ${leave.userName}\'s leave request for ${leave.totalDays} ${leave.totalDays == 1 ? 'day' : 'days'}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<LeaveBloc>().add(ApproveLeaveEvent(leave.id));
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.success,
            ),
            child: const Text('Approve'),
          ),
        ],
      ),
    );
  }

  void _showRejectDialog(Leave leave) {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reject Leave'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Reject ${leave.userName}\'s leave request?',
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Reason for rejection *',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Please provide a reason'),
                    backgroundColor: AppColors.error,
                  ),
                );
                return;
              }
              context.read<LeaveBloc>().add(
                    RejectLeaveEvent(
                      leaveId: leave.id,
                      reason: controller.text.trim(),
                    ),
                  );
              Navigator.pop(dialogContext);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            child: const Text('Reject'),
          ),
        ],
      ),
    );
  }
}
