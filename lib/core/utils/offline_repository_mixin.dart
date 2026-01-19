import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:uuid/uuid.dart';

import '../../services/sync_service.dart';
import '../error/failures.dart';
import '../network/network_info.dart';

/// Mixin providing offline support for repositories
mixin OfflineRepositoryMixin {
  NetworkInfo get networkInfo;
  SyncService get syncService;

  /// Generate a unique ID for sync operations
  String generateSyncId() => const Uuid().v4();

  /// Execute an operation with offline support
  ///
  /// If online, executes the remote operation.
  /// If offline, queues the operation and returns cached data if available.
  Future<Either<Failure, T>> executeWithOfflineSupport<T>({
    required Future<T> Function() remoteOperation,
    required String cacheKey,
    T Function(Map<String, dynamic>)? fromCache,
    Map<String, dynamic> Function(T)? toCache,
    SyncOperation? syncOperation,
    Duration cacheMaxAge = const Duration(hours: 1),
  }) async {
    final isConnected = await networkInfo.isConnected;

    if (isConnected) {
      try {
        final result = await remoteOperation();

        // Cache the result
        if (toCache != null) {
          await syncService.cacheDataWithTimestamp(cacheKey, toCache(result));
        }

        return Right(result);
      } catch (e) {
        // If remote fails, try to return cached data
        return _getCachedOrFail(cacheKey, fromCache, e);
      }
    } else {
      // Offline - queue operation if provided
      if (syncOperation != null) {
        await syncService.queueOperation(syncOperation);
      }

      // Return cached data
      return _getCachedOrFail(cacheKey, fromCache, null);
    }
  }

  /// Get cached data or return failure
  Either<Failure, T> _getCachedOrFail<T>(
    String cacheKey,
    T Function(Map<String, dynamic>)? fromCache,
    dynamic error,
  ) {
    if (fromCache != null) {
      final cached = syncService.getCachedData<Map<String, dynamic>>(cacheKey);
      if (cached != null) {
        try {
          return Right(fromCache(cached));
        } catch (_) {}
      }
    }

    // Return appropriate failure
    if (error != null) {
      return Left(ServerFailure(message: error.toString()));
    }
    return const Left(NetworkFailure(message: 'No internet connection and no cached data available'));
  }

  /// Execute a list fetch with offline support
  Future<Either<Failure, List<T>>> fetchListWithOfflineSupport<T>({
    required Future<List<T>> Function() remoteOperation,
    required String cacheKey,
    required T Function(Map<String, dynamic>) fromJson,
    required Map<String, dynamic> Function(T) toJson,
    Duration cacheMaxAge = const Duration(hours: 1),
  }) async {
    final isConnected = await networkInfo.isConnected;

    if (isConnected) {
      try {
        final result = await remoteOperation();

        // Cache the result
        final cacheData = result.map((e) => toJson(e)).toList();
        await syncService.cacheDataWithTimestamp(cacheKey, cacheData);

        return Right(result);
      } catch (e) {
        // If remote fails, try to return cached data
        return _getCachedListOrFail(cacheKey, fromJson, e);
      }
    } else {
      // Return cached data
      return _getCachedListOrFail(cacheKey, fromJson, null);
    }
  }

  /// Get cached list data or return failure
  Either<Failure, List<T>> _getCachedListOrFail<T>(
    String cacheKey,
    T Function(Map<String, dynamic>) fromJson,
    dynamic error,
  ) {
    final cached = syncService.getCachedData<List<dynamic>>(cacheKey);
    if (cached != null) {
      try {
        final items = cached
            .map((e) => fromJson(e as Map<String, dynamic>))
            .toList();
        return Right(items);
      } catch (_) {}
    }

    // Return appropriate failure
    if (error != null) {
      return Left(ServerFailure(message: error.toString()));
    }
    return const Left(NetworkFailure(message: 'No internet connection and no cached data available'));
  }

  /// Queue a create operation for offline sync
  Future<void> queueCreateOperation({
    required String entityType,
    required Map<String, dynamic> data,
  }) async {
    final operation = SyncOperation(
      id: generateSyncId(),
      entityType: entityType,
      operationType: SyncOperationType.create,
      data: data,
      createdAt: DateTime.now(),
    );
    await syncService.queueOperation(operation);
  }

  /// Queue an update operation for offline sync
  Future<void> queueUpdateOperation({
    required String entityType,
    required Map<String, dynamic> data,
  }) async {
    final operation = SyncOperation(
      id: generateSyncId(),
      entityType: entityType,
      operationType: SyncOperationType.update,
      data: data,
      createdAt: DateTime.now(),
    );
    await syncService.queueOperation(operation);
  }

  /// Queue a delete operation for offline sync
  Future<void> queueDeleteOperation({
    required String entityType,
    required Map<String, dynamic> data,
  }) async {
    final operation = SyncOperation(
      id: generateSyncId(),
      entityType: entityType,
      operationType: SyncOperationType.delete,
      data: data,
      createdAt: DateTime.now(),
    );
    await syncService.queueOperation(operation);
  }
}
