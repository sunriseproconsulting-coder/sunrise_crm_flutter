import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/app_colors.dart';

/// Stats card widget for dashboard with animated counter
class StatsCard extends StatefulWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;
  final String? subtitle;
  final bool showArrow;
  final bool animateValue;

  const StatsCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    this.onTap,
    this.subtitle,
    this.showArrow = true,
    this.animateValue = true,
  });

  @override
  State<StatsCard> createState() => _StatsCardState();
}

class _StatsCardState extends State<StatsCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _pressController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _pressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.97).animate(
      CurvedAnimation(parent: _pressController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pressController.dispose();
    super.dispose();
  }

  void _handleTap() {
    if (widget.onTap != null) {
      HapticFeedback.lightImpact();
      widget.onTap!();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTapDown: widget.onTap != null ? (_) => _pressController.forward() : null,
      onTapUp: widget.onTap != null ? (_) => _pressController.reverse() : null,
      onTapCancel: widget.onTap != null ? () => _pressController.reverse() : null,
      onTap: _handleTap,
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: child,
          );
        },
        child: Container(
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: isDark ? AppColors.cardDark : AppColors.cardLight,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(
              color: isDark ? AppColors.borderDark : AppColors.borderLight,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: EdgeInsets.all(8.w),
                    decoration: BoxDecoration(
                      color: widget.color.withAlpha(25),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Icon(widget.icon, color: widget.color, size: 20.sp),
                  ),
                  if (widget.showArrow)
                    Icon(
                      Icons.arrow_forward_ios,
                      size: 12.sp,
                      color: isDark
                          ? AppColors.textTertiaryDark
                          : AppColors.textTertiaryLight,
                    ),
                ],
              ),
              SizedBox(height: 12.h),
              // Animated counter
              widget.animateValue
                  ? _AnimatedCounter(
                      value: widget.value,
                      style: TextStyle(
                        fontSize: 24.sp,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? AppColors.textPrimaryDark
                            : AppColors.textPrimaryLight,
                      ),
                    )
                  : Text(
                      widget.value,
                      style: TextStyle(
                        fontSize: 24.sp,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? AppColors.textPrimaryDark
                            : AppColors.textPrimaryLight,
                      ),
                    ),
              SizedBox(height: 4.h),
              Text(
                widget.title,
                style: TextStyle(
                  fontSize: 12.sp,
                  color: isDark
                      ? AppColors.textSecondaryDark
                      : AppColors.textSecondaryLight,
                ),
              ),
              if (widget.subtitle != null) ...[
                SizedBox(height: 2.h),
                Text(
                  widget.subtitle!,
                  style: TextStyle(
                    fontSize: 10.sp,
                    color: widget.color,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Animated counter widget that animates number changes
class _AnimatedCounter extends StatefulWidget {
  final String value;
  final TextStyle style;

  const _AnimatedCounter({
    required this.value,
    required this.style,
  });

  @override
  State<_AnimatedCounter> createState() => _AnimatedCounterState();
}

class _AnimatedCounterState extends State<_AnimatedCounter>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  int _previousValue = 0;
  int _currentValue = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    _parseAndAnimate();
  }

  @override
  void didUpdateWidget(_AnimatedCounter oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _parseAndAnimate();
    }
  }

  void _parseAndAnimate() {
    final newValue = int.tryParse(widget.value.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
    _previousValue = _currentValue;
    _currentValue = newValue;
    _controller.forward(from: 0.0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Check if value is purely numeric
    final isNumeric = int.tryParse(widget.value.replaceAll(RegExp(r'[^0-9]'), '')) != null &&
        !widget.value.contains(RegExp(r'[a-zA-Z]'));

    if (!isNumeric) {
      // For non-numeric values (like "N/A"), just show static text
      return Text(widget.value, style: widget.style);
    }

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        final displayValue = _previousValue +
            ((_currentValue - _previousValue) * _animation.value).toInt();

        // Check if original value had comma formatting
        final formattedValue = widget.value.contains(',')
            ? _formatWithCommas(displayValue)
            : displayValue.toString();

        return Text(formattedValue, style: widget.style);
      },
    );
  }

  String _formatWithCommas(int value) {
    return value.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    );
  }
}

/// Large stats card with gradient background and animated counter
class GradientStatsCard extends StatefulWidget {
  final String title;
  final String value;
  final IconData icon;
  final List<Color> gradientColors;
  final VoidCallback? onTap;
  final String? subtitle;
  final bool animateValue;

  const GradientStatsCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    this.gradientColors = const [AppColors.primary, AppColors.accent],
    this.onTap,
    this.subtitle,
    this.animateValue = true,
  });

  @override
  State<GradientStatsCard> createState() => _GradientStatsCardState();
}

class _GradientStatsCardState extends State<GradientStatsCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _pressController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _pressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.97).animate(
      CurvedAnimation(parent: _pressController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pressController.dispose();
    super.dispose();
  }

  void _handleTap() {
    if (widget.onTap != null) {
      HapticFeedback.lightImpact();
      widget.onTap!();
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: widget.onTap != null ? (_) => _pressController.forward() : null,
      onTapUp: widget.onTap != null ? (_) => _pressController.reverse() : null,
      onTapCancel: widget.onTap != null ? () => _pressController.reverse() : null,
      onTap: _handleTap,
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: child,
          );
        },
        child: Container(
          padding: EdgeInsets.all(20.w),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: widget.gradientColors,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16.r),
            boxShadow: [
              BoxShadow(
                color: widget.gradientColors.first.withAlpha(50),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title,
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: Colors.white.withAlpha(200),
                      ),
                    ),
                    SizedBox(height: 8.h),
                    widget.animateValue
                        ? _GradientAnimatedCounter(
                            value: widget.value,
                            style: TextStyle(
                              fontSize: 32.sp,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            widget.value,
                            style: TextStyle(
                              fontSize: 32.sp,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                    if (widget.subtitle != null) ...[
                      SizedBox(height: 4.h),
                      Text(
                        widget.subtitle!,
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: Colors.white.withAlpha(180),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(30),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(widget.icon, color: Colors.white, size: 32.sp),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Animated counter for gradient cards (white text)
class _GradientAnimatedCounter extends StatefulWidget {
  final String value;
  final TextStyle style;

  const _GradientAnimatedCounter({
    required this.value,
    required this.style,
  });

  @override
  State<_GradientAnimatedCounter> createState() => _GradientAnimatedCounterState();
}

class _GradientAnimatedCounterState extends State<_GradientAnimatedCounter>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  int _previousValue = 0;
  int _currentValue = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    _parseAndAnimate();
  }

  @override
  void didUpdateWidget(_GradientAnimatedCounter oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _parseAndAnimate();
    }
  }

  void _parseAndAnimate() {
    final newValue = int.tryParse(widget.value.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
    _previousValue = _currentValue;
    _currentValue = newValue;
    _controller.forward(from: 0.0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isNumeric = int.tryParse(widget.value.replaceAll(RegExp(r'[^0-9]'), '')) != null &&
        !widget.value.contains(RegExp(r'[a-zA-Z]'));

    if (!isNumeric) {
      return Text(widget.value, style: widget.style);
    }

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        final displayValue = _previousValue +
            ((_currentValue - _previousValue) * _animation.value).toInt();

        final formattedValue = widget.value.contains(',')
            ? _formatWithCommas(displayValue)
            : displayValue.toString();

        return Text(formattedValue, style: widget.style);
      },
    );
  }

  String _formatWithCommas(int value) {
    return value.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    );
  }
}
