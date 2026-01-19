import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

import '../../../../core/constants/app_colors.dart';
import '../../domain/entities/attendance.dart';
import '../bloc/attendance_bloc.dart';
import '../bloc/attendance_event.dart';
import '../bloc/attendance_state.dart';

class AttendancePage extends StatefulWidget {
  const AttendancePage({super.key});

  @override
  State<AttendancePage> createState() => _AttendancePageState();
}

class _AttendancePageState extends State<AttendancePage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isGettingLocation = false;
  Position? _currentPosition;
  String? _currentAddress;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    context.read<AttendanceBloc>().add(const LoadTodayAttendance());
  }

  @override
  void dispose() {
    _tabController.dispose();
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
        title: const Text('Attendance'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Today'),
            Tab(text: 'History'),
          ],
          onTap: (index) {
            if (index == 0) {
              context.read<AttendanceBloc>().add(const LoadTodayAttendance());
            } else {
              final now = DateTime.now();
              context.read<AttendanceBloc>().add(LoadAttendanceHistory(
                    month: now.month,
                    year: now.year,
                  ));
            }
          },
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildTodayTab(),
          _buildHistoryTab(),
        ],
      ),
    );
  }

  Widget _buildTodayTab() {
    return BlocConsumer<AttendanceBloc, AttendanceState>(
      buildWhen: (previous, current) =>
          current is AttendanceLoading ||
          current is TodayAttendanceLoaded ||
          current is AttendanceError,
      listenWhen: (previous, current) =>
          current is AttendanceError ||
          current is AttendanceOperationSuccess,
      listener: (context, state) {
        if (state is AttendanceError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.error,
            ),
          );
        } else if (state is AttendanceOperationSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.success,
            ),
          );
          context.read<AttendanceBloc>().add(const LoadTodayAttendance());
        }
      },
      builder: (context, state) {
        if (state is AttendanceLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        Attendance? todayAttendance;
        if (state is TodayAttendanceLoaded) {
          todayAttendance = state.attendance;
        }

        return RefreshIndicator(
          onRefresh: () async {
            context.read<AttendanceBloc>().add(const LoadTodayAttendance());
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDateCard(),
                const SizedBox(height: 20),
                _buildAttendanceCard(todayAttendance),
                const SizedBox(height: 20),
                _buildCheckInOutButtons(todayAttendance),
                if (todayAttendance != null) ...[
                  const SizedBox(height: 20),
                  _buildAttendanceDetails(todayAttendance),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDateCard() {
    final now = DateTime.now();
    final dayNames = ['Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'];
    final monthNames = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Text(
                    now.day.toString(),
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                  Text(
                    monthNames[now.month - 1],
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  dayNames[now.weekday % 7],
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                Text(
                  '${monthNames[now.month - 1]} ${now.year}',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Colors.grey[600],
                      ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAttendanceCard(Attendance? attendance) {
    final theme = Theme.of(context);
    final hasCheckedIn = attendance?.hasCheckedIn ?? false;
    final hasCheckedOut = attendance?.hasCheckedOut ?? false;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _buildTimeColumn(
                    'Check In',
                    attendance?.formattedCheckIn ?? '--:--',
                    hasCheckedIn ? AppColors.success : Colors.grey,
                    Icons.login,
                  ),
                ),
                Container(
                  width: 1,
                  height: 60,
                  color: Colors.grey[300],
                ),
                Expanded(
                  child: _buildTimeColumn(
                    'Check Out',
                    attendance?.formattedCheckOut ?? '--:--',
                    hasCheckedOut ? AppColors.error : Colors.grey,
                    Icons.logout,
                  ),
                ),
              ],
            ),
            if (attendance?.formattedWorkingHours != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.info.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.timer, color: AppColors.info),
                    const SizedBox(width: 8),
                    Text(
                      'Working Hours: ${attendance!.formattedWorkingHours}',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: AppColors.info,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTimeColumn(String label, String time, Color color, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: color, size: 32),
        const SizedBox(height: 8),
        Text(
          time,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildCheckInOutButtons(Attendance? attendance) {
    final hasCheckedIn = attendance?.hasCheckedIn ?? false;
    final hasCheckedOut = attendance?.hasCheckedOut ?? false;

    return BlocBuilder<AttendanceBloc, AttendanceState>(
      builder: (context, state) {
        final isLoading = state is AttendanceOperationInProgress || _isGettingLocation;

        if (hasCheckedIn && hasCheckedOut) {
          return Card(
            color: AppColors.success.withValues(alpha: 0.1),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.check_circle, color: AppColors.success, size: 28),
                  const SizedBox(width: 12),
                  Text(
                    'Attendance completed for today',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: AppColors.success,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ],
              ),
            ),
          );
        }

        return SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: isLoading ? null : () => _handleCheckInOut(hasCheckedIn),
            style: ElevatedButton.styleFrom(
              backgroundColor: hasCheckedIn ? AppColors.error : AppColors.success,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            icon: isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : Icon(hasCheckedIn ? Icons.logout : Icons.login),
            label: Text(
              isLoading
                  ? 'Getting location...'
                  : hasCheckedIn
                      ? 'Check Out'
                      : 'Check In',
              style: const TextStyle(fontSize: 18),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAttendanceDetails(Attendance attendance) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Today\'s Details',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            if (attendance.checkInAddress != null)
              _buildDetailRow(
                'Check-in Location',
                attendance.checkInAddress!,
                Icons.location_on,
              ),
            if (attendance.checkOutAddress != null)
              _buildDetailRow(
                'Check-out Location',
                attendance.checkOutAddress!,
                Icons.location_off,
              ),
            _buildDetailRow(
              'Status',
              attendance.displayStatus,
              Icons.info_outline,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Colors.grey[600]),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                  ),
                ),
                Text(
                  value,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryTab() {
    return BlocBuilder<AttendanceBloc, AttendanceState>(
      builder: (context, state) {
        if (state is AttendanceLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state is AttendanceHistoryLoaded) {
          if (state.history.isEmpty) {
            return const Center(
              child: Text('No attendance records for this month'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: state.history.length,
            addAutomaticKeepAlives: false,
            itemBuilder: (context, index) {
              final attendance = state.history[index];
              return _buildHistoryCard(attendance);
            },
          );
        }

        // Trigger history load if not loaded
        final now = DateTime.now();
        context.read<AttendanceBloc>().add(LoadAttendanceHistory(
              month: now.month,
              year: now.year,
            ));

        return const Center(child: CircularProgressIndicator());
      },
    );
  }

  Widget _buildHistoryCard(Attendance attendance) {
    final dayNames = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    final dayName = dayNames[attendance.date.weekday % 7];

    Color statusColor;
    switch (attendance.status) {
      case AttendanceStatus.present:
        statusColor = AppColors.success;
        break;
      case AttendanceStatus.absent:
        statusColor = AppColors.error;
        break;
      case AttendanceStatus.halfDay:
      case AttendanceStatus.late:
        statusColor = AppColors.warning;
        break;
      case AttendanceStatus.onLeave:
      case AttendanceStatus.weekOff:
      case AttendanceStatus.holiday:
        statusColor = AppColors.info;
        break;
      default:
        statusColor = Colors.grey;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              width: 50,
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  Text(
                    attendance.date.day.toString(),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: statusColor,
                    ),
                  ),
                  Text(
                    dayName,
                    style: TextStyle(
                      fontSize: 12,
                      color: statusColor,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          attendance.displayStatus,
                          style: TextStyle(
                            color: statusColor,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      if (attendance.formattedWorkingHours != null) ...[
                        const SizedBox(width: 8),
                        Text(
                          attendance.formattedWorkingHours!,
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.login, size: 14, color: Colors.grey[600]),
                      const SizedBox(width: 4),
                      Text(
                        attendance.formattedCheckIn ?? '--:--',
                        style: const TextStyle(fontSize: 13),
                      ),
                      const SizedBox(width: 16),
                      Icon(Icons.logout, size: 14, color: Colors.grey[600]),
                      const SizedBox(width: 4),
                      Text(
                        attendance.formattedCheckOut ?? '--:--',
                        style: const TextStyle(fontSize: 13),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleCheckInOut(bool isCheckOut) async {
    setState(() => _isGettingLocation = true);

    try {
      // Check location permission
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw Exception('Location permission denied');
        }
      }

      if (permission == LocationPermission.deniedForever) {
        throw Exception('Location permission permanently denied. Please enable in settings.');
      }

      // Get current position
      _currentPosition = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      // Try to get address
      try {
        final placemarks = await placemarkFromCoordinates(
          _currentPosition!.latitude,
          _currentPosition!.longitude,
        );
        if (placemarks.isNotEmpty) {
          final place = placemarks.first;
          _currentAddress = [
            place.street,
            place.subLocality,
            place.locality,
            place.postalCode,
          ].where((e) => e != null && e.isNotEmpty).join(', ');
        }
      } catch (_) {
        // Geocoding failed, continue without address
      }

      if (mounted) {
        if (isCheckOut) {
          context.read<AttendanceBloc>().add(CheckOutEvent(
                latitude: _currentPosition!.latitude,
                longitude: _currentPosition!.longitude,
                address: _currentAddress,
              ));
        } else {
          context.read<AttendanceBloc>().add(CheckInEvent(
                latitude: _currentPosition!.latitude,
                longitude: _currentPosition!.longitude,
                address: _currentAddress,
              ));
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isGettingLocation = false);
      }
    }
  }
}
