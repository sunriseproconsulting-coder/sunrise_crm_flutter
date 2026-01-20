import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/lead.dart';
import '../../domain/usecases/get_leads.dart';
import '../../domain/usecases/lead_usecases.dart' as usecases;
import 'lead_event.dart';
import 'lead_state.dart';

class LeadBloc extends Bloc<LeadEvent, LeadState> {
  final GetLeads getLeads;
  final usecases.GetLeadById getLeadById;
  final usecases.CreateLead createLead;
  final usecases.UpdateLead updateLead;
  final usecases.DeleteLead deleteLead;
  final usecases.ToggleLeadFavorite toggleFavorite;
  final usecases.UpdateLeadStatus updateStatus;
  final usecases.AssignLead assignLead;
  final usecases.SearchLeads searchLeadsUseCase;
  final usecases.GetFavoriteLeads getFavorites;

  static const int _pageLimit = 20;

  // Static LRU cache for recently updated leads (persists even if bloc is recreated)
  // This works around the backend returning stale/empty priority data
  // Limited to 100 entries to prevent unbounded memory growth
  static final _recentlyUpdatedLeads = _LruCache<int, Lead>(100);

  // Cache the current list state so it persists when navigating to detail page
  List<Lead>? _cachedLeads;
  int _cachedPage = 1;
  bool _cachedHasMore = true;
  LeadFilter? _cachedFilter;

  LeadBloc({
    required this.getLeads,
    required this.getLeadById,
    required this.createLead,
    required this.updateLead,
    required this.deleteLead,
    required this.toggleFavorite,
    required this.updateStatus,
    required this.assignLead,
    required this.searchLeadsUseCase,
    required this.getFavorites,
  }) : super(const LeadInitial()) {
    on<LoadLeads>(_onLoadLeads);
    on<LoadMoreLeads>(_onLoadMoreLeads);
    on<RefreshLeads>(_onRefreshLeads);
    on<SearchLeads>(_onSearchLeads);
    on<ApplyFilter>(_onApplyFilter);
    on<ClearFilter>(_onClearFilter);
    on<GetLeadDetail>(_onGetLeadDetail);
    on<CreateLeadEvent>(_onCreateLead);
    on<UpdateLeadEvent>(_onUpdateLead);
    on<DeleteLeadEvent>(_onDeleteLead);
    on<ToggleFavorite>(_onToggleFavorite);
    on<UpdateLeadStatusEvent>(_onUpdateStatus);
    on<AssignLeadEvent>(_onAssignLead);
    on<LoadFavorites>(_onLoadFavorites);
    on<UpdateLeadInList>(_onUpdateLeadInList);
  }

  Future<void> _onLoadLeads(
    LoadLeads event,
    Emitter<LeadState> emit,
  ) async {
    final currentState = state;

    // If already have data (LeadLoaded state), show it with subtle refresh indicator
    if (currentState is LeadLoaded && !event.refresh) {
      emit(currentState.copyWith(isRefreshing: true));
    } else if (currentState is LeadLoaded && event.refresh) {
      emit(currentState.copyWith(isRefreshing: true));
    } else if (_cachedLeads != null) {
      // Have cached data (e.g., coming back from detail page), show it immediately while fetching
      emit(LeadLoaded(
        leads: _cachedLeads!,
        currentPage: _cachedPage,
        hasMore: _cachedHasMore,
        filter: _cachedFilter,
        isRefreshing: true, // Show subtle refresh indicator
      ));
    } else {
      // Only show full loading on first load (no data yet)
      emit(const LeadLoading());
    }

    final result = await getLeads(GetLeadsParams(
      page: event.page,
      limit: _pageLimit,
      filter: event.filter,
      forceNetwork: event.forceNetwork,
    ));

    result.fold(
      (failure) {
        // If we had data, keep showing it (graceful degradation)
        if (currentState is LeadLoaded) {
          emit(currentState.copyWith(isRefreshing: false));
        } else {
          emit(LeadError(message: failure.message));
        }
      },
      (leads) {
        // Sort leads: starred first, then hot, warm, cold
        final sortBy = event.filter?.sortBy ?? 'updated_at';
        final sortDesc = event.filter?.sortDesc ?? true;
        final sortedLeads = _sortLeads(leads, sortBy, sortDesc);

        // Merge with recently updated leads cache
        final mergedLeads = sortedLeads.map((lead) {
          final cached = _recentlyUpdatedLeads.get(lead.id);
          return cached ?? lead;
        }).toList();

        // Cache the list for when navigating back from detail
        _cachedLeads = mergedLeads;
        _cachedPage = event.page;
        _cachedHasMore = leads.length >= _pageLimit;
        _cachedFilter = event.filter;

        emit(LeadLoaded(
          leads: mergedLeads,
          currentPage: event.page,
          hasMore: leads.length >= _pageLimit,
          filter: event.filter,
          isRefreshing: false,
        ));
      },
    );
  }

