import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/constants/app_colors.dart';
import '../../domain/entities/activity.dart';
import '../bloc/activity_bloc.dart';
import '../bloc/activity_event.dart';

class LogActivitySheet extends StatefulWidget {
  final int leadId;
  final String leadName;

  const LogActivitySheet({
    super.key,
    required this.leadId,
    required this.leadName,
  });

  @override
  State<LogActivitySheet> createState() => _LogActivitySheetState();
}

class _LogActivitySheetState extends State<LogActivitySheet> {
  String _selectedType = ActivityType.call;
  String _selectedOutcome = CallOutcome.connected;
  final _notesController = TextEditingController();
  final _locationController = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();

  // For call timer
  bool _isCallTimerRunning = false;
  int _callDuration = 0;
  Timer? _timer;

  // For site visit photos
  List<File> _selectedPhotos = [];

  @override
  void dispose() {
    _notesController.dispose();
    _locationController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Log Activity',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            Text(
              'for ${widget.leadName}',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Activity Type',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            _buildActivityTypeSelector(),
            const SizedBox(height: 20),
            if (_selectedType == ActivityType.call) ...[
              _buildCallSection(theme),
              const SizedBox(height: 20),
            ],
            if (_selectedType == ActivityType.siteVisit ||
                _selectedType == ActivityType.meeting) ...[
              TextField(
                controller: _locationController,
                decoration: const InputDecoration(
                  labelText: 'Location',
                  prefixIcon: Icon(Icons.location_on),
                ),
              ),
              const SizedBox(height: 16),
              if (_selectedType == ActivityType.siteVisit) ...[
                _buildPhotoSection(theme),
                const SizedBox(height: 16),
              ],
            ],
            TextField(
              controller: _notesController,
              decoration: InputDecoration(
                labelText: _selectedType == ActivityType.note
                    ? 'Note *'
                    : 'Notes (optional)',
                alignLabelWithHint: true,
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _canSubmit() ? _submitActivity : null,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text(_getSubmitButtonText()),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityTypeSelector() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _buildTypeChip(ActivityType.call, Icons.phone, 'Call', AppColors.success),
        _buildTypeChip(ActivityType.whatsapp, Icons.chat, 'WhatsApp', const Color(0xFF25D366)),
        _buildTypeChip(ActivityType.sms, Icons.sms, 'SMS', AppColors.info),
        _buildTypeChip(ActivityType.email, Icons.email, 'Email', AppColors.primary),
        _buildTypeChip(ActivityType.siteVisit, Icons.location_on, 'Site Visit', AppColors.warning),
        _buildTypeChip(ActivityType.meeting, Icons.people, 'Meeting', AppColors.secondary),
        _buildTypeChip(ActivityType.note, Icons.note, 'Note', Colors.grey),
      ],
    );
  }

