import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/skeleton_loading.dart';
import '../../../dashboard/presentation/pages/main_shell.dart';
import '../../domain/entities/activity.dart';
import '../bloc/activity_bloc.dart';
import '../bloc/activity_event.dart';
import '../bloc/activity_state.dart';
import '../widgets/activity_card.dart';

class ActivityListPage extends StatefulWidget {
  const ActivityListPage({super.key});

  @override
  State<ActivityListPage> createState() => _ActivityListPageState();
}

class _ActivityListPageState extends State<ActivityListPage>
    with SingleTickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  final _scrollController = ScrollController();
  late TabController _tabController;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _scrollController.addListener(_onScroll);

    // Only load if no data exists (smart loading)
    final currentState = context.read<ActivityBloc>().state;
    if (currentState is! ActivityLoaded) {
      context.read<ActivityBloc>().add(const LoadActivities());
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_isBottom) {
      context.read<ActivityBloc>().add(const LoadMoreActivities());
    }
  }

  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    return currentScroll >= (maxScroll * 0.9);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required for AutomaticKeepAliveClientMixin
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () {
            MainShellScope.of(context)?.openDrawer();
          },
        ),
        title: const Text('Activities'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'All Activities'),
            Tab(text: 'Today'),
          ],
          onTap: (index) {
            if (index == 0) {
              context.read<ActivityBloc>().add(const LoadActivities());
            } else {
              context.read<ActivityBloc>().add(const LoadTodayActivities());
            }
          },
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildAllActivitiesTab(),
          _buildTodayActivitiesTab(),
        ],
      ),
    );
  }

  Widget _buildAllActivitiesTab() {
    return BlocConsumer<ActivityBloc, ActivityState>(
      // Only rebuild on list-related states
      buildWhen: (previous, current) {
        return current is ActivityLoading ||
            current is ActivityLoaded ||
            current is ActivityLoadingMore ||
            (current is ActivityError && current.previousActivities != null);
      },
      listener: (context, state) {
        if (state is ActivityError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.error,
            ),
          );
        } else if (state is ActivityOperationSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.success,
            ),
          );
          context.read<ActivityBloc>().add(const RefreshActivities());
        }
      },
      builder: (context, state) {
        if (state is ActivityLoading) {
          return const Padding(
            padding: EdgeInsets.all(12),
            child: ActivityCardListSkeleton(itemCount: 5),
          );
        }

        if (state is ActivityError && state.previousActivities == null) {
          return _buildErrorState(state.message);
        }

        List<Activity> activities = [];
        bool isLoadingMore = false;

        if (state is ActivityLoaded) {
          activities = state.activities;
        } else if (state is ActivityLoadingMore) {
          activities = state.currentActivities;
          isLoadingMore = true;
        } else if (state is ActivityError && state.previousActivities != null) {
          activities = state.previousActivities!;
        }

        if (activities.isEmpty) {
          return _buildEmptyState();
        }

        return RefreshIndicator(
          onRefresh: () async {
            context.read<ActivityBloc>().add(const RefreshActivities());
          },
          child: ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: activities.length + (isLoadingMore ? 1 : 0),
            addAutomaticKeepAlives: false,
            itemBuilder: (context, index) {
              if (index >= activities.length) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: CircularProgressIndicator(),
                  ),
                );
              }

              final activity = activities[index];
              return ActivityCard(
                key: ValueKey(activity.id),
                activity: activity,
                onDelete: () => _confirmDelete(activity),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildTodayActivitiesTab() {
    return BlocBuilder<ActivityBloc, ActivityState>(
      // Only rebuild on today-related states
      buildWhen: (previous, current) {
        return current is ActivityLoading ||
            current is TodayActivityLoaded ||
            current is ActivityError;
      },
      builder: (context, state) {
        if (state is ActivityLoading) {
          return const Padding(
            padding: EdgeInsets.all(12),
            child: ActivityCardListSkeleton(itemCount: 5),
          );
        }

        if (state is TodayActivityLoaded) {
          if (state.activities.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.today,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No activities today',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Log your first activity to track your progress',
                    style: TextStyle(color: Colors.grey[500]),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              context.read<ActivityBloc>().add(const LoadTodayActivities());
            },
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: state.activities.length,
              addAutomaticKeepAlives: false,
              itemBuilder: (context, index) {
                final activity = state.activities[index];
                return ActivityCard(
                  key: ValueKey(activity.id),
                  activity: activity,
                  onDelete: () => _confirmDelete(activity),
                );
              },
            ),
          );
        }

        if (state is ActivityError) {
          return _buildErrorState(state.message);
        }

        return const Padding(
          padding: EdgeInsets.all(12),
          child: ActivityCardListSkeleton(itemCount: 5),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.history,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No activities yet',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Start logging activities from lead details',
            style: TextStyle(color: Colors.grey[500]),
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
            style: TextStyle(color: Colors.grey[600]),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              context.read<ActivityBloc>().add(const RefreshActivities());
            },
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(Activity activity) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Activity'),
        content: Text('Are you sure you want to delete this ${activity.displayType}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              this.context.read<ActivityBloc>().add(DeleteActivityEvent(activity.id));
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