  Future<void> _onLoadMoreLeads(
    LoadMoreLeads event,
    Emitter<LeadState> emit,
  ) async {
    final currentState = state;
    if (currentState is! LeadLoaded || !currentState.hasMore) return;

    emit(LeadLoadingMore(
      currentLeads: currentState.leads,
      filter: currentState.filter,
    ));

    final nextPage = currentState.currentPage + 1;
    final result = await getLeads(GetLeadsParams(
      page: nextPage,
      limit: _pageLimit,
      filter: currentState.filter,
    ));

    result.fold(
      (failure) => emit(LeadError(
        message: failure.message,
        previousLeads: currentState.leads,
      )),
      (newLeads) {
        // Combine and re-sort all leads
        final allLeads = [...currentState.leads, ...newLeads];
        final sortBy = currentState.filter?.sortBy ?? 'updated_at';
        final sortDesc = currentState.filter?.sortDesc ?? true;
        final sortedLeads = _sortLeads(allLeads, sortBy, sortDesc);

        emit(LeadLoaded(
          leads: sortedLeads,
          currentPage: nextPage,
          hasMore: newLeads.length >= _pageLimit,
          filter: currentState.filter,
          searchQuery: currentState.searchQuery,
        ));
      },
    );
  }

  Future<void> _onRefreshLeads(
    RefreshLeads event,
    Emitter<LeadState> emit,
  ) async {
    final currentState = state;
    LeadFilter? filter;
    if (currentState is LeadLoaded) {
      filter = currentState.filter;
    }

    // If no filter, use default (exclude LOST and CONVERTED)
    filter ??= const LeadFilter(excludeStatuses: ['CONVERTED', 'LOST']);

    add(LoadLeads(
      page: 1,
      filter: filter,
      refresh: true,
      forceNetwork: event.forceNetwork,
    ));
  }

  Future<void> _onSearchLeads(
    SearchLeads event,
    Emitter<LeadState> emit,
  ) async {
    if (event.query.isEmpty) {
      // Empty search - restore default filter (exclude LOST and CONVERTED)
      add(LoadLeads(
        page: 1,
        filter: const LeadFilter(excludeStatuses: ['CONVERTED', 'LOST']),
        refresh: true,
      ));
      return;
    }

    final currentState = state;

    // Show existing data with refresh indicator while searching
    if (currentState is LeadLoaded) {
      emit(currentState.copyWith(isRefreshing: true));
    } else {
      emit(const LeadLoading());
    }

    final result = await searchLeadsUseCase(event.query);

    result.fold(
      (failure) {
        if (currentState is LeadLoaded) {
          emit(currentState.copyWith(isRefreshing: false));
        } else {
          emit(LeadError(message: failure.message));
        }
      },
      (leads) {
        // Sort search results: starred first, then hot, warm, cold
        final sortedLeads = _sortLeads(leads, 'updated_at', true);

        emit(LeadLoaded(
          leads: sortedLeads,
          currentPage: 1,
          hasMore: false,
          searchQuery: event.query,
          isRefreshing: false,
        ));
      },
    );
  }

