import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/widgets/animated_list_item.dart';
import '../../../../core/widgets/skeleton_loading.dart';
import '../../../../injection_container.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../dashboard/presentation/pages/main_shell.dart';
import '../../domain/entities/lead.dart';
import '../bloc/lead_bloc.dart';
import '../bloc/lead_event.dart';
import '../bloc/lead_state.dart';
import '../widgets/lead_card.dart';
import '../widgets/lead_filter_sheet.dart';
import '../widgets/lead_search_bar.dart';

class LeadListPage extends StatefulWidget {
  const LeadListPage({super.key});

  @override
  State<LeadListPage> createState() => _LeadListPageState();
}

class _LeadListPageState extends State<LeadListPage>
    with AutomaticKeepAliveClientMixin {
  final _scrollController = ScrollController();
  LeadFilter? _currentFilter;
  List<FilterUser> _users = [];

  // Animation tracking
  bool _shouldAnimate = true;
  int _lastLeadCount = 0;

  // Quick filter dropdowns
  int? _selectedUserId;
  String? _selectedStatus;
  bool _showHiddenStatuses = false;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);

    // Delay loading to ensure token is ready from secure storage
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeData();
    });
  }

  void _initializeData() {
    // Always set default filter to exclude CONVERTED and LOST
    _currentFilter = const LeadFilter(
      excludeStatuses: ['CONVERTED', 'LOST'],
    );

    // Check if we need to reload with the filter
    final currentState = context.read<LeadBloc>().state;
    if (currentState is LeadLoaded) {
      // Check if current filter already excludes CONVERTED and LOST
      final existingFilter = currentState.filter;
      final needsReload = existingFilter == null ||
          existingFilter.excludeStatuses == null ||
          !existingFilter.excludeStatuses!.contains('CONVERTED') ||
          !existingFilter.excludeStatuses!.contains('LOST');

      if (needsReload) {
        context.read<LeadBloc>().add(ApplyFilter(_currentFilter!));
      }
    } else {
      // First load - apply filter
      context.read<LeadBloc>().add(ApplyFilter(_currentFilter!));
    }

    _loadUsersBasedOnRole();
  }

  Future<void> _loadUsersBasedOnRole() async {
    try {
      final authState = context.read<AuthBloc>().state;
      if (authState is! AuthAuthenticated) return;

      final currentUser = authState.user;
      final apiClient = sl<ApiClient>();

      List<FilterUser> users = [];

      if (currentUser.isAdmin || currentUser.isHR) {
        // Admin/HR: Load ALL users
        final response = await apiClient.get('/users');
        if (response.data['success'] == true) {
          final data = response.data['data'];
          // API returns { users: [...], total: X } or just [...]
          final usersData = data is List ? data : (data['users'] as List? ?? []);
          users = usersData.map((u) => FilterUser(
            id: u['id'] as int,
            name: u['name'] as String,
          )).toList();
        }
      } else if (currentUser.isTeamLead) {
        // L2 (Team Lead): Load team members + self
        // Add self first
        users.add(FilterUser(id: currentUser.id, name: 'My Leads'));

        // Load team members
        final response = await apiClient.get('/users/team/${currentUser.id}');
        if (response.data['success'] == true) {
          final data = response.data['data'];
          // API returns { team: [...] } or { members: [...] } or just [...]
          List<dynamic> usersData = [];
          if (data is List) {
            usersData = data;
          } else if (data is Map) {
            usersData = data['team'] as List? ?? data['members'] as List? ?? data['users'] as List? ?? [];
          }
          for (final u in usersData) {
            final userId = u['id'] as int;
            if (userId != currentUser.id) {
              users.add(FilterUser(id: userId, name: u['name'] as String));
            }
          }
        }
      } else {
        // L1 (Sales Executive): Only self
        users.add(FilterUser(id: currentUser.id, name: 'My Leads'));
      }

      // Defer setState to next frame to avoid mid-frame rebuilds that cause jank
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() => _users = users);
        }
      });
    } catch (e) {
      // Log error for debugging
      debugPrint('Failed to load users for filter: $e');
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_isBottom) {
      context.read<LeadBloc>().add(const LoadMoreLeads());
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
        title: BlocBuilder<LeadBloc, LeadState>(
          builder: (context, state) {
            int count = 0;
            if (state is LeadLoaded) {
              count = state.leads.length;
            } else if (state is LeadLoadingMore) {
              count = state.currentLeads.length;
            }
            return Text(count > 0 ? 'Leads ($count)' : 'Leads');
          },
        ),
        actions: [
          IconButton(
            icon: Stack(
              children: [
                const Icon(Icons.filter_list),
                if (_currentFilter != null)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
            onPressed: _showFilterSheet,
          ),
          IconButton(
            icon: const Icon(Icons.star),
            onPressed: () => context.push('/leads/favorites'),
          ),
        ],
      ),
      body: BlocConsumer<LeadBloc, LeadState>(
        // Only listen for list-level operations, not detail-level operations
        // This prevents duplicate snackbars when detail page is open
        listenWhen: (previous, current) {
          if (current is LeadOperationSuccess) {
            // Don't show snackbar for assign/update messages - detail page handles those
            final msg = current.message.toLowerCase();
            if (msg.contains('assigned') || msg.contains('updated') || msg.contains('status')) {
              return false;
            }
          }
          return true;
        },
        // Optimized buildWhen: prevent unnecessary rebuilds during refresh
        buildWhen: (previous, current) {
          // Don't rebuild on LeadOperationSuccess - listener handles the snackbar
          if (current is LeadOperationSuccess) return false;

          // Don't rebuild if just transitioning to refresh state with same data
          if (previous is LeadLoaded && current is LeadLoaded) {
            // Only rebuild if actual lead data changed, not just isRefreshing flag
            if (previous.leads == current.leads && previous.isRefreshing != current.isRefreshing) {
              // Still allow rebuild if going FROM refreshing TO not refreshing (new data arrived)
              return !current.isRefreshing;
            }
            return previous.leads != current.leads;
          }

          return current is LeadLoading ||
              current is LeadLoaded ||
              current is LeadLoadingMore ||
              (current is LeadError && current.previousLeads != null);
        },
        listener: (context, state) {
          if (state is LeadError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
              ),
            );
          } else if (state is LeadOperationSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.success,
                duration: const Duration(milliseconds: 500),
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is LeadLoading) {
            return const Padding(
              padding: EdgeInsets.all(12),
              child: LeadListSkeleton(itemCount: 6),
            );
          }

          if (state is LeadError && state.previousLeads == null) {
            return _buildErrorState(state.message);
          }

          List<Lead> leads = [];
          bool isLoadingMore = false;
          bool isRefreshing = false;

          if (state is LeadLoaded) {
            leads = state.leads;
            _currentFilter = state.filter;
            isRefreshing = state.isRefreshing;
          } else if (state is LeadLoadingMore) {
            leads = state.currentLeads;
            isLoadingMore = true;
          } else if (state is LeadError && state.previousLeads != null) {
            leads = state.previousLeads!;
          }

          // Track if this is a fresh load that should animate
          if (leads.length != _lastLeadCount) {
            _shouldAnimate = true;
            _lastLeadCount = leads.length;
          }

          return Stack(
            children: [
              RefreshIndicator(
                onRefresh: () async {
                  // Haptic feedback when refresh triggers
                  HapticFeedback.mediumImpact();
                  _shouldAnimate = true; // Re-enable animation on refresh

                  // Force network fetch on pull-to-refresh
                  context.read<LeadBloc>().add(const RefreshLeads(forceNetwork: true));
                  // Wait for the state to change (not refreshing anymore)
                  await context.read<LeadBloc>().stream.firstWhere(
                    (state) => state is LeadLoaded && !state.isRefreshing,
                  ).timeout(
                    const Duration(seconds: 10),
                    onTimeout: () => const LeadLoaded(leads: [], currentPage: 1, hasMore: false),
                  );
                },
                child: CustomScrollView(
                  controller: _scrollController,
                  cacheExtent: 500,
                  slivers: [
                    // Search bar
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                        child: LeadSearchBar(
                          onSearch: (query) {
                            context.read<LeadBloc>().add(SearchLeads(query));
                          },
                        ),
                      ),
                    ),
                    // Filter dropdowns
                    SliverToBoxAdapter(
                      child: _buildFilterBar(),
                    ),
                    const SliverToBoxAdapter(
                      child: SizedBox(height: 8),
                    ),
                    // Leads list or empty state
                    if (leads.isEmpty)
                      SliverFillRemaining(
                        child: _buildEmptyState(),
                      )
                    else
                      SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            if (index >= leads.length) {
                              return const Center(
                                child: Padding(
                                  padding: EdgeInsets.all(16),
                                  child: CircularProgressIndicator(),
                                ),
                              );
                            }

                            final lead = leads[index];
                            final authState = context.read<AuthBloc>().state;
                            final isAdmin = authState is AuthAuthenticated &&
                                (authState.user.role == 'ADMIN' || authState.user.role == 'HR');

                            final card = LeadCard(
                              key: ValueKey('lead_${lead.id}'),
                              lead: lead,
                              onTap: () {
                                _shouldAnimate = false; // Don't animate on return
                                context.push('/leads/${lead.id}');
                              },
                              onFavoriteToggle: () {
                                context.read<LeadBloc>().add(ToggleFavorite(lead.id));
                              },
                              onCall: () => _makePhoneCall(lead.phone),
                              onWhatsApp: () => _openWhatsApp(lead.phone),
                              isAdmin: isAdmin,
                              onShare: isAdmin ? () => _shareLead(lead) : null,
                            );

                            // Apply staggered animation only for first 15 items on fresh loads
                            if (_shouldAnimate && index < 15) {
                              return AnimatedListItem(
                                key: ValueKey('animated_${lead.id}'),
                                index: index,
                                child: card,
                              );
                            }

                            return card;
                          },
                          childCount: leads.length + (isLoadingMore ? 1 : 0),
                          addAutomaticKeepAlives: false,
                        ),
                      ),
                    // Bottom padding
                    const SliverToBoxAdapter(
                      child: SizedBox(height: 20),
                    ),
                  ],
                ),
              ),
              // Subtle refresh indicator at top
              if (isRefreshing)
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: LinearProgressIndicator(
                    backgroundColor: Colors.transparent,
                    minHeight: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      AppColors.primary.withValues(alpha: 0.8),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildFilterBar() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Status options - aligned with LeadStatus.values from API
    final activeStatuses = ['new', 'contacted', 'interested', 'site_visit_planned', 'site_visit_done', 'negotiation'];
    final hiddenStatuses = ['converted', 'lost'];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          // User Filter Dropdown
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: isDark ? Colors.grey[850] : Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: _selectedUserId != null
                      ? AppColors.primary
                      : (isDark ? Colors.grey[700]! : Colors.grey[300]!),
                ),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<int?>(
                  value: _selectedUserId,
                  isExpanded: true,
                  hint: Text(
                    _users.isEmpty ? 'Users...' : 'All Users',
                    style: TextStyle(
                      fontSize: 15,
                      color: isDark ? Colors.white60 : Colors.black54,
                    ),
                  ),
                  icon: Icon(Icons.keyboard_arrow_down, size: 20, color: isDark ? Colors.white70 : Colors.black54),
                  style: TextStyle(fontSize: 15, color: isDark ? Colors.white : Colors.black87),
                  items: [
                    DropdownMenuItem<int?>(
                      value: null,
                      child: Text('All Users', style: TextStyle(color: isDark ? Colors.white : Colors.black87)),
                    ),
                    ..._users.map((user) => DropdownMenuItem<int?>(
                      value: user.id,
                      child: Text(user.name, overflow: TextOverflow.ellipsis, style: TextStyle(color: isDark ? Colors.white : Colors.black87)),
                    )),
                  ],
                  onChanged: _users.isEmpty ? null : (value) {
                    setState(() => _selectedUserId = value);
                    _applyQuickFilters();
                  },
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Status Filter Dropdown
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: isDark ? Colors.grey[850] : Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: _selectedStatus != null
                      ? AppColors.primary
                      : (isDark ? Colors.grey[700]! : Colors.grey[300]!),
                ),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String?>(
                  value: _selectedStatus,
                  isExpanded: true,
                  hint: Text(
                    'All Status',
                    style: TextStyle(
                      fontSize: 15,
                      color: isDark ? Colors.white60 : Colors.black54,
                    ),
                  ),
                  icon: Icon(Icons.keyboard_arrow_down, size: 20, color: isDark ? Colors.white70 : Colors.black54),
                  style: TextStyle(fontSize: 15, color: isDark ? Colors.white : Colors.black87),
                  items: [
                    DropdownMenuItem<String?>(
                      value: null,
                      child: Text('Active Leads', style: TextStyle(color: isDark ? Colors.white : Colors.black87)),
                    ),
                    ...activeStatuses.map((status) => DropdownMenuItem<String?>(
                      value: status,
                      child: Row(
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: Color(LeadStatus.getColorCode(status)),
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              LeadStatus.getDisplayName(status),
                              style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    )),
                    DropdownMenuItem<String?>(
                      value: '__show_all__',
                      child: Row(
                        children: [
                          Icon(_showHiddenStatuses ? Icons.visibility_off : Icons.visibility, size: 14, color: AppColors.primary),
                          const SizedBox(width: 6),
                          Text(_showHiddenStatuses ? 'Hide Closed' : 'Show All', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600, fontSize: 13)),
                        ],
                      ),
                    ),
                    if (_showHiddenStatuses) ...[
                      const DropdownMenuItem<String?>(enabled: false, value: '__divider__', child: Divider()),
                      ...hiddenStatuses.map((status) => DropdownMenuItem<String?>(
                        value: status,
                        child: Row(
                          children: [
                            Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                color: Color(LeadStatus.getColorCode(status)),
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(LeadStatus.getDisplayName(status), style: TextStyle(color: Colors.grey[600])),
                          ],
                        ),
                      )),
                    ],
                  ],
                  onChanged: (value) {
                    if (value == '__show_all__') {
                      setState(() => _showHiddenStatuses = !_showHiddenStatuses);
                      if (!_showHiddenStatuses && hiddenStatuses.contains(_selectedStatus)) {
                        setState(() => _selectedStatus = null);
                      }
                      _applyQuickFilters();
                      return;
                    }
                    if (value == '__divider__') return;
                    setState(() => _selectedStatus = value);
                    _applyQuickFilters();
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _applyQuickFilters() {
    LeadFilter newFilter;

    // Status values are now aligned with API - use directly (uppercase for API)
    String? dbStatus;
    if (_selectedStatus != null) {
      dbStatus = _selectedStatus!.toUpperCase();
    }

    if (dbStatus != null) {
      // Specific status selected - show only that status
      newFilter = LeadFilter(
        status: dbStatus,
        assignedTo: _selectedUserId,
      );
    } else if (_showHiddenStatuses) {
      // Show all leads (no exclusions)
      newFilter = LeadFilter(
        assignedTo: _selectedUserId,
      );
    } else {
      // Default: exclude CONVERTED and LOST
      newFilter = LeadFilter(
        excludeStatuses: const ['CONVERTED', 'LOST'],
        assignedTo: _selectedUserId,
      );
    }

    setState(() => _currentFilter = newFilter);
    context.read<LeadBloc>().add(ApplyFilter(newFilter));
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.people_outline,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No leads found',
            style: TextStyle(
              fontSize: 20,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _currentFilter != null && _currentFilter!.hasActiveFilters
                ? 'Try adjusting your filters'
                : 'Add your first lead to get started',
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
              context.read<LeadBloc>().add(const RefreshLeads(forceNetwork: true));
            },
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => SizedBox(
        height: MediaQuery.of(context).size.height * 0.75,
        child: LeadFilterSheet(
          initialFilter: _currentFilter,
          users: _users,
          onApply: (filter) {
            setState(() => _currentFilter = filter);
            this.context.read<LeadBloc>().add(ApplyFilter(filter));
          },
          onClear: () {
            // Reset to default filter (exclude LOST and CONVERTED)
            setState(() {
              _currentFilter = const LeadFilter(excludeStatuses: ['CONVERTED', 'LOST']);
              _selectedUserId = null;
              _selectedStatus = null;
              _showHiddenStatuses = false;
            });
            this.context.read<LeadBloc>().add(const ClearFilter());
          },
        ),
      ),
    );
  }

  Future<void> _makePhoneCall(String phone) async {
    final uri = Uri(scheme: 'tel', path: phone);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> _openWhatsApp(String phone) async {
    // Validate phone number
    if (phone.isEmpty || phone == 'N/A') {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Invalid phone number')),
        );
      }
      return;
    }

    // Clean phone number - keep only digits
    String cleanPhone = phone.replaceAll(RegExp(r'[^\d]'), '');

    // Remove leading zeros
    cleanPhone = cleanPhone.replaceFirst(RegExp(r'^0+'), '');

    // Ensure minimum length
    if (cleanPhone.length < 10) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Phone number too short')),
        );
      }
      return;
    }

    // Add country code if not present (assuming 10-digit Indian numbers)
    if (cleanPhone.length == 10) {
      cleanPhone = '91$cleanPhone';
    }

    // wa.me URL format: https://wa.me/919876543210 (no + sign)
    final uri = Uri.parse('https://wa.me/$cleanPhone');

    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not open WhatsApp: $e')),
        );
      }
    }
  }

  void _shareLead(Lead lead) {
    final shareText = '''
Lead Details:
Name: ${lead.name}
Phone: ${lead.phone}
${lead.email != null ? 'Email: ${lead.email}' : ''}
Status: ${lead.displayStatus}
Priority: ${lead.priority}
${lead.requirements != null ? 'Requirements: ${lead.requirements}' : ''}
${lead.source.isNotEmpty ? 'Source: ${lead.source}' : ''}
'''.trim();

    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Share Lead',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: SelectableText(shareText),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        _openWhatsApp(lead.phone);
                      },
                      icon: const Icon(Icons.chat),
                      label: const Text('WhatsApp'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF25D366),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        _makePhoneCall(lead.phone);
                      },
                      icon: const Icon(Icons.phone),
                      label: const Text('Call'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.success,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
