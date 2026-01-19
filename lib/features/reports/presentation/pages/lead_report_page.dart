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

class LeadReportPage extends StatefulWidget {
  const LeadReportPage({super.key});

  @override
  State<LeadReportPage> createState() => _LeadReportPageState();
}

class _LeadReportPageState extends State<LeadReportPage> {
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
    context.read<ReportBloc>().add(LoadLeadReport(_filter));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lead Report'),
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

                if (state is LeadReportLoaded) {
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

  Widget _buildReportContent(LeadReport report) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildSummaryCards(report),
        const SizedBox(height: 24),
        _buildConversionRateCard(report),
        const SizedBox(height: 24),
        _buildLeadsBySourceChart(report),
        const SizedBox(height: 24),
        _buildLeadsByStatusChart(report),
        const SizedBox(height: 24),
        _buildTrendChart(report),
      ],
    );
  }

  Widget _buildSummaryCards(LeadReport report) {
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
          title: 'New Leads',
          value: report.newLeads.toString(),
          icon: Icons.person_add,
          color: AppColors.info,
        ),
        StatCard(
          title: 'Converted',
          value: report.convertedLeads.toString(),
          icon: Icons.check_circle,
          color: AppColors.success,
        ),
        StatCard(
          title: 'Lost',
          value: report.lostLeads.toString(),
          icon: Icons.cancel,
          color: AppColors.error,
        ),
      ],
    );
  }

  Widget _buildConversionRateCard(LeadReport report) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Conversion Rate',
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
                        '${report.conversionRate.toStringAsFixed(1)}%',
                        style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppColors.success,
                            ),
                      ),
                      Text(
                        'of leads converted',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.grey[600],
                            ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  width: 100,
                  height: 100,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CircularProgressIndicator(
                        value: report.conversionRate / 100,
                        strokeWidth: 8,
                        backgroundColor: Colors.grey[200],
                        valueColor:
                            const AlwaysStoppedAnimation<Color>(AppColors.success),
                      ),
                      Text(
                        '${report.conversionRate.toStringAsFixed(0)}%',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLeadsBySourceChart(LeadReport report) {
    if (report.leadsBySource.isEmpty) {
      return const SizedBox.shrink();
    }

    final colors = [
      AppColors.primary,
      AppColors.success,
      AppColors.warning,
      AppColors.info,
      AppColors.error,
      Colors.purple,
      Colors.teal,
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Leads by Source',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: PieChart(
                PieChartData(
                  sectionsSpace: 2,
                  centerSpaceRadius: 40,
                  sections: report.leadsBySource.entries.toList().asMap().entries.map((entry) {
                    final index = entry.key;
                    final source = entry.value;
                    return PieChartSectionData(
                      color: colors[index % colors.length],
                      value: source.value.toDouble(),
                      title: '${source.value}',
                      radius: 50,
                      titleStyle: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 16,
              runSpacing: 8,
              children: report.leadsBySource.entries.toList().asMap().entries.map((entry) {
                final index = entry.key;
                final source = entry.value;
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: colors[index % colors.length],
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(source.key, style: const TextStyle(fontSize: 12)),
                  ],
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLeadsByStatusChart(LeadReport report) {
    if (report.leadsByStatus.isEmpty) {
      return const SizedBox.shrink();
    }

    final maxValue = report.leadsByStatus.values.reduce((a, b) => a > b ? a : b);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Leads by Status',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            ...report.leadsByStatus.entries.map((entry) {
              final percentage = maxValue > 0 ? entry.value / maxValue : 0.0;
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(entry.key),
                        Text(
                          '${entry.value}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    LinearProgressIndicator(
                      value: percentage,
                      backgroundColor: Colors.grey[200],
                      valueColor:
                          const AlwaysStoppedAnimation<Color>(AppColors.primary),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildTrendChart(LeadReport report) {
    if (report.trends.isEmpty) {
      return const SizedBox.shrink();
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Lead Trend',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: 10,
                  ),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 40,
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
                  lineBarsData: [
                    LineChartBarData(
                      spots: report.trends.asMap().entries.map((entry) {
                        return FlSpot(
                          entry.key.toDouble(),
                          entry.value.count.toDouble(),
                        );
                      }).toList(),
                      isCurved: true,
                      color: AppColors.primary,
                      barWidth: 2,
                      isStrokeCapRound: true,
                      dotData: const FlDotData(show: false),
                      belowBarData: BarAreaData(
                        show: true,
                        color: AppColors.primary.withValues(alpha: 0.1),
                      ),
                    ),
                    LineChartBarData(
                      spots: report.trends.asMap().entries.map((entry) {
                        return FlSpot(
                          entry.key.toDouble(),
                          entry.value.converted.toDouble(),
                        );
                      }).toList(),
                      isCurved: true,
                      color: AppColors.success,
                      barWidth: 2,
                      isStrokeCapRound: true,
                      dotData: const FlDotData(show: false),
                      belowBarData: BarAreaData(
                        show: true,
                        color: AppColors.success.withValues(alpha: 0.1),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildLegendItem('Total Leads', AppColors.primary),
                const SizedBox(width: 24),
                _buildLegendItem('Converted', AppColors.success),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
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
                      ExportLeadReportEvent(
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
                      ExportLeadReportEvent(
                        filter: _filter,
                        format: ExportFormat.excel,
                      ),
                    );
              },
            ),
            ListTile(
              leading: const Icon(Icons.file_download, color: AppColors.info),
              title: const Text('Export as CSV'),
              onTap: () {
                Navigator.pop(context);
                context.read<ReportBloc>().add(
                      ExportLeadReportEvent(
                        filter: _filter,
                        format: ExportFormat.csv,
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