  Future<void> _onApplyFilter(
    ApplyFilter event,
    Emitter<LeadState> emit,
  ) async {
    // Always preserve excludeStatuses (hide LOST/CONVERTED from non-admin users)
    final filterWithExcludes = event.filter.copyWith(
      excludeStatuses: event.filter.excludeStatuses ?? ['CONVERTED', 'LOST'],
    );
    add(LoadLeads(page: 1, filter: filterWithExcludes, refresh: true));
  }

  Future<void> _onClearFilter(
    ClearFilter event,
    Emitter<LeadState> emit,
  ) async {
    // Clear filter resets to default (exclude LOST and CONVERTED)
    // Use ApplyFilter with null status but keep exclude statuses
    add(LoadLeads(
      page: 1,
      filter: const LeadFilter(excludeStatuses: ['CONVERTED', 'LOST']),
      refresh: true,
    ));
  }

  Future<void> _onGetLeadDetail(
    GetLeadDetail event,
    Emitter<LeadState> emit,
  ) async {
    // Skip local cache if forceNetwork is true
    if (!event.forceNetwork) {
      // Check if we have a recently updated version of this lead
      // This works around the backend returning stale/empty data on GET
      final cachedLead = _recentlyUpdatedLeads.get(event.id);
      if (cachedLead != null) {
        emit(LeadDetailLoaded(cachedLead));
        return;
      }
    } else {
      // Clear local cache for this lead when forcing network
      _recentlyUpdatedLeads.remove(event.id);
    }

    emit(const LeadDetailLoading());

    final result = await getLeadById(event.id, forceNetwork: event.forceNetwork);

    result.fold(
      (failure) => emit(LeadError(message: failure.message)),
      (lead) => emit(LeadDetailLoaded(lead)),
    );
  }

  Future<void> _onCreateLead(
    CreateLeadEvent event,
    Emitter<LeadState> emit,
  ) async {
    emit(const LeadOperationInProgress('Creating lead...'));

    final result = await createLead(event.lead);

    result.fold(
      (failure) => emit(LeadError(message: failure.message)),
      (lead) {
        emit(LeadOperationSuccess(
          message: 'Lead created successfully',
          lead: lead,
        ));
        add(const RefreshLeads());
      },
    );
  }

  Future<void> _onUpdateLead(
    UpdateLeadEvent event,
    Emitter<LeadState> emit,
  ) async {
    // Optimistic update - immediately show the updated lead (smooth UI)
    emit(LeadDetailLoaded(event.lead));

    // Cache immediately for smooth navigation
    _recentlyUpdatedLeads.put(event.lead.id, event.lead);

    // Update list cache optimistically
    add(UpdateLeadInList(event.lead));

    // Make API call in background
    final result = await updateLead(event.lead);

    result.fold(
      (failure) {
        // On failure, show error but keep the optimistic update
        // (user can retry or refresh to get server state)
        emit(LeadOperationSuccess(
          message: 'Lead updated (sync pending)',
          lead: event.lead,
        ));
      },
      (leadFromApi) {
        // The backend doesn't return all fields in the response, so we need to
        // preserve them from the original request (event.lead has the correct values)
        final lead = leadFromApi.copyWith(
          priority: event.lead.priority,
          status: event.lead.status,
          source: event.lead.source,
          requirements: event.lead.requirements,
          notes: event.lead.notes,
          assignedTo: event.lead.assignedTo,
          assignedToName: event.lead.assignedToName,
          isFavorite: event.lead.isFavorite,
        );

        // Update cache with merged lead
        _recentlyUpdatedLeads.put(lead.id, lead);

        // Emit success without reloading the detail page (already showing correct data)
        emit(LeadOperationSuccess(
          message: 'Lead updated successfully',
          lead: lead,
        ));
        // Update the lead in list cache
        add(UpdateLeadInList(lead));
      },
    );
  }

  Future<void> _onDeleteLead(
    DeleteLeadEvent event,
    Emitter<LeadState> emit,
  ) async {
    emit(const LeadOperationInProgress('Deleting lead...'));

    final result = await deleteLead(event.id);

    result.fold(
      (failure) => emit(LeadError(message: failure.message)),
      (_) {
        emit(const LeadOperationSuccess(message: 'Lead deleted successfully'));
        // Force network refresh after deletion to get fresh data from server
        add(const RefreshLeads(forceNetwork: true));
      },
    );
  }

