import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/fitness_controller.dart';
import '../theme/app_colors.dart';
import '../widgets/month_summary_card.dart';
import 'month_detail_screen.dart';

/// Every month with workouts, newest first — tap one to see its
/// workouts. The records come from the workouts saved in GetStorage,
/// so any past month can be looked back at.
class MonthlyScreen extends StatelessWidget {
  const MonthlyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.find<FitnessController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Monthly records')),
      body: Obx(() {
        final months = c.monthlySummaries;
        if (months.isEmpty) {
          return const Center(
            child: Text(
              'No workouts yet',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: months.length,
          itemBuilder: (context, i) {
            final m = months[i];
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: MonthSummaryCard(
                summary: m,
                onTap: () => Get.to(() => MonthDetailScreen(summary: m)),
              ),
            );
          },
        );
      }),
    );
  }
}
