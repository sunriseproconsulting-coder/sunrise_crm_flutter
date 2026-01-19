import 'package:flutter/material.dart';

/// Common const widgets to reduce widget rebuilds
/// Use these instead of creating new instances each time

// ==================== SPACING ====================

/// Vertical spacing widgets (most commonly used sizes)
class AppSpacing {
  AppSpacing._(); // Private constructor

  // Vertical spacing
  static const verticalSpace4 = SizedBox(height: 4);
  static const verticalSpace8 = SizedBox(height: 8);
  static const verticalSpace12 = SizedBox(height: 12);
  static const verticalSpace16 = SizedBox(height: 16);
  static const verticalSpace20 = SizedBox(height: 20);
  static const verticalSpace24 = SizedBox(height: 24);
  static const verticalSpace32 = SizedBox(height: 32);

  // Horizontal spacing
  static const horizontalSpace4 = SizedBox(width: 4);
  static const horizontalSpace8 = SizedBox(width: 8);
  static const horizontalSpace12 = SizedBox(width: 12);
  static const horizontalSpace16 = SizedBox(width: 16);
  static const horizontalSpace20 = SizedBox(width: 20);
  static const horizontalSpace24 = SizedBox(width: 24);
}

// ==================== DIVIDERS ====================

class AppDividers {
  AppDividers._();

  static const thinDivider = Divider(height: 1);
  static const normalDivider = Divider();
  static const thickDivider = Divider(thickness: 2);
  static const verticalDivider = VerticalDivider();
}

// ==================== LOADING INDICATORS ====================

class AppLoading {
  AppLoading._();

  static const centered = Center(child: CircularProgressIndicator());
  static const small = SizedBox(
    width: 20,
    height: 20,
    child: CircularProgressIndicator(strokeWidth: 2),
  );
  static const medium = SizedBox(
    width: 32,
    height: 32,
    child: CircularProgressIndicator(strokeWidth: 3),
  );
}

// ==================== EMPTY STATES ====================

class AppEmpty {
  AppEmpty._();

  static const shrunk = SizedBox.shrink();
  static const expanded = SizedBox.expand();
}

// ==================== COMMON ICONS ====================

class AppIcons {
  AppIcons._();

  // Navigation
  static const back = Icon(Icons.arrow_back);
  static const close = Icon(Icons.close);
  static const menu = Icon(Icons.menu);
  static const more = Icon(Icons.more_vert);
  static const chevronRight = Icon(Icons.chevron_right);

  // Actions
  static const add = Icon(Icons.add);
  static const edit = Icon(Icons.edit);
  static const delete = Icon(Icons.delete);
  static const search = Icon(Icons.search);
  static const filter = Icon(Icons.filter_list);
  static const refresh = Icon(Icons.refresh);
  static const share = Icon(Icons.share);
  static const download = Icon(Icons.download);

  // Status
  static const check = Icon(Icons.check);
  static const error = Icon(Icons.error);
  static const warning = Icon(Icons.warning);
  static const info = Icon(Icons.info);

  // Communication
  static const call = Icon(Icons.call);
  static const email = Icon(Icons.email);
  static const message = Icon(Icons.message);
  static const whatsapp = Icon(Icons.chat);

  // User
  static const person = Icon(Icons.person);
  static const people = Icon(Icons.people);
  static const settings = Icon(Icons.settings);
  static const logout = Icon(Icons.logout);

  // Calendar/Time
  static const calendar = Icon(Icons.calendar_today);
  static const schedule = Icon(Icons.schedule);
  static const alarm = Icon(Icons.alarm);
}

// ==================== COMMON PADDINGS ====================

class AppPadding {
  AppPadding._();

  static const all4 = EdgeInsets.all(4);
  static const all8 = EdgeInsets.all(8);
  static const all12 = EdgeInsets.all(12);
  static const all16 = EdgeInsets.all(16);
  static const all20 = EdgeInsets.all(20);
  static const all24 = EdgeInsets.all(24);

  static const horizontal8 = EdgeInsets.symmetric(horizontal: 8);
  static const horizontal12 = EdgeInsets.symmetric(horizontal: 12);
  static const horizontal16 = EdgeInsets.symmetric(horizontal: 16);

  static const vertical8 = EdgeInsets.symmetric(vertical: 8);
  static const vertical12 = EdgeInsets.symmetric(vertical: 12);
  static const vertical16 = EdgeInsets.symmetric(vertical: 16);

  static const listTile = EdgeInsets.symmetric(horizontal: 16, vertical: 12);
  static const card = EdgeInsets.all(16);
  static const page = EdgeInsets.all(16);
}

// ==================== COMMON BORDER RADIUS ====================

class AppRadius {
  AppRadius._();

  static const small = BorderRadius.all(Radius.circular(4));
  static const normal = BorderRadius.all(Radius.circular(8));
  static const medium = BorderRadius.all(Radius.circular(12));
  static const large = BorderRadius.all(Radius.circular(16));
  static const xl = BorderRadius.all(Radius.circular(24));
  static const circular = BorderRadius.all(Radius.circular(100));
}