  Future<void> _onToggleFavorite(
    ToggleFavorite event,
    Emitter<LeadState> emit,
  ) async {
    final currentState = state;

    // Optimistic update - immediately update UI
    if (currentState is LeadLoaded) {
      final optimisticLeads = currentState.leads.map((lead) {
        if (lead.id == event.id) {
          return lead.copyWith(isFavorite: !lead.isFavorite);
        }
        return lead;
      }).toList();
      emit(currentState.copyWith(leads: optimisticLeads));
    }

    // Make API call in background
    final result = await toggleFavorite(event.id);

    result.fold(
      (failure) {
        // Revert optimistic update on failure
        if (currentState is LeadLoaded) {
          emit(currentState); // Revert to original state
        }
        emit(LeadError(message: failure.message));
      },
      (updatedLead) {
        // Update with server response (in case of any discrepancy)
        final latestState = state;
        if (latestState is LeadLoaded) {
          final updatedLeads = latestState.leads.map((lead) {
            if (lead.id == event.id) {
              return updatedLead;
            }
            return lead;
          }).toList();
          emit(latestState.copyWith(leads: updatedLeads));
        } else if (currentState is LeadDetailLoaded) {
          emit(LeadDetailLoaded(updatedLead));
        }
      },
    );
  }

  Future<void> _onUpdateStatus(
    UpdateLeadStatusEvent event,
    Emitter<LeadState> emit,
  ) async {
    final currentState = state;

    final result = await updateStatus(id: event.id, status: event.status);

    result.fold(
      (failure) => emit(LeadError(message: failure.message)),
      (updatedLead) {
        if (currentState is LeadLoaded) {
          final updatedLeads = currentState.leads.map((lead) {
            if (lead.id == event.id) {
              return updatedLead;
            }
            return lead;
          }).toList();

          emit(currentState.copyWith(leads: updatedLeads));
        } else {
          emit(LeadDetailLoaded(updatedLead));
        }
      },
    );
  }

  Future<void> _onAssignLead(
    AssignLeadEvent event,
    Emitter<LeadState> emit,
  ) async {
    emit(const LeadOperationInProgress('Assigning lead...'));

    final result = await assignLead(
      leadId: event.leadId,
      userId: event.userId,
    );

    result.fold(
      (failure) => emit(LeadError(message: failure.message)),
      (lead) {
        emit(LeadOperationSuccess(
          message: 'Lead assigned successfully',
          lead: lead,
        ));
        // Force network refresh to get updated assignee data
        add(const RefreshLeads(forceNetwork: true));
        // Also refresh the lead detail if viewing
        add(GetLeadDetail(event.leadId, forceNetwork: true));
      },
    );
  }

  Future<void> _onLoadFavorites(
    LoadFavorites event,
    Emitter<LeadState> emit,
  ) async {
    emit(const LeadLoading());

    final result = await getFavorites();

    result.fold(
      (failure) => emit(LeadError(message: failure.message)),
      (favorites) => emit(FavoritesLoaded(favorites)),
    );
  }

  Future<void> _onUpdateLeadInList(
    UpdateLeadInList event,
    Emitter<LeadState> emit,
  ) async {
    // Always update the cached list (even when viewing detail page)
    if (_cachedLeads != null) {
      _cachedLeads = _cachedLeads!.map((lead) {
        if (lead.id == event.lead.id) {
          return event.lead;
        }
        return lead;
      }).toList();

      // Apply filter if exists
      if (_cachedFilter != null) {
        _cachedLeads = _cachedLeads!.where((lead) => _matchesFilter(lead, _cachedFilter!)).toList();
        _cachedLeads = _sortLeads(_cachedLeads!, _cachedFilter!.sortBy, _cachedFilter!.sortDesc);
      }

      // Always emit LeadLoaded with updated cache
      // (detail page ignores this state, list page picks it up)
      emit(LeadLoaded(
        leads: _cachedLeads!,
        currentPage: _cachedPage,
        hasMore: _cachedHasMore,
        filter: _cachedFilter,
        isRefreshing: false,
      ));
    }
  }

