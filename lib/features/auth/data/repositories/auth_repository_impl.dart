import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../../../injection_container.dart';
import '../../../../services/hive_cache_manager.dart';
import '../../../../services/lead_cache_service.dart';
import '../../../../services/notification_service.dart';
import '../../../../services/secure_storage_service.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_datasource.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/user_model.dart';

/// Implementation of AuthRepository
class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final AuthLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, User>> login({
    required String email,
    required String password,
    bool rememberMe = false,
  }) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      final response = await remoteDataSource.login(
        email: email,
        password: password,
      );

      if (response.token != null) {
        await localDataSource.saveToken(response.token!);
      }

      if (response.user != null) {
        // Check if this is a first login for this user (clear cache if different user)
        await _clearCacheIfNewUser(response.user!.id.toString());

        await localDataSource.cacheUser(response.user!);

        // Handle remember me
        if (rememberMe) {
          await localDataSource.setRememberMe(true);
          await localDataSource.saveEmail(email);
        } else {
          await localDataSource.setRememberMe(false);
          await localDataSource.clearSavedEmail();
        }

        // Associate user with OneSignal for push notifications
        try {
          if (sl.isRegistered<NotificationService>()) {
            final notificationService = sl<NotificationService>();
            await notificationService.setExternalUserId(response.user!.id.toString());
          }
        } catch (e) {
          // Don't fail login if notification setup fails
        }

        return Right(response.user!.toEntity());
      }

      return const Left(AuthFailure(message: 'Login failed: No user data'));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.statusCode));
    } on AuthException catch (e) {
      return Left(AuthFailure(message: e.message, shouldLogout: e.shouldLogout));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(message: e.message));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    try {
      // Remove OneSignal external user ID to stop receiving push notifications
      try {
        if (sl.isRegistered<NotificationService>()) {
          final notificationService = sl<NotificationService>();
          await notificationService.removeExternalUserId();
        }
      } catch (e) {
        // Don't fail logout if notification cleanup fails
      }

      // Try to logout from server (non-blocking)
      if (await networkInfo.isConnected) {
        await remoteDataSource.logout();
      }

      // Always clear local data
      await localDataSource.clearToken();
      await localDataSource.clearCachedUser();

      return const Right(null);
    } catch (e) {
      // Even if remote logout fails, clear local data
      await localDataSource.clearToken();
      await localDataSource.clearCachedUser();
      return const Right(null);
    }
  }

  @override
  Future<Either<Failure, User>> getCurrentUser() async {
    // First check if we have a token
    if (!await localDataSource.isLoggedIn()) {
      return const Left(AuthFailure(
        message: 'Not logged in',
        shouldLogout: true,
      ));
    }

    // Try to get from network
    if (await networkInfo.isConnected) {
      try {
        final user = await remoteDataSource.getCurrentUser();
        await localDataSource.cacheUser(user);
        return Right(user.toEntity());
      } on AuthException catch (e) {
        // Token expired or invalid
        await localDataSource.clearToken();
        await localDataSource.clearCachedUser();
        return Left(AuthFailure(message: e.message, shouldLogout: true));
      } on ServerException catch (e) {
        // Server error - try cache
        final cachedUser = await localDataSource.getCachedUser();
        if (cachedUser != null) {
          return Right(cachedUser.toEntity());
        }
        return Left(ServerFailure(message: e.message, code: e.statusCode));
      } catch (e) {
        // Other error - try cache
        final cachedUser = await localDataSource.getCachedUser();
        if (cachedUser != null) {
          return Right(cachedUser.toEntity());
        }
        return Left(UnknownFailure(message: e.toString()));
      }
    } else {
      // Offline - use cache
      final cachedUser = await localDataSource.getCachedUser();
      if (cachedUser != null) {
        return Right(cachedUser.toEntity());
      }
      return const Left(NetworkFailure(message: 'No internet and no cached data'));
    }
  }

  @override
  Future<bool> isLoggedIn() async {
    return await localDataSource.isLoggedIn();
  }

  @override
  Future<Either<Failure, void>> forgotPassword({required String email}) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      await remoteDataSource.forgotPassword(email: email);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.statusCode));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> resetPassword({
    required String token,
    required String newPassword,
  }) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      await remoteDataSource.resetPassword(
        token: token,
        newPassword: newPassword,
      );
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.statusCode));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, User>> updateProfile({
    String? name,
    String? phone,
    String? avatar,
  }) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      final user = await remoteDataSource.updateProfile(
        name: name,
        phone: phone,
        avatar: avatar,
      );
      await localDataSource.cacheUser(user);
      return Right(user.toEntity());
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.statusCode));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      await remoteDataSource.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.statusCode));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<User?> getCachedUser() async {
    final cached = await localDataSource.getCachedUser();
    return cached?.toEntity();
  }

  @override
  Future<void> clearCachedUser() async {
    await localDataSource.clearCachedUser();
  }

  @override
  Future<Either<Failure, StartupResponseModel>> getStartupData() async {
    // First check if we have a token
    if (!await localDataSource.isLoggedIn()) {
      return const Left(AuthFailure(
        message: 'Not logged in',
        shouldLogout: true,
      ));
    }

    // Must be online for startup data
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }

    try {
      final startupData = await remoteDataSource.getStartupData();
      // Cache the user data
      await localDataSource.cacheUser(startupData.user);
      return Right(startupData);
    } on AuthException catch (e) {
      // Token expired or invalid
      await localDataSource.clearToken();
      await localDataSource.clearCachedUser();
      return Left(AuthFailure(message: e.message, shouldLogout: true));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message, code: e.statusCode));
    } catch (e) {
      return Left(UnknownFailure(message: e.toString()));
    }
  }

  /// Clears all caches if this is the first login for this user
  /// or if a different user is logging in.
  /// This ensures fresh data on first login and prevents data leakage between users.
  Future<void> _clearCacheIfNewUser(String currentUserId) async {
    try {
      final secureStorage = sl<SecureStorageService>();
      final lastLoggedInUserId = await secureStorage.storage.read(
        key: StorageKeys.lastLoggedInUserId,
      );

      // Check if this is a new user or first login
      if (lastLoggedInUserId == null || lastLoggedInUserId != currentUserId) {
        if (kDebugMode) {
          print('First login for user $currentUserId (previous: $lastLoggedInUserId). Clearing caches...');
        }

        // Clear HiveCacheManager (Hive database)
        if (sl.isRegistered<HiveCacheManager>()) {
          try {
            final hiveCacheManager = sl<HiveCacheManager>();
            await hiveCacheManager.clearAll();
            if (kDebugMode) {
              print('HiveCacheManager cleared successfully');
            }
          } catch (e) {
            if (kDebugMode) {
              print('Failed to clear HiveCacheManager: $e');
            }
          }
        }

        // Clear LeadCacheService (SharedPreferences-based)
        if (sl.isRegistered<LeadCacheService>()) {
          try {
            final leadCacheService = sl<LeadCacheService>();
            await leadCacheService.clearAllLeadCaches();
            if (kDebugMode) {
              print('LeadCacheService cleared successfully');
            }
          } catch (e) {
            if (kDebugMode) {
              print('Failed to clear LeadCacheService: $e');
            }
          }
        }

        // Store the current user ID as the last logged-in user
        await secureStorage.storage.write(
          key: StorageKeys.lastLoggedInUserId,
          value: currentUserId,
        );

        if (kDebugMode) {
          print('Caches cleared and last logged-in user updated to $currentUserId');
        }
      } else {
        if (kDebugMode) {
          print('Same user $currentUserId logging in again. Keeping existing caches.');
        }
      }
    } catch (e) {
      // Don't fail login if cache clearing fails
      if (kDebugMode) {
        print('Error during cache clearing check: $e');
      }
    }
  }
}
