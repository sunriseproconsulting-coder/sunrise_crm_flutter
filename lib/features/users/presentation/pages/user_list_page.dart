import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../domain/entities/user.dart';
import '../bloc/user_bloc.dart';
import '../bloc/user_event.dart';
import '../bloc/user_state.dart';

class UserListPage extends StatefulWidget {
  const UserListPage({super.key});

  @override
  State<UserListPage> createState() => _UserListPageState();
}

class _UserListPageState extends State<UserListPage> {
  final _searchController = TextEditingController();
  final Set<int> _expandedNodes = {};
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    // Delay loading to ensure token is ready from secure storage
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  void _loadData() {
    context.read<UserBloc>().add(const LoadTeamHierarchy());
    context.read<UserBloc>().add(const LoadRoles());
    context.read<UserBloc>().add(const LoadTeamLeads());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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
        title: const Text('Users'),
        actions: [
          IconButton(
            icon: const Icon(Icons.unfold_more),
            tooltip: 'Expand All',
            onPressed: _expandAll,
          ),
          IconButton(
            icon: const Icon(Icons.unfold_less),
            tooltip: 'Collapse All',
            onPressed: _collapseAll,
          ),
        ],
      ),
      body: Column(
        children: [
          _buildSearchBar(),
          Expanded(
            child: BlocConsumer<UserBloc, UserState>(
              buildWhen: (previous, current) =>
                  current is UserInitial ||
                  current is UserLoading ||
                  current is UserOperationInProgress ||
                  current is TeamHierarchyLoaded ||
                  current is UserError,
              listenWhen: (previous, current) =>
                  current is UserOperationSuccess ||
                  current is UserError,
              listener: (context, state) {
                if (state is UserOperationSuccess) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.message),
                      backgroundColor: AppColors.success,
                    ),
                  );
                  // Reload hierarchy after any operation
                  context.read<UserBloc>().add(const LoadTeamHierarchy());
                } else if (state is UserError) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.message),
                      backgroundColor: AppColors.error,
                    ),
                  );
                }
              },
              builder: (context, state) {
                // Show loading for initial, loading, and operation states
                if (state is UserInitial || state is UserLoading || state is UserOperationInProgress) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (state is TeamHierarchyLoaded) {
                  return RefreshIndicator(
                    onRefresh: () async {
                      context.read<UserBloc>().add(const LoadTeamHierarchy());
                    },
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      child: _buildTree(state.hierarchy, 0),
                    ),
                  );
                }

                // Handle UsersLoaded state (from BLoC after operations) - just show loading
                // The listener will trigger a hierarchy reload
                if (state is UsersLoaded || state is UserOperationSuccess) {
                  return const Center(child: CircularProgressIndicator());
                }

                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.people_outline, size: 64, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      Text(
                        'No users found',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: Colors.grey[600],
                            ),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        onPressed: () => context.read<UserBloc>().add(const LoadTeamHierarchy()),
                        icon: const Icon(Icons.refresh),
                        label: const Text('Reload'),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/users/create'),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Search users...',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    setState(() {
                      _searchQuery = '';
                    });
                  },
                )
              : null,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        onChanged: (value) {
          setState(() {
            _searchQuery = value.toLowerCase();
          });
        },
      ),
    );
  }

  void _expandAll() {
    final state = context.read<UserBloc>().state;
    if (state is TeamHierarchyLoaded) {
      setState(() {
        _collectAllIds(state.hierarchy, _expandedNodes);
      });
    }
  }

  void _collapseAll() {
    setState(() {
      _expandedNodes.clear();
    });
  }

  void _collectAllIds(TeamHierarchy hierarchy, Set<int> ids) {
    ids.add(hierarchy.user.id);
    for (final child in hierarchy.teamMembers) {
      _collectAllIds(child, ids);
    }
  }

  bool _matchesSearch(TeamHierarchy hierarchy) {
    if (_searchQuery.isEmpty) return true;

    // Check if this user matches
    final user = hierarchy.user;
    if (user.name.toLowerCase().contains(_searchQuery) ||
        user.email.toLowerCase().contains(_searchQuery) ||
        (user.phone?.toLowerCase().contains(_searchQuery) ?? false) ||
        user.role.toLowerCase().contains(_searchQuery)) {
      return true;
    }

    // Check if any child matches
    for (final child in hierarchy.teamMembers) {
      if (_matchesSearch(child)) return true;
    }

    return false;
  }

  Widget _buildTree(TeamHierarchy hierarchy, int depth) {
    // Filter by search
    if (!_matchesSearch(hierarchy)) {
      return const SizedBox.shrink();
    }

    final hasChildren = hierarchy.teamMembers.isNotEmpty;
    final isExpanded = _expandedNodes.contains(hierarchy.user.id);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildTreeNode(hierarchy.user, depth, hasChildren, isExpanded),
        if (hasChildren && isExpanded)
          Padding(
            padding: const EdgeInsets.only(left: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: hierarchy.teamMembers
                  .map((child) => _buildTree(child, depth + 1))
                  .toList(),
            ),
          ),
      ],
    );
  }

  Widget _buildTreeNode(User user, int depth, bool hasChildren, bool isExpanded) {
    final roleColor = _getRoleColor(user.role);

    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: user.isActive ? Colors.grey.shade300 : Colors.red.shade200,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          // Tree connector line
          if (depth > 0)
            Container(
              width: 20,
              height: 44,
              alignment: Alignment.center,
              child: CustomPaint(
                size: const Size(20, 44),
                painter: _TreeConnectorPainter(),
              ),
            ),
          // Expand/collapse button
          if (hasChildren)
            SizedBox(
              width: 40,
              height: 40,
              child: IconButton(
                padding: EdgeInsets.zero,
                icon: Icon(
                  isExpanded ? Icons.expand_less : Icons.expand_more,
                  color: roleColor,
                  size: 24,
                ),
                onPressed: () {
                  setState(() {
                    if (isExpanded) {
                      _expandedNodes.remove(user.id);
                    } else {
                      _expandedNodes.add(user.id);
                    }
                  });
                },
              ),
            )
          else
            const SizedBox(width: 40),
          // Avatar
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: roleColor.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                user.initials,
                style: TextStyle(
                  color: roleColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          // User info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  user.name,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                    color: user.isActive ? null : Colors.grey,
                    decoration: user.isActive ? null : TextDecoration.lineThrough,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: roleColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        user.roleName,
                        style: TextStyle(
                          color: roleColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (!user.isActive) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.red.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          'Inactive',
                          style: TextStyle(
                            color: Colors.red,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                    if (hasChildren) ...[
                      const SizedBox(width: 6),
                      Text(
                        '(${_countTeamMembers(user.id)})',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          // Action menu
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, size: 22),
            onSelected: (value) => _handleAction(value, user),
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'view',
                child: Row(
                  children: [
                    Icon(Icons.visibility, size: 18),
                    SizedBox(width: 8),
                    Text('View'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'edit',
                child: Row(
                  children: [
                    Icon(Icons.edit, size: 18),
                    SizedBox(width: 8),
                    Text('Edit'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: user.isActive ? 'deactivate' : 'activate',
                child: Row(
                  children: [
                    Icon(
                      user.isActive ? Icons.person_off : Icons.person,
                      size: 18,
                      color: user.isActive ? Colors.orange : Colors.green,
                    ),
                    const SizedBox(width: 8),
                    Text(user.isActive ? 'Deactivate' : 'Activate'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete, size: 18, color: Colors.red),
                    SizedBox(width: 8),
                    Text('Delete', style: TextStyle(color: Colors.red)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  int _countTeamMembers(int userId) {
    final state = context.read<UserBloc>().state;
    if (state is TeamHierarchyLoaded) {
      return _countInHierarchy(state.hierarchy, userId);
    }
    return 0;
  }

  int _countInHierarchy(TeamHierarchy hierarchy, int targetId) {
    if (hierarchy.user.id == targetId) {
      return _countAllMembers(hierarchy) - 1; // Exclude self
    }
    for (final child in hierarchy.teamMembers) {
      final count = _countInHierarchy(child, targetId);
      if (count > 0) return count;
    }
    return 0;
  }

  int _countAllMembers(TeamHierarchy hierarchy) {
    int count = 1;
    for (final child in hierarchy.teamMembers) {
      count += _countAllMembers(child);
    }
    return count;
  }

  Color _getRoleColor(String role) {
    switch (role) {
      case 'ADMIN':
        return Colors.purple;
      case 'HR':
        return Colors.teal;
      case 'LEVEL2':
        return Colors.blue;
      case 'LEVEL1':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  void _handleAction(String action, User user) {
    switch (action) {
      case 'view':
        context.push('/users/${user.id}');
        break;
      case 'edit':
        context.push('/users/${user.id}/edit');
        break;
      case 'activate':
        context.read<UserBloc>().add(ActivateUserEvent(user.id));
        break;
      case 'deactivate':
        context.read<UserBloc>().add(DeactivateUserEvent(user.id));
        break;
      case 'delete':
        _confirmDelete(user);
        break;
    }
  }

  void _confirmDelete(User user) {
    final userBloc = context.read<UserBloc>();
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete User'),
        content: Text('Are you sure you want to delete ${user.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              userBloc.add(DeleteUserEvent(user.id));
              Navigator.pop(dialogContext);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

class _TreeConnectorPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.grey.shade400
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    // Vertical line
    canvas.drawLine(
      Offset(size.width / 2, 0),
      Offset(size.width / 2, size.height / 2),
      paint,
    );

    // Horizontal line
    canvas.drawLine(
      Offset(size.width / 2, size.height / 2),
      Offset(size.width, size.height / 2),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