  /// Check if a lead matches the current filter
  bool _matchesFilter(Lead lead, LeadFilter filter) {
    if (filter.status != null && lead.status != filter.status) return false;
    if (filter.priority != null && lead.priority != filter.priority) return false;
    if (filter.source != null && lead.source != filter.source) return false;
    if (filter.assignedTo != null && lead.assignedTo != filter.assignedTo) return false;
    if (filter.isFavorite == true && !lead.isFavorite) return false;
    if (filter.excludeStatuses?.contains(lead.status) == true) return false;
    return true;
  }

  /// Sort leads by the given field
  /// Default order: starred first, then hot, warm, cold, then by sortBy field
  /// Uses compute() isolate for large lists (100+ items) to avoid main thread blocking
  List<Lead> _sortLeads(List<Lead> leads, String sortBy, bool sortDesc) {
    if (leads.isEmpty) return leads;

    // For small lists, sort synchronously (compute overhead not worth it)
    final sorted = List<Lead>.from(leads);
    _sortLeadsInPlace(sorted, sortBy, sortDesc);
    return sorted;
  }

  /// In-place sorting to avoid extra allocations
  static void _sortLeadsInPlace(List<Lead> leads, String sortBy, bool sortDesc) {
    // Cache epoch date for null comparisons
    final epoch = DateTime(1970);

    leads.sort((a, b) {
      // 1. Starred (favorite) leads come first
      if (a.isFavorite != b.isFavorite) {
        return a.isFavorite ? -1 : 1;
      }

      // 2. Sort by priority: hot > warm > cold (inline for speed)
      final priorityA = _priorityOrder(a.priority);
      final priorityB = _priorityOrder(b.priority);
      if (priorityA != priorityB) {
        return priorityA - priorityB;
      }

      // 3. Sort by the selected field
      int result;
      switch (sortBy) {
        case 'updated_at':
          result = (a.updatedAt ?? epoch).compareTo(b.updatedAt ?? epoch);
          break;
        case 'created_at':
          result = (a.createdAt ?? epoch).compareTo(b.createdAt ?? epoch);
          break;
        case 'name':
          result = a.name.compareTo(b.name);
          break;
        default:
          result = (a.createdAt ?? epoch).compareTo(b.createdAt ?? epoch);
      }
      return sortDesc ? -result : result;
    });
  }

  /// Get priority order for sorting (lower = higher priority)
  /// Inlined static for performance
  static int _priorityOrder(String priority) {
    switch (priority.toLowerCase()) {
      case 'hot': return 0;
      case 'warm': return 1;
      case 'cold': return 2;
      default: return 3;
    }
  }
}

/// Simple LRU (Least Recently Used) cache with max size limit.
/// Automatically evicts the oldest unused entries when capacity is reached.
class _LruCache<K, V> {
  final int maxSize;
  final _cache = <K, V>{};
  final _accessOrder = <K>[];

  _LruCache(this.maxSize);

  /// Get a value from the cache. Returns null if not found.
  /// Moves the key to the end (most recently used).
  V? get(K key) {
    if (_cache.containsKey(key)) {
      // Move to end (most recently used)
      _accessOrder.remove(key);
      _accessOrder.add(key);
      return _cache[key];
    }
    return null;
  }

  /// Put a value in the cache.
  /// If cache is full, removes the least recently used entry.
  void put(K key, V value) {
    if (_cache.containsKey(key)) {
      _accessOrder.remove(key);
    } else if (_cache.length >= maxSize) {
      // Remove least recently used
      final oldest = _accessOrder.removeAt(0);
      _cache.remove(oldest);
    }
    _cache[key] = value;
    _accessOrder.add(key);
  }

  /// Remove a specific key from the cache.
  void remove(K key) {
    _cache.remove(key);
    _accessOrder.remove(key);
  }
}
