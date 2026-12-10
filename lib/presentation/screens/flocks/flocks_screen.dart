import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/i18n/locale_provider.dart';
import '../../../core/utils/guard.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/farm.dart';
import '../../../data/models/flock.dart';
import '../../providers/app_state.dart';
import '../../widgets/account_actions.dart';
import '../../widgets/auth_image.dart';
import '../../widgets/common_widgets.dart';
import 'add_flock_screen.dart';
import 'flock_detail_screen.dart';

class FlocksScreen extends StatelessWidget {
  const FlocksScreen({super.key, required this.farm});

  final Farm farm;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final t = context.watch<LocaleProvider>().t;
    final flocks = state.flocks;

    // The selected farm has the latest photo after an upload.
    final current = state.selectedFarm?.id == farm.id ? state.selectedFarm! : farm;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            AuthImage(photoId: current.photoId, size: 36, icon: Icons.home_work_outlined),
            const SizedBox(width: 10),
            Expanded(child: Text(current.name, overflow: TextOverflow.ellipsis)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_a_photo_outlined),
            tooltip: t('farm_photo'),
            onPressed: () => AccountActions.changeFarmPhoto(context, current),
          ),
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: t('add_flock'),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => AddFlockScreen(farm: farm),
                ),
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => AddFlockScreen(farm: farm)),
          );
        },
        icon: const Icon(Icons.add),
        label: Text(t('add_flock')),
      ),
      body: flocks.isEmpty
          ? EmptyState(
              title: t('no_flocks_title'),
              message: t('no_flocks_message'),
              actionLabel: t('add_flock'),
              icon: Icons.pets_outlined,
              onAction: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => AddFlockScreen(farm: farm),
                  ),
                );
              },
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
              itemCount: flocks.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, i) => _FlockTile(flock: flocks[i]),
            ),
    );
  }
}

class _FlockTile extends StatelessWidget {
  const _FlockTile({required this.flock});

  final Flock flock;

  @override
  Widget build(BuildContext context) {
    final state = context.read<AppState>();
    final t = context.watch<LocaleProvider>().t;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () async {
        final ok = await guard(context, () => state.selectFlock(flock));
        if (!ok || !context.mounted) return;
        await Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const FlockDetailScreen()),
        );
      },
      child: Ink(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${t('flock_no')} ${flock.flockNo}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.chip,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    flock.phase.name.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${t('shed')} ${flock.shedNo} · ${flock.breed} · ${flock.chicksReceived} ${t('birds')}',
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 4),
            Text(
              '${t('age')} ${flock.ageInWeeks()} ${t('wk')} (${flock.ageInDays()} ${t('d')})'
              '${flock.ageAtPurchaseDays > 1 ? ' · start day ${flock.ageAtPurchaseDays}' : ''}',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
