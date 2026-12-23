import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class DccLogo extends StatelessWidget {
  final double size;
  final bool showFullName;

  const DccLogo({
    super.key,
    this.size = 72,
    this.showFullName = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Hero(
          tag: 'dcc-logo-badge',
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.primary, AppColors.primaryDark],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(size * 0.28),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.35),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Icon(
              Icons.school_rounded,
              size: size * 0.56,
              color: Colors.white,
            ),
          ),
        ),
        if (showFullName) ...[
          const SizedBox(height: 12),
          Text(
            'DCC',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.5,
                ),
          ),
          const SizedBox(height: 2),
          Text(
            'Dhakshita Computer Center',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ],
      ],
    );
  }
}
