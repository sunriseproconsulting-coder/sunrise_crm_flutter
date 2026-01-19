import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_colors.dart';
import '../../domain/entities/report.dart';
import '../bloc/report_bloc.dart';
import '../bloc/report_event.dart';
import '../bloc/report_state.dart';
import '../widgets/date_range_picker.dart';
import '../widgets/stat_card.dart';

class AttendanceReportPage extends StatefulWidget {
  const AttendanceReportPage({super.key});

  @override
  State<AttendanceReportPage> createState() => _AttendanceReportPageState();
}

class _AttendanceReportPageState extends State<AttendanceReportPage> {
  late ReportFilter _filter;
  String _selectedPeriod = 'month';

  @override
  void initState() {
    super.initState();
    final range = QuickDateFilter.getDateRangeForPeriod(_selectedPeriod);
    _filter = ReportFilter(startDate: range.start, endDate: range.end);
    _loadReport();
  }

  void _loadReport() {
    context.read<ReportBloc>().add(LoadAttendanceReport(_filter));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Attendance Report'),
        actions: [
          IconButton(
            icon: const Icon(Icons.download),
            onPressed: () => _showExportOptions(),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildFilters(),
          Expanded(
            child: BlocBuilder<ReportBloc, ReportState>(
              builder: (context, state) {
                if (state is ReportLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (state is ReportError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(state.message),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _loadReport,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  );
                }

                if (state is AttendanceReportLoaded) {
                  return _buildReportContent(state.report);
                }

                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          QuickDateFilter(
            selectedPeriod: _selectedPeriod,
            onPeriodChanged: (period) {
              setState(() {
                _selectedPeriod = period;
                if (period != 'custom') {
                  final range = QuickDateFilter.getDateRangeForPeriod(period);
                  _filter = _filter.copyWith(
                    startDate: range.start,
                    endDate: range.end,
                  );
                  _loadReport();
                }
              });
            },
          ),
          if (_selectedPeriod == 'custom') ...[
            const SizedBox(height: 12),
            DateRangePicker(
              startDate: _filter.startDate,
              endDate: _filter.endDate,
              onDateRangeChanged: (range) {
                setState(() {
                  _filter = _filter.copyWith(
                    startDate: range.start,
                    endDate: range.end,
                  );
                });
                _loadReport();
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildReportContent(AttendanceReport report) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildAttendanceOverview(report),
        const SizedBox(height: 16),
        _buildSummaryCards(report),
        const SizedBox(height: 24),
        _buildWorkHoursCard(report),
        const SizedBox(height: 24),
        _buildAttendanceBreakdown(report),
        const SizedBox(height: 24),
        _buildDailyAttendanceList(report),
      ],
    );
  }

  Widget _buildAttendanceOverview(AttendanceReport report) {
    final color = report.attendancePercentage >= 90
        ? AppColors.success
        : report.attendancePercentage >= 75
            ? AppColors.warning
            : AppColors.error;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 80,
                  height: 80,
                  child: CircularProgressIndicator(
                    value: report.attendancePercentage / 100,
                    strokeWidth: 8,
                    backgroundColor: Colors.grey[200],
                    valueColor: AlwaysStoppedAnimation<Color>(color),
                  ),
                ),
                Text(
                  '${report.attendancePercentage.toStringAsFixed(0)}%',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 24),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    report.userName,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Attendance Rate',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${report.presentDays} of ${report.totalDays} days present',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCards(AttendanceReport report) {
    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      childAspectRatio: 1,
      children: [
        MiniStatCard(
          label: 'Present',
          value: report.presentDays.toString(),
          color: AppColors.success,
        ),
        MiniStatCard(
          label: 'Absent',
          value: report.absentDays.toString(),
          color: AppColors.error,
        ),
        MiniStatCard(
          label: 'Late',
          value: report.lateDays.toString(),
          color: AppColors.warning,
        ),
        MiniStatCard(
          label: 'Half Days',
          value: report.halfDays.toString(),
          color: AppColors.info,
        ),
        MiniStatCard(
          label: 'On Leave',
          value: report.leaveDays.toString(),
          color: Colors.purple,
        ),
        MiniStatCard(
          label: 'Total Days',
          value: report.totalDays.toString(),
          color: AppColors.primary,
        ),
      ],
    );
  }

  Widget _buildWorkHoursCard(AttendanceReport report) {
    String formatDuration(Duration duration) {
      final hours = duration.inHours;
      final minutes = duration.inMinutes % 60;
      return '${hours}h ${minutes}m';
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Work Hours',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildWorkHoursStat(
                    'Total Hours',
                    formatDuration(report.totalWorkHours),
                    Icons.access_time,
                    AppColors.primary,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildWorkHoursStat(
                    'Avg per Day',
                    formatDuration(report.avgWorkHours),
                    Icons.timer,
                    AppColors.info,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWorkHoursStat(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAttendanceBreakdown(AttendanceReport report) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Attendance Breakdown',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            _buildBreakdownRow('Present', report.presentDays, report.totalDays,
                AppColors.success),
            const SizedBox(height: 8),
            _buildBreakdownRow(
                'Absent', report.absentDays, report.totalDays, AppColors.error),
            const SizedBox(height: 8),
            _buildBreakdownRow(
                'Late', report.lateDays, report.totalDays, AppColors.warning),
            const SizedBox(height: 8),
            _buildBreakdownRow(
                'Half Day', report.halfDays, report.totalDays, AppColors.info),
            const SizedBox(height: 8),
            _buildBreakdownRow(
                'Leave', report.leaveDays, report.totalDays, Colors.purple),
          ],
        ),
      ),
    );
  }

  Widget _buildBreakdownRow(String label, int value, int total, Color color) {
    final percentage = total > 0 ? value / total : 0.0;

    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 80,
          child: Text(label),
        ),
        Expanded(
          child: LinearProgressIndicator(
            value: percentage,
            backgroundColor: Colors.grey[200],
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 40,
          child: Text(
            '$value',
            textAlign: TextAlign.right,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }

  Widget _buildDailyAttendanceList(AttendanceReport report) {
    if (report.dailyAttendance.isEmpty) {
      return const SizedBox.shrink();
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Daily Records',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            ...report.dailyAttendance.take(10).map((day) => _buildDayRow(day)),
            if (report.dailyAttendance.length > 10)
              TextButton(
                onPressed: () => _showAllDailyRecords(report.dailyAttendance),
                child: const Text('View All Records'),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDayRow(DailyAttendance day) {
    final dateFormat = DateFormat('EEE, MMM dd');
    final timeFormat = DateFormat('hh:mm a');
    final color = _getStatusColor(day.status);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 40,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  dateFormat.format(day.date),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                if (day.checkIn != null || day.checkOut != null)
                  Text(
                    '${day.checkIn != null ? timeFormat.format(day.checkIn!) : '--'} - ${day.checkOut != null ? timeFormat.format(day.checkOut!) : '--'}',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              day.status.toUpperCase(),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'present':
        return AppColors.success;
      case 'absent':
        return AppColors.error;
      case 'late':
        return AppColors.warning;
      case 'half_day':
        return AppColors.info;
      case 'leave':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  void _showAllDailyRecords(List<DailyAttendance> records) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        minChildSize: 0.5,
        builder: (context, scrollController) => Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'All Records',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  itemCount: records.length,
                  itemBuilder: (context, index) => _buildDayRow(records[index]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showExportOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.picture_as_pdf, color: AppColors.error),
              title: const Text('Export as PDF'),
              onTap: () {
                Navigator.pop(context);
                context.read<ReportBloc>().add(
                      ExportAttendanceReportEvent(
                        filter: _filter,
                        format: ExportFormat.pdf,
                      ),
                    );
              },
            ),
            ListTile(
              leading: const Icon(Icons.table_chart, color: AppColors.success),
              title: const Text('Export as Excel'),
              onTap: () {
                Navigator.pop(context);
                context.read<ReportBloc>().add(
                      ExportAttendanceReportEvent(
                        filter: _filter,
                        format: ExportFormat.excel,
                      ),
                    );
              },
            ),
          ],
        ),
      ),
    );
  }
}
