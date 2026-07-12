import 'package:flutter/material.dart';

import '../../../../core/config/app_config.dart';
import '../../../../design_system/tokens/lx_colors.dart';
import '../../../../design_system/tokens/lx_spacing.dart';

class DashboardHeader extends StatelessWidget {
  const DashboardHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(LXSpacing.lg),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [LXColors.primary, LXColors.primaryDark],
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: ClipOval(
              child: Container(
                width: 88,
                height: 88,
                color: Colors.white,
                padding: const EdgeInsets.all(8),
                child: Image.asset('assets/images/logo_linh_xuan.png'),
              ),
            ),
          ),
          const SizedBox(height: LXSpacing.lg),
          const Text(
            'Xin chào 👋',
            style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: LXSpacing.sm),
          const Text(
            AppConfig.appName,
            style: TextStyle(
              color: Colors.white,
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: LXSpacing.sm),
          const Text(
            AppConfig.englishName,
            style: TextStyle(color: Colors.white70, fontSize: 16),
          ),
          const SizedBox(height: LXSpacing.md),
          const Text(
            AppConfig.slogan,
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
