import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/feedback_animations.dart';
import '../../domain/entities/lead.dart';

class LeadCard extends StatefulWidget {
  final Lead lead;
  final VoidCallback? onTap;
  final VoidCallback? onFavoriteToggle;
  final VoidCallback? onCall;
  final VoidCallback? onWhatsApp;
  final VoidCallback? onShare;
  final VoidCallback? onStatusChange;
  final VoidCallback? onAssign;
  final VoidCallback? onDelete;
  final bool isAdmin;

  const LeadCard({
    super.key,
    required this.lead,
    this.onTap,
    this.onFavoriteToggle,
    this.onCall,
    this.onWhatsApp,
    this.onShare,
    this.onStatusChange,
    this.onAssign,
    this.onDelete,
    this.isAdmin = false,
  });

  @override
  State<LeadCard> createState() => _LeadCardState();
}

class _LeadCardState extends State<LeadCard> {
  void _handleTap() {
    HapticFeedback.lightImpact();
    widget.onTap?.call();
  }

  void _handleFavoriteToggle() {
    HapticFeedback.mediumImpact();
    widget.onFavoriteToggle?.call();
  }

  void _showContextMenu() {
    HapticFeedback.mediumImpact();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _LeadContextMenu(
        lead: widget.lead,
        onCall: widget.onCall,
        onWhatsApp: widget.onWhatsApp,
        onShare: widget.onShare,
        onStatusChange: widget.onStatusChange,
        onAssign: widget.onAssign,
        onDelete: widget.onDelete,
        onFavoriteToggle: widget.onFavoriteToggle,
        isAdmin: widget.isAdmin,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Get priority color for the vertical bar
    Color? priorityColor;
    switch (widget.lead.priority.toLowerCase()) {
      case 'hot':
        priorityColor = AppColors.error;
        break;
      case 'warm':
        priorityColor = AppColors.info;
        break;
      default:
        priorityColor = null;
    }

    final cardContent = Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      elevation: isDark ? 1 : 0.5,
      shadowColor: Colors.black.withOpacity(0.08),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          color: isDark ? Colors.white38 : Colors.grey.shade400,
          width: 1.0,
        ),
      ),
      child: InkWell(
        onTap: _handleTap,
        onLongPress: _showContextMenu,
        borderRadius: BorderRadius.circular(10),
        child: Row(
          children: [
            // Vertical priority indicator bar
            if (priorityColor != null)
              Container(
                width: 6,
                height: 72,
                decoration: BoxDecoration(
                  color: priorityColor,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(10),
                    bottomLeft: Radius.circular(10),
                  ),
                ),
              ),
            // Card content
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Top row: Name + Favorite star
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            widget.lead.name,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              fontSize: 18,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        // Animated favorite button
                        FavoriteAnimation(
                          isFavorite: widget.lead.isFavorite,
                          onTap: _handleFavoriteToggle,
                          size: 22,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    // Status + Requirements + Assigned To row
                    Row(
                      children: [
                        _buildStatusChip(context),
                        if (widget.lead.requirements != null &&
                            widget.lead.requirements!.isNotEmpty) ...[
                          const SizedBox(width: 8),
                          Icon(Icons.description,
                              size: 14,
                              color: theme.colorScheme.onSurfaceVariant),
                          const SizedBox(width: 3),
                          Flexible(
                            child: Text(
                              widget.lead.requirements!,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                                fontSize: 13,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                        if (widget.lead.assignedToName != null) ...[
                          const SizedBox(width: 8),
                          Icon(Icons.person_outline,
                              size: 14,
                              color: theme.colorScheme.onSurfaceVariant),
                          const SizedBox(width: 3),
                          Flexible(
                            child: Text(
                              widget.lead.assignedToName!,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                                fontSize: 13,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );

    // Wrap with RepaintBoundary for performance (isolates repaints)
    // Then Slidable for swipe actions
    return RepaintBoundary(
      child: Slidable(
      key: ValueKey(widget.lead.id),
      // Left swipe - quick actions
      endActionPane: ActionPane(
        motion: const BehindMotion(),
        extentRatio: 0.6,
        children: [
          SlidableAction(
            onPressed: (_) {
              HapticFeedback.lightImpact();
              widget.onCall?.call();
            },
            backgroundColor: AppColors.info,
            foregroundColor: Colors.white,
            icon: Icons.phone_rounded,
            label: 'Call',
            borderRadius: BorderRadius.circular(8),
          ),
          SlidableAction(
            onPressed: (_) {
              HapticFeedback.lightImpact();
              widget.onWhatsApp?.call();
            },
            backgroundColor: const Color(0xFF25D366),
            foregroundColor: Colors.white,
            icon: FontAwesomeIcons.whatsapp,
            label: 'WhatsApp',
            borderRadius: BorderRadius.circular(8),
          ),
          if (widget.onStatusChange != null)
            SlidableAction(
              onPressed: (_) {
                HapticFeedback.lightImpact();
                widget.onStatusChange?.call();
              },
              backgroundColor: AppColors.warning,
              foregroundColor: Colors.white,
              icon: Icons.swap_horiz_rounded,
              label: 'Status',
              borderRadius: BorderRadius.circular(8),
            ),
        ],
      ),
      // Right swipe - favorite
      startActionPane: ActionPane(
        motion: const BehindMotion(),
        extentRatio: 0.25,
        children: [
          SlidableAction(
            onPressed: (_) => _handleFavoriteToggle(),
            backgroundColor:
                widget.lead.isFavorite ? Colors.grey : Colors.amber,
            foregroundColor: Colors.white,
            icon: widget.lead.isFavorite
                ? Icons.star_outline_rounded
                : Icons.star_rounded,
            label: widget.lead.isFavorite ? 'Unfavorite' : 'Favorite',
            borderRadius: BorderRadius.circular(8),
          ),
        ],
      ),
        child: cardContent,
      ),
    );
  }

  Widget _buildStatusChip(BuildContext context) {
    Color backgroundColor;
    Color textColor;

    switch (widget.lead.status.toLowerCase()) {
      case 'new':
        backgroundColor = AppColors.info.withOpacity(0.1);
        textColor = AppColors.info;
        break;
      case 'contacted':
        backgroundColor = AppColors.primary.withOpacity(0.1);
        textColor = AppColors.primary;
        break;
      case 'qualified':
        backgroundColor = AppColors.success.withOpacity(0.1);
        textColor = AppColors.success;
        break;
      case 'site_visit_done':
        backgroundColor = Colors.purple.withOpacity(0.1);
        textColor = Colors.purple;
        break;
      case 'negotiation':
        backgroundColor = AppColors.warning.withOpacity(0.1);
        textColor = AppColors.warning;
        break;
      case 'won':
      case 'converted':
        backgroundColor = AppColors.success.withOpacity(0.1);
        textColor = AppColors.success;
        break;
      case 'lost':
        backgroundColor = AppColors.error.withOpacity(0.1);
        textColor = AppColors.error;
        break;
      default:
        backgroundColor = Colors.grey.withOpacity(0.1);
        textColor = Colors.grey;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        widget.lead.displayStatus,
        style: TextStyle(
          color: textColor,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// Context menu for long-press actions
class _LeadContextMenu extends StatelessWidget {
  final Lead lead;
  final VoidCallback? onCall;
  final VoidCallback? onWhatsApp;
  final VoidCallback? onShare;
  final VoidCallback? onStatusChange;
  final VoidCallback? onAssign;
  final VoidCallback? onDelete;
  final VoidCallback? onFavoriteToggle;
  final bool isAdmin;

  const _LeadContextMenu({
    required this.lead,
    this.onCall,
    this.onWhatsApp,
    this.onShare,
    this.onStatusChange,
    this.onAssign,
    this.onDelete,
    this.onFavoriteToggle,
    this.isAdmin = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[900] : Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        lead.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        lead.phone,
                        style: TextStyle(
                          color: isDark ? Colors.white60 : Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    lead.displayStatus,
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          // Actions
          _ContextMenuItem(
            icon: Icons.phone_rounded,
            label: 'Call Lead',
            color: AppColors.info,
            onTap: () {
              Navigator.pop(context);
              HapticFeedback.lightImpact();
              onCall?.call();
            },
          ),
          _ContextMenuItem(
            icon: FontAwesomeIcons.whatsapp,
            label: 'Send WhatsApp',
            color: const Color(0xFF25D366),
            onTap: () {
              Navigator.pop(context);
              HapticFeedback.lightImpact();
              onWhatsApp?.call();
            },
          ),
          _ContextMenuItem(
            icon: lead.isFavorite
                ? Icons.star_outline_rounded
                : Icons.star_rounded,
            label: lead.isFavorite ? 'Remove from Favorites' : 'Add to Favorites',
            color: Colors.amber,
            onTap: () {
              Navigator.pop(context);
              HapticFeedback.mediumImpact();
              onFavoriteToggle?.call();
            },
          ),
          if (onStatusChange != null)
            _ContextMenuItem(
              icon: Icons.swap_horiz_rounded,
              label: 'Change Status',
              color: AppColors.warning,
              onTap: () {
                Navigator.pop(context);
                HapticFeedback.lightImpact();
                onStatusChange?.call();
              },
            ),
          if (isAdmin && onAssign != null)
            _ContextMenuItem(
              icon: Icons.person_add_rounded,
              label: 'Assign to Team Member',
              color: AppColors.primary,
              onTap: () {
                Navigator.pop(context);
                HapticFeedback.lightImpact();
                onAssign?.call();
              },
            ),
          if (isAdmin && onShare != null)
            _ContextMenuItem(
              icon: Icons.share_rounded,
              label: 'Share Lead',
              color: Colors.grey,
              onTap: () {
                Navigator.pop(context);
                HapticFeedback.lightImpact();
                onShare?.call();
              },
            ),
          if (isAdmin && onDelete != null)
            _ContextMenuItem(
              icon: Icons.delete_rounded,
              label: 'Delete Lead',
              color: AppColors.error,
              onTap: () {
                Navigator.pop(context);
                HapticFeedback.heavyImpact();
                _showDeleteConfirmation(context);
              },
            ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Lead'),
        content: Text('Are you sure you want to delete ${lead.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              onDelete?.call();
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

class _ContextMenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ContextMenuItem({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 14),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
