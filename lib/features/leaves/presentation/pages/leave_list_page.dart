import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../domain/entities/leave.dart';
import '../bloc/leave_bloc.dart';
import '../bloc/leave_event.dart';
import '../bloc/leave_state.dart';
import '../widgets/leave_card.dart';

class LeaveListPage extends StatefulWidget {
  const LeaveListPage({super.key});

  @override
  State<LeaveListPage> createState() => _LeaveListPageState();
}

class _LeaveListPageState extends State<LeaveListPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(_onTabChanged);
    _scrollController.addListener(_onScroll);
    context.read<LeaveBloc>().add(const LoadLeaves());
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
      case 1:
        filter = const LeaveFilter(status: 'pending');
        break;
      case 2:
        filter = const LeaveFilter(status: 'approved');
        break;
      case 3:
        filter = const LeaveFilter(status: 'rejected');
        break;
      default:
        filter = null;
    }
    context.read<LeaveBloc>().add(LoadLeaves(filter: filter));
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
        title: const Text('My Leaves'),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: const [
            Tab(text: 'All'),
            Tab(text: 'Pending'),
            Tab(text: 'Approved'),
            Tab(text: 'Rejected'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.account_balance_wallet),
            tooltip: 'Leave Balance',
            onPressed: () => context.push('/leaves/balance'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/leaves/apply'),
        icon: const Icon(Icons.add),
        label: const Text('Apply Leave'),
      ),
      body: BlocConsumer<LeaveBloc, LeaveState>(
        buildWhen: (previous, current) =>
            current is LeaveLoading ||
            current is LeaveLoaded ||
            current is LeaveLoadingMore ||
            current is LeaveError,
        listenWhen: (previous, current) =>
            current is LeaveError ||
            current is LeaveOperationSuccess,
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
                padding: const EdgeInsets.only(bottom: 80),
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
                    key: ValueKey(leave.id),
                    leave: leave,
                    onTap: () => context.push('/leaves/${leave.id}'),
                    onCancel: leave.isPending
                        ? () => _confirmCancel(leave)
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
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.beach_access,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No leave applications',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Colors.grey[600],
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Your leave applications will appear here',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.grey[500],
                ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => context.push('/leaves/apply'),
            icon: const Icon(Icons.add),
            label: const Text('Apply Leave'),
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
              context.read<LeaveBloc>().add(const LoadLeaves());
            },
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  void _confirmCancel(Leave leave) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel Leave'),
        content: const Text(
          'Are you sure you want to cancel this leave application?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('No'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<LeaveBloc>().add(CancelLeaveEvent(leave.id));
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            child: const Text('Cancel Leave'),
          ),
        ],
      ),
    );
  }
}
