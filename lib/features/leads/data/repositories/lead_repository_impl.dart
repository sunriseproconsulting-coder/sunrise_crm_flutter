import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../../../core/utils/offline_repository_mixin.dart';
import '../../../../services/sync_service.dart';
import '../../../../services/hive_cache_manager.dart';
import '../../domain/entities/lead.dart';
import '../../domain/repositories/lead_repository.dart';
import '../datasources/lead_remote_datasource.dart';
import '../models/lead_model.dart';

/// Implementation of LeadRepository with offline-first support
///
/// Cache-First Pattern:
/// 1. Return cached data INSTANTLY (no loading spinner)
/// 2. Refresh from network in background
/// 3. Notify UI when fresh data arrives
class LeadRepositoryImpl with OfflineRepositoryMixin implements LeadRepository {
  final LeadRemoteDataSource remoteDataSource;
  @override
  final NetworkInfo networkInfo;
  @override
  final SyncService syncService;
  final HiveCacheManager cacheManager;

  LeadRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
    required this.syncService,
    required this.cacheManager,
  });

  @override
  Future<Either<Failure, List<Lead>>> getLeads({
    required int page,
    int limit = 20,
    LeadFilter? filter,
    bool forceNetwork = false,
  }) async {
    // If forceNetwork is true, skip cache and fetch from network
    if (forceNetwork) {
      if (kDebugMode) {
        print('LeadRepository: Force network fetch requested');
      }
      return _fetchLeadsFromNetwork(page: page, limit: limit, filter: filter);
    }

    // 1. Return cached data INSTANTLY if available
    if (cacheManager.isInitialized) {
      final cachedLeads = cacheManager.getLeads();

      if (cachedLeads.isNotEmpty) {
        // Apply filter to cached data
        var filteredLeads = _filterLeads(cachedLeads, filter);

        // Apply pagination to cached data
        final startIndex = (page - 1) * limit;
        if (startIndex < filteredLeads.length) {
          final endIndex = (startIndex + limit).clamp(0, filteredLeads.length);
          filteredLeads = filteredLeads.sublist(startIndex, endIndex);
        } else {
          filteredLeads = [];
        }

        // Check if cache is stale and refresh in background
        if (cacheManager.isLeadsCacheStale()) {
          _refreshLeadsInBackground();
        }

        if (kDebugMode) {
          print('LeadRepository: Returning ${filteredLeads.length} leads from cache (instant)');
        }

        return Right(filteredLeads);
      }
    }

    // 2. No cache available - fetch from network
    return _fetchLeadsFromNetwork(page: page, limit: limit, filter: filter);
  }

  /// Fetch leads from network and update cache
  Future<Either<Failure, List<Lead>>> _fetchLeadsFromNetwork({
    required int page,
    int limit = 20,
    LeadFilter? filter,
  }) async {
    final cacheKey = '${CacheKeys.leads}_${page}_${filter?.hashCode ?? 0}';

    // Check network
    if (!await networkInfo.isConnected) {
      // Return empty list with network failure
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      final leads = await remoteDataSource.getLeads(
        page: page,
        limit: limit,
        filter: filter,
      );

      // Cache the leads for offline access (only first page without filter)
      if (page == 1 && filter == null && cacheManager.isInitialized) {
        // Fetch leads for cache - limit to 200 to avoid memory spike
        try {
          final allLeads = await remoteDataSource.getLeads(
            page: 1,
            limit: 200,
            filter: null,
          );
          await cacheManager.saveLeads(allLeads);
        } catch (e) {
          // Still cache what we have
          await cacheManager.saveLeads(leads);
        }
      }

      // Cache with timestamp for staleness checking
      await syncService.cacheDataWithTimestamp(
        cacheKey,
        leads.map((l) => LeadModel.fromEntity(l).toJson()).toList(),
      );

      return Right(leads);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.statusCode));
    } on AuthException catch (e) {
      return Left(AuthFailure(message: e.message, shouldLogout: e.shouldLogout));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  /// Refresh leads in background (non-blocking)
  void _refreshLeadsInBackground() {
    if (kDebugMode) {
      print('LeadRepository: Refreshing leads in background');
    }

    Future(() async {
      if (!await networkInfo.isConnected) return;

      try {
        // Limit background refresh to 200 leads to avoid memory spike
        final leads = await remoteDataSource.getLeads(
          page: 1,
          limit: 200,
          filter: null,
        );

        if (cacheManager.isInitialized) {
          await cacheManager.saveLeads(leads);
        }

        if (kDebugMode) {
          print('LeadRepository: Background refresh complete - ${leads.length} leads');
        }
      } catch (e) {
        if (kDebugMode) {
          print('LeadRepository: Background refresh failed: $e');
        }
      }
    });
  }

  /// Filter leads based on LeadFilter
  List<Lead> _filterLeads(List<Lead> leads, LeadFilter? filter) {
    if (filter == null) return leads;

    var filtered = leads.toList();

    // Handle excludeStatuses first (case-insensitive)
    if (filter.excludeStatuses != null && filter.excludeStatuses!.isNotEmpty) {
      final excludeUpper = filter.excludeStatuses!.map((s) => s.toUpperCase()).toSet();
      filtered = filtered.where((l) => !excludeUpper.contains(l.status.toUpperCase())).toList();
    }

    // Handle status filter (case-insensitive)
    if (filter.status != null) {
      final statusUpper = filter.status!.toUpperCase();
      filtered = filtered.where((l) => l.status.toUpperCase() == statusUpper).toList();
    }

    if (filter.priority != null) {
      filtered = filtered.where((l) => l.priority == filter.priority).toList();
    }

    if (filter.source != null) {
      filtered = filtered.where((l) => l.source == filter.source).toList();
    }

    if (filter.assignedTo != null) {
      filtered = filtered.where((l) => l.assignedTo == filter.assignedTo).toList();
    }

    if (filter.isFavorite == true) {
      filtered = filtered.where((l) => l.isFavorite).toList();
    }

    if (filter.search != null && filter.search!.isNotEmpty) {
      final query = filter.search!.toLowerCase();
      filtered = filtered.where((l) =>
          l.name.toLowerCase().contains(query) ||
          l.phone.contains(query) ||
          (l.email?.toLowerCase().contains(query) ?? false)).toList();
    }

    // Sort by updated_at desc (most recent first)
    filtered.sort((a, b) {
      final aTime = a.updatedAt ?? a.createdAt;
      final bTime = b.updatedAt ?? b.createdAt;
      return bTime.compareTo(aTime);
    });

    return filtered;
  }

  @override
  Future<Either<Failure, Lead>> getLeadById(int id, {bool forceNetwork = false}) async {
    // Skip cache if forceNetwork is true
    if (!forceNetwork) {
      // 1. Check cache first
      if (cacheManager.isInitialized) {
        final cachedLead = cacheManager.getLeadById(id);
        if (cachedLead != null) {
          if (kDebugMode) {
            print('LeadRepository: Returning lead $id from cache (instant)');
          }

          // Refresh in background
          _refreshLeadInBackground(id);

          return Right(cachedLead);
        }
      }
    } else {
      if (kDebugMode) {
        print('LeadRepository: Force network fetch for lead $id');
      }
    }

    // 2. Fetch from network
    final cacheKey = CacheKeys.leadDetail(id);

    return executeWithOfflineSupport<Lead>(
      remoteOperation: () async {
        final lead = await remoteDataSource.getLeadById(id);
        // Update cache
        if (cacheManager.isInitialized) {
          await cacheManager.saveLead(lead);
        }
        return lead;
      },
      cacheKey: cacheKey,
      fromCache: (json) => LeadModel.fromJson(json),
      toCache: (lead) => LeadModel.fromEntity(lead).toJson(),
    );
  }

  /// Refresh single lead in background
  void _refreshLeadInBackground(int id) {
    Future(() async {
      if (!await networkInfo.isConnected) return;

      try {
        final lead = await remoteDataSource.getLeadById(id);
        if (cacheManager.isInitialized) {
          await cacheManager.saveLead(lead);
        }
      } catch (e) {
        if (kDebugMode) {
          print('LeadRepository: Background refresh for lead $id failed: $e');
        }
      }
    });
  }

  @override
  Future<Either<Failure, Lead>> createLead(Lead lead) async {
    final isConnected = await networkInfo.isConnected;
    final leadModel = LeadModel.fromEntity(lead);

    if (isConnected) {
      try {
        final createdLead = await remoteDataSource.createLead(leadModel);

        // Update cache with new lead
        if (cacheManager.isInitialized) {
          await cacheManager.saveLead(createdLead);
        }

        // Invalidate leads cache to force refresh
        await syncService.clearCache(CacheKeys.leads);

        return Right(createdLead);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message, code: e.statusCode));
      } on AuthException catch (e) {
        return Left(AuthFailure(message: e.message, shouldLogout: e.shouldLogout));
      } catch (e) {
        return Left(UnknownFailure(message: e.toString()));
      }
    } else {
      // Queue for offline sync
      await queueCreateOperation(
        entityType: 'lead',
        data: leadModel.toJson(),
      );
      // Return the lead with a temporary ID
      return Right(lead);
    }
  }

  @override
  Future<Either<Failure, Lead>> updateLead(Lead lead) async {
    final isConnected = await networkInfo.isConnected;
    final leadModel = LeadModel.fromEntity(lead);

    if (isConnected) {
      try {
        final updatedLead = await remoteDataSource.updateLead(leadModel);

        // Update cache immediately
        if (cacheManager.isInitialized) {
          await cacheManager.saveLead(updatedLead);
        }

        await syncService.cacheDataWithTimestamp(
          CacheKeys.leadDetail(lead.id),
          LeadModel.fromEntity(updatedLead).toJson(),
        );
        return Right(updatedLead);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message, code: e.statusCode));
      } on AuthException catch (e) {
        return Left(AuthFailure(message: e.message, shouldLogout: e.shouldLogout));
      } catch (e) {
        return Left(UnknownFailure(message: e.toString()));
      }
    } else {
      // Queue for offline sync
      await queueUpdateOperation(
        entityType: 'lead',
        data: leadModel.toJson(),
      );

      // Update local cache immediately (optimistic update)
      if (cacheManager.isInitialized) {
        await cacheManager.saveLead(lead);
      }

      await syncService.cacheDataWithTimestamp(
        CacheKeys.leadDetail(lead.id),
        leadModel.toJson(),
      );
      return Right(lead);
    }
  }

  @override
  Future<Either<Failure, void>> deleteLead(int id) async {
    final isConnected = await networkInfo.isConnected;

    if (isConnected) {
      try {
        await remoteDataSource.deleteLead(id);

        // Remove from cache
        if (cacheManager.isInitialized) {
          await cacheManager.removeLead(id);
        }

        await syncService.clearCache(CacheKeys.leadDetail(id));
        return const Right(null);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message, code: e.statusCode));
      } on AuthException catch (e) {
        return Left(AuthFailure(message: e.message, shouldLogout: e.shouldLogout));
      } catch (e) {
        return Left(UnknownFailure(message: e.toString()));
      }
    } else {
      // Queue for offline sync
      await queueDeleteOperation(
        entityType: 'lead',
        data: {'id': id},
      );

      // Remove from cache immediately (optimistic update)
      if (cacheManager.isInitialized) {
        await cacheManager.removeLead(id);
      }

      await syncService.clearCache(CacheKeys.leadDetail(id));
      return const Right(null);
    }
  }

  @override
  Future<Either<Failure, Lead>> toggleFavorite(int id) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      final lead = await remoteDataSource.toggleFavorite(id);

      // Update cache
      if (cacheManager.isInitialized) {
        await cacheManager.saveLead(lead);
      }

      return Right(lead);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.statusCode));
    } on AuthException catch (e) {
      return Left(AuthFailure(message: e.message, shouldLogout: e.shouldLogout));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Lead>> assignLead({
    required int leadId,
    required int userId,
  }) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      final lead = await remoteDataSource.assignLead(
        leadId: leadId,
        userId: userId,
      );

      // Update cache
      if (cacheManager.isInitialized) {
        await cacheManager.saveLead(lead);
      }

      return Right(lead);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.statusCode));
    } on AuthException catch (e) {
      return Left(AuthFailure(message: e.message, shouldLogout: e.shouldLogout));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> bulkAssignLeads({
    required List<int> leadIds,
    required int userId,
  }) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      await remoteDataSource.bulkAssignLeads(
        leadIds: leadIds,
        userId: userId,
      );

      // Trigger background refresh to update cache
      _refreshLeadsInBackground();

      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.statusCode));
    } on AuthException catch (e) {
      return Left(AuthFailure(message: e.message, shouldLogout: e.shouldLogout));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Lead>> updateStatus({
    required int id,
    required String status,
  }) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      final lead = await remoteDataSource.updateStatus(id: id, status: status);

      // Update cache
      if (cacheManager.isInitialized) {
        await cacheManager.saveLead(lead);
      }

      return Right(lead);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.statusCode));
    } on AuthException catch (e) {
      return Left(AuthFailure(message: e.message, shouldLogout: e.shouldLogout));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<String>>> getSources() async {
    // Check cache first
    if (cacheManager.isInitialized) {
      final cachedSources = cacheManager.getLeadSources();
      if (cachedSources.isNotEmpty) {
        return Right(cachedSources);
      }
    }

    if (!await networkInfo.isConnected) {
      return Right(LeadSource.values);
    }

    try {
      final sources = await remoteDataSource.getSources();
      final result = sources.isNotEmpty ? sources : LeadSource.values;

      // Cache sources
      if (cacheManager.isInitialized) {
        await cacheManager.saveLeadSources(result);
      }

      return Right(result);
    } on ServerException {
      return Right(LeadSource.values);
    } catch (e) {
      return Right(LeadSource.values);
    }
  }

  @override
  Future<Either<Failure, List<String>>> getStatuses() async {
    // Check cache first
    if (cacheManager.isInitialized) {
      final cachedStatuses = cacheManager.getLeadStatuses();
      if (cachedStatuses.isNotEmpty) {
        return Right(cachedStatuses);
      }
    }

    final statuses = LeadStatus.values;

    // Cache statuses
    if (cacheManager.isInitialized) {
      await cacheManager.saveLeadStatuses(statuses);
    }

    return Right(statuses);
  }

  @override
  Future<Either<Failure, List<Lead>>> searchLeads(String query) async {
    // 1. Search in cache first (instant results)
    if (cacheManager.isInitialized) {
      final cachedLeads = cacheManager.getLeads();
      if (cachedLeads.isNotEmpty) {
        final filteredLeads = _filterLeads(
          cachedLeads,
          LeadFilter(search: query),
        );

        if (filteredLeads.isNotEmpty) {
          if (kDebugMode) {
            print('LeadRepository: Returning ${filteredLeads.length} search results from cache');
          }
          return Right(filteredLeads);
        }
      }
    }

    // 2. Search on server
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      final leads = await remoteDataSource.searchLeads(query);
      return Right(leads);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.statusCode));
    } on AuthException catch (e) {
      return Left(AuthFailure(message: e.message, shouldLogout: e.shouldLogout));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Lead>>> getFavorites() async {
    // Use cache-first approach with filter
    return await getLeads(
      page: 1,
      limit: 100,
      filter: const LeadFilter(isFavorite: true),
    );
  }
}
