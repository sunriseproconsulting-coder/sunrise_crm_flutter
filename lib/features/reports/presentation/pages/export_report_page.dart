import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/constants/app_colors.dart';
import '../../domain/entities/report.dart';
import '../bloc/report_bloc.dart';
import '../bloc/report_event.dart';
import '../bloc/report_state.dart';
import '../widgets/date_range_picker.dart';

class ExportReportPage extends StatefulWidget {
  final String? initialFormat;

  const ExportReportPage({super.key, this.initialFormat});

  @override
  State<ExportReportPage> createState() => _ExportReportPageState();
}

class _ExportReportPageState extends State<ExportReportPage> {
  late ReportFilter _filter;
  String _selectedPeriod = 'month';
  String _selectedReport = 'leads';
  ExportFormat _selectedFormat = ExportFormat.pdf;

  @override
  void initState() {
    super.initState();
    final range = QuickDateFilter.getDateRangeForPeriod(_selectedPeriod);
    _filter = ReportFilter(startDate: range.start, endDate: range.end);

    if (widget.initialFormat != null) {
      switch (widget.initialFormat) {
        case 'pdf':
          _selectedFormat = ExportFormat.pdf;
          break;
        case 'excel':
          _selectedFormat = ExportFormat.excel;
          break;
        case 'csv':
          _selectedFormat = ExportFormat.csv;
          break;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Export Report'),
      ),
      body: BlocConsumer<ReportBloc, ReportState>(
        listener: (context, state) {
          if (state is ReportExported) {
            _showExportSuccess(state.result);
          } else if (state is ReportError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
              ),
            );
          }
        },
        builder: (context, state) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildSectionHeader('Select Report Type'),
              const SizedBox(height: 12),
              _buildReportTypeSelector(),
              const SizedBox(height: 24),
              _buildSectionHeader('Date Range'),
              const SizedBox(height: 12),
              _buildDateFilters(),
              const SizedBox(height: 24),
              _buildSectionHeader('Export Format'),
              const SizedBox(height: 12),
              _buildFormatSelector(),
              const SizedBox(height: 32),
              _buildExportButton(state),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
    );
  }

  Widget _buildReportTypeSelector() {
    return Column(
      children: [
        _buildReportOption(
          'leads',
          'Lead Report',
          'Lead sources, status, conversion rates',
          Icons.leaderboard,
          AppColors.primary,
        ),
        const SizedBox(height: 8),
        _buildReportOption(
          'performance',
          'Performance Report',
          'Individual performance metrics',
          Icons.trending_up,
          AppColors.success,
        ),
        const SizedBox(height: 8),
        _buildReportOption(
          'attendance',
          'Attendance Report',
          'Attendance records and work hours',
          Icons.access_time,
          AppColors.info,
        ),
      ],
    );
  }

  Widget _buildReportOption(
    String value,
    String title,
    String subtitle,
    IconData icon,
    Color color,
  ) {
    final isSelected = _selectedReport == value;

    return Card(
      color: isSelected ? color.withValues(alpha: 0.1) : null,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isSelected ? color : Colors.grey[300]!,
          width: isSelected ? 2 : 1,
        ),
      ),
      child: InkWell(
        onTap: () => setState(() => _selectedReport = value),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey[600],
                          ),
                    ),
                  ],
                ),
              ),
              if (isSelected)
                Icon(Icons.check_circle, color: color)
              else
                Icon(Icons.radio_button_unchecked, color: Colors.grey[400]),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDateFilters() {
    return Card(
      child: Padding(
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
                  }
                });
              },
            ),
            if (_selectedPeriod == 'custom') ...[
              const SizedBox(height: 16),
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
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildFormatSelector() {
    return Row(
      children: [
        Expanded(
          child: _buildFormatOption(
            ExportFormat.pdf,
            'PDF',
            Icons.picture_as_pdf,
            AppColors.error,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildFormatOption(
            ExportFormat.excel,
            'Excel',
            Icons.table_chart,
            AppColors.success,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildFormatOption(
            ExportFormat.csv,
            'CSV',
            Icons.file_download,
            AppColors.info,
          ),
        ),
      ],
    );
  }

  Widget _buildFormatOption(
    ExportFormat format,
    String label,
    IconData icon,
    Color color,
  ) {
    final isSelected = _selectedFormat == format;

    return Card(
      color: isSelected ? color.withValues(alpha: 0.1) : null,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isSelected ? color : Colors.grey[300]!,
          width: isSelected ? 2 : 1,
        ),
      ),
      child: InkWell(
        onTap: () => setState(() => _selectedFormat = format),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Icon(icon, color: color, size: 32),
              const SizedBox(height: 8),
              Text(
                label,
                style: TextStyle(
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected ? color : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildExportButton(ReportState state) {
    final isExporting = state is ReportExporting;

    return ElevatedButton(
      onPressed: isExporting ? null : _exportReport,
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 16),
      ),
      child: isExporting
          ? const SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.download),
                const SizedBox(width: 8),
                Text('Export ${_selectedFormat.name.toUpperCase()}'),
              ],
            ),
    );
  }

  void _exportReport() {
    switch (_selectedReport) {
      case 'leads':
        context.read<ReportBloc>().add(
              ExportLeadReportEvent(filter: _filter, format: _selectedFormat),
            );
        break;
      case 'performance':
        context.read<ReportBloc>().add(
              ExportPerformanceReportEvent(
                  filter: _filter, format: _selectedFormat),
            );
        break;
      case 'attendance':
        context.read<ReportBloc>().add(
              ExportAttendanceReportEvent(
                  filter: _filter, format: _selectedFormat),
            );
        break;
    }
  }

  void _showExportSuccess(ExportResult result) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle,
                  color: AppColors.success,
                  size: 48,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Export Successful',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'Your ${result.format.name.toUpperCase()} report is ready',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[600],
                    ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        Share.shareXFiles([XFile(result.filePath)]);
                      },
                      icon: const Icon(Icons.share),
                      label: const Text('Share'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        // Open file - implementation depends on platform
                      },
                      icon: const Icon(Icons.open_in_new),
                      label: const Text('Open'),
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
