import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../features/notifications/presentation/bloc/notification_bloc.dart';
import '../../features/notifications/presentation/bloc/notification_event.dart';
import '../../features/notifications/presentation/bloc/notification_state.dart';
import '../../routes/app_router.dart';

/// Notification bell icon with unread count badge
/// Use this in app bars to show notification status
class NotificationBell extends StatefulWidget {
  final Color? iconColor;
  final double iconSize;
  final Color? badgeColor;
  final Color? badgeTextColor;

  const NotificationBell({
    super.key,
    this.iconColor,
    this.iconSize = 24,
    this.badgeColor,
    this.badgeTextColor,
  });

  @override
  State<NotificationBell> createState() => _NotificationBellState();
}

class _NotificationBellState extends State<NotificationBell> {
  @override
  void initState() {
    super.initState();
    // Fetch unread count when widget is created
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NotificationBloc>().add(const LoadUnreadCount());
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocBuilder<NotificationBloc, NotificationState>(
      buildWhen: (previous, current) {
        // Rebuild when unread count changes
        if (previous is UnreadCountLoaded && current is UnreadCountLoaded) {
          return previous.count != current.count;
        }
        return current is UnreadCountLoaded || current is NotificationLoaded;
      },
      builder: (context, state) {
        int unreadCount = 0;

        if (state is UnreadCountLoaded) {
          unreadCount = state.count;
        } else if (state is NotificationLoaded) {
          unreadCount = state.unreadCount;
        }

        return Stack(
          clipBehavior: Clip.none,
          children: [
            IconButton(
              icon: Icon(
                unreadCount > 0
                    ? Icons.notifications_active
                    : Icons.notifications_outlined,
                color: widget.iconColor ?? theme.iconTheme.color,
                size: widget.iconSize,
              ),
              onPressed: () {
                context.push(AppRoutes.notifications);
              },
              tooltip: 'Notifications',
            ),
            if (unreadCount > 0)
              Positioned(
                right: 4,
                top: 4,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: widget.badgeColor ?? Colors.red,
                    shape: unreadCount > 9
                        ? BoxShape.rectangle
                        : BoxShape.circle,
                    borderRadius: unreadCount > 9
                        ? BorderRadius.circular(8)
                        : null,
                  ),
                  constraints: const BoxConstraints(
                    minWidth: 18,
                    minHeight: 18,
                  ),
                  child: Center(
                    child: Text(
                      unreadCount > 99 ? '99+' : unreadCount.toString(),
                      style: TextStyle(
                        color: widget.badgeTextColor ?? Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// A simpler version without bloc - just displays the badge
/// Use when you want to manage the count externally
class NotificationBellSimple extends StatelessWidget {
  final int unreadCount;
  final VoidCallback? onTap;
  final Color? iconColor;
  final double iconSize;
  final Color? badgeColor;
  final Color? badgeTextColor;

  const NotificationBellSimple({
    super.key,
    required this.unreadCount,
    this.onTap,
    this.iconColor,
    this.iconSize = 24,
    this.badgeColor,
    this.badgeTextColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        IconButton(
          icon: Icon(
            unreadCount > 0
                ? Icons.notifications_active
                : Icons.notifications_outlined,
            color: iconColor ?? theme.iconTheme.color,
            size: iconSize,
          ),
          onPressed: onTap ?? () => context.push(AppRoutes.notifications),
          tooltip: 'Notifications',
        ),
        if (unreadCount > 0)
          Positioned(
            right: 4,
            top: 4,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: badgeColor ?? Colors.red,
                shape: unreadCount > 9
                    ? BoxShape.rectangle
                    : BoxShape.circle,
                borderRadius: unreadCount > 9
                    ? BorderRadius.circular(8)
                    : null,
              ),
              constraints: const BoxConstraints(
                minWidth: 18,
                minHeight: 18,
              ),
              child: Center(
                child: Text(
                  unreadCount > 99 ? '99+' : unreadCount.toString(),
                  style: TextStyle(
                    color: badgeTextColor ?? Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