  Widget _buildTypeChip(String type, IconData icon, String label, Color color) {
    final isSelected = _selectedType == type;
    return InkWell(
      onTap: () {
        setState(() {
          _selectedType = type;
          if (type != ActivityType.call) {
            _stopTimer();
          }
        });
      },
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.2) : Colors.grey.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? color : Colors.transparent,
            width: 2,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: isSelected ? color : Colors.grey, size: 18),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? color : Colors.grey,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCallSection(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Call Timer
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _formatDuration(_callDuration),
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontFamily: 'monospace',
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 24),
              ElevatedButton.icon(
                onPressed: _toggleTimer,
                icon: Icon(_isCallTimerRunning ? Icons.stop : Icons.play_arrow),
                label: Text(_isCallTimerRunning ? 'Stop' : 'Start'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _isCallTimerRunning ? AppColors.error : AppColors.success,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // Call Outcome
        Text(
          'Call Outcome',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: CallOutcome.values.map((outcome) {
            final isSelected = _selectedOutcome == outcome;
            return ChoiceChip(
              label: Text(outcome.replaceAll('_', ' ').toUpperCase()),
              selected: isSelected,
              onSelected: (selected) {
                if (selected) {
                  setState(() => _selectedOutcome = outcome);
                }
              },
              selectedColor: _getOutcomeColor(outcome).withValues(alpha: 0.2),
              labelStyle: TextStyle(
                color: isSelected ? _getOutcomeColor(outcome) : null,
                fontWeight: isSelected ? FontWeight.w600 : null,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  String _formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  void _toggleTimer() {
    if (_isCallTimerRunning) {
      _stopTimer();
    } else {
      _startTimer();
    }
  }

  void _startTimer() {
    setState(() {
      _isCallTimerRunning = true;
      _callDuration = 0;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() => _callDuration++);
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    setState(() => _isCallTimerRunning = false);
  }

  Color _getOutcomeColor(String outcome) {
    switch (outcome) {
      case CallOutcome.connected:
      case CallOutcome.interested:
        return AppColors.success;
      case CallOutcome.noAnswer:
      case CallOutcome.busy:
        return AppColors.warning;
      case CallOutcome.wrongNumber:
      case CallOutcome.notInterested:
        return AppColors.error;
      case CallOutcome.callbackRequested:
        return AppColors.info;
      default:
        return Colors.grey;
    }
  }

  Widget _buildPhotoSection(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Photos (optional)',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            _buildAddPhotoButton(
              icon: Icons.camera_alt,
              label: 'Camera',
              onTap: _takePhoto,
            ),
            const SizedBox(width: 12),
            _buildAddPhotoButton(
              icon: Icons.photo_library,
              label: 'Gallery',
              onTap: _pickFromGallery,
            ),
          ],
        ),
        if (_selectedPhotos.isNotEmpty) ...[
          const SizedBox(height: 12),
          SizedBox(
            height: 80,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _selectedPhotos.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                return Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(
                        _selectedPhotos[index],
                        width: 80,
                        height: 80,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Positioned(
                      top: 2,
                      right: 2,
                      child: GestureDetector(
                        onTap: () => _removePhoto(index),
                        child: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.close,
                            color: Colors.white,
                            size: 16,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildAddPhotoButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.withValues(alpha: 0.3)),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 20, color: AppColors.primary),
            const SizedBox(width: 8),
            Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }

  Future<void> _takePhoto() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
      );
      if (image != null) {
        setState(() {
          _selectedPhotos.add(File(image.path));
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to access camera')),
        );
      }
    }
  }

  Future<void> _pickFromGallery() async {
    try {
      final List<XFile> images = await _imagePicker.pickMultiImage(
        imageQuality: 80,
      );
      if (images.isNotEmpty) {
        setState(() {
          _selectedPhotos.addAll(images.map((image) => File(image.path)));
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to access gallery')),
        );
      }
    }
  }

  void _removePhoto(int index) {
    setState(() {
      _selectedPhotos.removeAt(index);
    });
  }

  bool _canSubmit() {
    if (_selectedType == ActivityType.note) {
      return _notesController.text.trim().isNotEmpty;
    }
    if (_selectedType == ActivityType.call) {
      return _callDuration > 0 || _selectedOutcome != CallOutcome.connected;
    }
    return true;
  }

  String _getSubmitButtonText() {
    switch (_selectedType) {
      case ActivityType.call:
        return 'Log Call';
      case ActivityType.whatsapp:
        return 'Log WhatsApp';
      case ActivityType.sms:
        return 'Log SMS';
      case ActivityType.email:
        return 'Log Email';
      case ActivityType.siteVisit:
        return 'Log Site Visit';
      case ActivityType.meeting:
        return 'Log Meeting';
      case ActivityType.note:
        return 'Add Note';
      default:
        return 'Log Activity';
    }
  }

  void _submitActivity() {
    final bloc = context.read<ActivityBloc>();
    final notes = _notesController.text.trim().isNotEmpty
        ? _notesController.text.trim()
        : null;
    final location = _locationController.text.trim().isNotEmpty
        ? _locationController.text.trim()
        : null;

    switch (_selectedType) {
      case ActivityType.call:
        bloc.add(LogCallActivity(
          leadId: widget.leadId,
          duration: _callDuration,
          outcome: _selectedOutcome,
          notes: notes,
        ));
        break;
      case ActivityType.whatsapp:
        bloc.add(LogWhatsAppActivity(leadId: widget.leadId, notes: notes));
        break;
      case ActivityType.sms:
        bloc.add(LogSmsActivity(leadId: widget.leadId, notes: notes));
        break;
      case ActivityType.email:
        bloc.add(LogEmailActivity(leadId: widget.leadId, notes: notes));
        break;
      case ActivityType.siteVisit:
        bloc.add(LogSiteVisitActivity(
          leadId: widget.leadId,
          notes: notes,
          location: location,
          images: _selectedPhotos.isNotEmpty
              ? _selectedPhotos.map((f) => f.path).toList()
              : null,
        ));
        break;
      case ActivityType.meeting:
        bloc.add(LogMeetingActivity(
          leadId: widget.leadId,
          notes: notes,
          location: location,
        ));
        break;
      case ActivityType.note:
        bloc.add(LogNoteActivity(
          leadId: widget.leadId,
          notes: _notesController.text.trim(),
        ));
        break;
    }

    Navigator.pop(context);
  }
}
