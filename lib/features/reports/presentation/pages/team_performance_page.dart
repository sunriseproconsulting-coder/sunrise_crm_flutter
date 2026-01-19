import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/cached_avatar.dart';
import '../../domain/entities/report.dart';
import '../bloc/report_bloc.dart';
import '../bloc/report_event.dart';
import '../bloc/report_state.dart';
import '../widgets/date_range_picker.dart';

class TeamPerformancePage extends StatefulWidget {
  const TeamPerformancePage({super.key});

  @override
  State<TeamPerformancePage> createState() => _TeamPerformancePageState();
}

class _TeamPerformancePageState extends State<TeamPerformancePage> {
  late ReportFilter _filter;
  String _selectedPeriod = 'month';
  String _sortBy = 'rank';

  @override
  void initState() {
    super.initState();
    final range = QuickDateFilter.getDateRangeForPeriod(_selectedPeriod);
    _filter = ReportFilter(startDate: range.start, endDate: range.end);
    _loadReport();
  }

  void _loadReport() {
    context.read<ReportBloc>().add(LoadTeamPerformance(_filter));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Team Performance'),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.sort),
            onSelected: (value) {
              setState(() => _sortBy = value);
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'rank', child: Text('Sort by Rank')),
              const PopupMenuItem(value: 'leads', child: Text('Sort by Leads')),
              const PopupMenuItem(
                  value: 'conversion', child: Text('Sort by Conversion')),
              const PopupMenuItem(
                  value: 'activities', child: Text('Sort by Activities')),
            ],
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

                if (state is TeamPerformanceLoaded) {
                  return _buildPerformanceList(state.performances);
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

  Widget _buildPerformanceList(List<TeamPerformance> performances) {
    final sorted = List<TeamPerformance>.from(performances);
    switch (_sortBy) {
      case 'leads':
        sorted.sort((a, b) => b.totalLeads.compareTo(a.totalLeads));
        break;
      case 'conversion':
        sorted.sort((a, b) => b.conversionRate.compareTo(a.conversionRate));
        break;
      case 'activities':
        sorted.sort((a, b) => b.activitiesLogged.compareTo(a.activitiesLogged));
        break;
      default:
        sorted.sort((a, b) => a.rank.compareTo(b.rank));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: sorted.length,
      itemBuilder: (context, index) {
        final performance = sorted[index];
        return _buildPerformanceCard(performance, index);
      },
    );
  }

  Widget _buildPerformanceCard(TeamPerformance performance, int index) {
    final rankColor = index == 0
        ? Colors.amber
        : index == 1
            ? Colors.grey[400]!
            : index == 2
                ? Colors.brown[400]!
                : Colors.grey;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: index < 3 ? rankColor.withValues(alpha: 0.2) : Colors.grey[100],
                shape: BoxShape.circle,
              ),
              child: Center(
                child: index < 3
                    ? Icon(Icons.emoji_events, color: rankColor, size: 20)
                    : Text(
                        '${index + 1}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
              ),
            ),
            const SizedBox(width: 12),
            CachedAvatar(
              imageUrl: performance.avatar,
              fallbackText: performance.userName,
              radius: 24,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    performance.userName,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      _buildMetricChip(
                        '${performance.totalLeads} Leads',
                        AppColors.primary,
                      ),
                      const SizedBox(width: 8),
                      _buildMetricChip(
                        '${performance.conversionRate.toStringAsFixed(0)}%',
                        AppColors.success,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${performance.convertedLeads}',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.success,
                      ),
                ),
                Text(
                  'Converted',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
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

  Widget _buildMetricChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}
