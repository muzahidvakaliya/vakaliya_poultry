import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../data/reference/bv300_standards.dart';
import '../../../domain/services/flock_calculator.dart';
import '../../providers/app_state.dart';
import '../../widgets/common_widgets.dart';

class VaccinationScreen extends StatelessWidget {
  const VaccinationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final flock = state.selectedFlock;
    final summary = state.flockSummary;
    final ageDays = flock?.ageInDays() ?? 0;
    final next = summary?.nextVaccine ??
        (flock != null
            ? FlockCalculator.nextVaccination(flock, ageDays)
            : null);

    return Scaffold(
      appBar: AppBar(title: const Text('Vaccination schedule')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (next != null)
            Container(
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF8E8),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE8D4A8)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Next vaccination',
                      style: TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 16)),
                  const SizedBox(height: 8),
                  Text(next.vaccine,
                      style: const TextStyle(fontSize: 15)),
                  Text(
                    '${next.ageLabel}'
                    '${next.dose != null ? ' · ${next.dose}' : ''}'
                    '${next.route != null ? ' · ${next.route}' : ''}',
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
          const SectionHeader(title: 'BV 300 commercial layer schedule'),
          ...Bv300Standards.vaccines.map((v) {
            final done = _isPast(v, ageDays);
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: done ? AppColors.border : AppColors.primary.withValues(alpha: 0.35),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    done ? Icons.check_circle : Icons.radio_button_unchecked,
                    color: done ? AppColors.success : AppColors.primary,
                    size: 22,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(v.ageLabel,
                            style: const TextStyle(
                                fontWeight: FontWeight.w700, fontSize: 13)),
                        Text(v.vaccine),
                        if (v.dose != null || v.route != null)
                          Text(
                            [v.dose, v.route]
                                .whereType<String>()
                                .join(' · '),
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        if (v.optional)
                          const Text('Optional',
                              style: TextStyle(
                                  fontSize: 11, color: AppColors.accent)),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 8),
          const Text(
            'Notes: Ensure body weight ≥ 600 g before R2B. Give supportive vitamins after vaccinations. Repeat Lasota every 10 weeks from week 35.',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
          ),
        ],
      ),
    );
  }

  bool _isPast(VaccineScheduleItem v, int ageDays) {
    if (v.recurring) return false;
    if (v.dayTo != null) return ageDays > v.dayTo!;
    if (v.week != null) {
      final week = ((ageDays - 1) / 7).floor() + 1;
      return week > v.week!;
    }
    return false;
  }
}
