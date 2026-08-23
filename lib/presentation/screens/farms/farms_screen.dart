import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/i18n/locale_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/donate_helper.dart';
import '../../providers/app_state.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/donate_morning_banner.dart';
import '../flocks/flocks_screen.dart';
import 'add_farm_screen.dart';

class FarmsScreen extends StatelessWidget {
  const FarmsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final t = context.watch<LocaleProvider>().t;

    Widget bodyContent;
    if (state.loading) {
      bodyContent = const Center(child: CircularProgressIndicator());
    } else if (state.farms.isEmpty) {
      bodyContent = EmptyState(
        title: t('no_farms_title'),
        message: t('no_farms_message'),
        actionLabel: t('add_farm'),
        icon: Icons.agriculture_outlined,
        onAction: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const AddFarmScreen()),
          );
        },
      );
    } else {
      bodyContent = RefreshIndicator(
        onRefresh: state.refreshFarms,
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
          itemCount: state.farms.length + 1,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            if (index == 0) {
              return Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1B7A4E), Color(0xFF2E9B67)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t('hero_title'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      t('hero_subtitle', {
                        'count': '${state.farms.length}',
                      }),
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              );
            }
            final farm = state.farms[index - 1];
            return InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () async {
                await state.selectFarm(farm);
                if (!context.mounted) return;
                await Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => FlocksScreen(farm: farm),
                  ),
                );
              },
              child: Ink(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppColors.chip,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(Icons.home_work_outlined,
                          color: AppColors.primary),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            farm.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                          if (farm.location != null &&
                              farm.location!.isNotEmpty)
                            Text(
                              farm.location!,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 13,
                              ),
                            ),
                          Text(
                            '${t('updated')} ${DateFormat('dd MMM yyyy').format(farm.updatedAt)}',
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right,
                        color: AppColors.textSecondary),
                  ],
                ),
              ),
            );
          },
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(t('app_name')),
        actions: [
          IconButton(
            tooltip: t('donate_developer'),
            icon: const Icon(Icons.volunteer_activism_outlined),
            onPressed: () {
              final locale = context.read<LocaleProvider>();
              DonateHelper.openUpi(context, locale);
            },
          ),
          IconButton(
            tooltip: t('about_developer'),
            icon: const Icon(Icons.info_outline),
            onPressed: () => Navigator.of(context).pushNamed('/about'),
          ),
          IconButton(
            tooltip: t('settings_backup'),
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.of(context).pushNamed('/settings'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const AddFarmScreen()),
          );
        },
        icon: const Icon(Icons.add),
        label: Text(t('add_farm')),
      ),
      body: Column(
        children: [
          const DonateMorningBanner(),
          Expanded(child: bodyContent),
        ],
      ),
    );
  }
}
