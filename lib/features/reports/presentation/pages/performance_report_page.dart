import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../../../core/constants/app_colors.dart';
import '../../domain/entities/report.dart';
import '../bloc/report_bloc.dart';
import '../bloc/report_event.dart';
import '../bloc/report_state.dart';
import '../widgets/date_range_picker.dart';
import '../widgets/stat_card.dart';

class PerformanceReportPage extends StatefulWidget {
  const PerformanceReportPage({super.key});

  @override
  State<PerformanceReportPage> createState() => _PerformanceReportPageState();
}

class _PerformanceReportPageState extends State<PerformanceReportPage> {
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
    context.read<ReportBloc>().add(LoadPerformanceReport(_filter));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Performance Report'),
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

                if (state is PerformanceReportLoaded) {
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

  Widget _buildReportContent(PerformanceReport report) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildUserHeader(report),
        const SizedBox(height: 16),
        _buildSummaryCards(report),
        const SizedBox(height: 24),
        _buildActivityScoreCard(report),
        const SizedBox(height: 24),
        _buildPerformanceBreakdown(report),
        const SizedBox(height: 24),
        _buildDailyPerformanceChart(report),
      ],
    );
  }

  Widget _buildUserHeader(PerformanceReport report) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: AppColors.primary.withValues(alpha: 0.1),
              child: Text(
                report.userName.isNotEmpty
                    ? report.userName.substring(0, 1).toUpperCase()
                    : 'U',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ),
            const SizedBox(width: 16),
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
                  Text(
                    'Performance Summary',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCards(PerformanceReport report) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.3,
      children: [
        StatCard(
          title: 'Total Leads',
          value: report.totalLeads.toString(),
          icon: Icons.people,
          color: AppColors.primary,
        ),
        StatCard(
          title: 'Converted',
          value: report.convertedLeads.toString(),
          icon: Icons.check_circle,
          color: AppColors.success,
        ),
        StatCard(
          title: 'Activities',
          value: report.activitiesLogged.toString(),
          icon: Icons.trending_up,
          color: AppColors.info,
        ),
        StatCard(
          title: 'Site Visits',
          value: report.siteVisits.toString(),
          icon: Icons.location_on,
          color: AppColors.warning,
        ),
      ],
    );
  }

  Widget _buildActivityScoreCard(PerformanceReport report) {
    final scoreColor = report.activityScore >= 80
        ? AppColors.success
        : report.activityScore >= 50
            ? AppColors.warning
            : AppColors.error;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Activity Score',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        report.activityScore.toStringAsFixed(0),
                        style: Theme.of(context).textTheme.displaySmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: scoreColor,
                            ),
                      ),
                      Text(
                        'out of 100',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.grey[600],
                            ),
                      ),
                      const SizedBox(height: 8),
                      _buildScoreIndicator(report.activityScore, scoreColor),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    _buildMetricRow('Conversion Rate',
                        '${report.conversionRate.toStringAsFixed(1)}%'),
                    const SizedBox(height: 8),
                    _buildMetricRow(
                        'Follow-ups Done', report.followUpsCompleted.toString()),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScoreIndicator(double score, Color color) {
    return Container(
      height: 8,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(4),
        color: Colors.grey[200],
      ),
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: score / 100,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            color: color,
          ),
        ),
      ),
    );
  }

  Widget _buildMetricRow(String label, String value) {
    return Row(
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey[600],
              ),
        ),
        const SizedBox(width: 8),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
      ],
    );
  }

  Widget _buildPerformanceBreakdown(PerformanceReport report) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Performance Breakdown',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            _buildProgressRow(
              'Lead Conversion',
              report.convertedLeads,
              report.totalLeads,
              AppColors.success,
            ),
            const SizedBox(height: 12),
            _buildProgressRow(
              'Follow-ups Completed',
              report.followUpsCompleted,
              report.activitiesLogged,
              AppColors.info,
            ),
            const SizedBox(height: 12),
            _buildProgressRow(
              'Site Visits',
              report.siteVisits,
              report.activitiesLogged,
              AppColors.warning,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressRow(String label, int value, int total, Color color) {
    final percentage = total > 0 ? value / total : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label),
            Text(
              '$value / $total',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 4),
        LinearProgressIndicator(
          value: percentage,
          backgroundColor: Colors.grey[200],
          valueColor: AlwaysStoppedAnimation<Color>(color),
        ),
      ],
    );
  }

  Widget _buildDailyPerformanceChart(PerformanceReport report) {
    if (report.dailyPerformance.isEmpty) {
      return const SizedBox.shrink();
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Daily Performance',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: report.dailyPerformance
                          .map((e) => e.activities.toDouble())
                          .reduce((a, b) => a > b ? a : b) *
                      1.2,
                  barTouchData: BarTouchData(enabled: true),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 30,
                      ),
                    ),
                    bottomTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  gridData: const FlGridData(show: false),
                  barGroups: report.dailyPerformance.asMap().entries.map((entry) {
                    return BarChartGroupData(
                      x: entry.key,
                      barRods: [
                        BarChartRodData(
                          toY: entry.value.activities.toDouble(),
                          color: AppColors.primary,
                          width: 16,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(4),
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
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
                      ExportPerformanceReportEvent(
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
                      ExportPerformanceReportEvent(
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
