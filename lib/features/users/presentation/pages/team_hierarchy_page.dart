import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/cached_avatar.dart';
import '../../domain/entities/user.dart';
import '../bloc/user_bloc.dart';
import '../bloc/user_event.dart';
import '../bloc/user_state.dart';

class TeamHierarchyPage extends StatefulWidget {
  const TeamHierarchyPage({super.key});

  @override
  State<TeamHierarchyPage> createState() => _TeamHierarchyPageState();
}

class _TeamHierarchyPageState extends State<TeamHierarchyPage> {
  @override
  void initState() {
    super.initState();
    context.read<UserBloc>().add(const LoadTeamHierarchy());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Team Hierarchy'),
      ),
      body: BlocBuilder<UserBloc, UserState>(
        builder: (context, state) {
          if (state is UserLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is TeamHierarchyLoaded) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: _buildHierarchyTree(state.hierarchy),
            );
          }

          if (state is UserError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(state.message),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      context.read<UserBloc>().add(const LoadTeamHierarchy());
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildHierarchyTree(TeamHierarchy hierarchy, {int level = 0}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildUserNode(hierarchy.user, level),
        if (hierarchy.teamMembers.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(left: 24),
            child: Column(
              children: hierarchy.teamMembers
                  .map((member) => _buildHierarchyTree(member, level: level + 1))
                  .toList(),
            ),
          ),
      ],
    );
  }

  Widget _buildUserNode(User user, int level) {
    return InkWell(
      onTap: () => context.push('/users/${user.id}'),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: _getNodeColor(user.role).withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _getNodeColor(user.role).withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          children: [
            if (level > 0) ...[
              Container(
                width: 20,
                height: 2,
                color: Colors.grey[300],
              ),
              const SizedBox(width: 8),
            ],
            CachedAvatar(
              imageUrl: user.avatar,
              fallbackText: user.name,
              radius: 20,
              backgroundColor: _getNodeColor(user.role).withValues(alpha: 0.2),
              fallbackTextColor: _getNodeColor(user.role),
              fallbackFontSize: 14,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.name,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      _buildRoleBadge(user.role),
                      const SizedBox(width: 8),
                      if (!user.isActive)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.grey.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'Inactive',
                            style: TextStyle(fontSize: 10, color: Colors.grey),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _buildRoleBadge(String role) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: _getNodeColor(role).withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        Roles.getDisplayName(role),
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: _getNodeColor(role),
        ),
      ),
    );
  }

  Color _getNodeColor(String role) {
    switch (role) {
      case 'ADMIN':
        return AppColors.error;
      case 'HR':
        return Colors.purple;
      case 'LEVEL2':
        return AppColors.warning;
      default:
        return AppColors.info;
    }
  }
}
