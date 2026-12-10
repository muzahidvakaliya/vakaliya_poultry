import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/i18n/locale_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/guard.dart';
import '../../providers/app_state.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/app_sidebar.dart';
import '../../widgets/auth_image.dart';
import '../../widgets/donate_morning_banner.dart';
import '../../widgets/user_dashboard_banner.dart';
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
    } else if (state.error != null && state.farms.isEmpty) {
      bodyContent = EmptyState(
        title: t('cannot_load'),
        message: state.error!,
        actionLabel: t('retry'),
        icon: Icons.cloud_off_outlined,
        onAction: state.init,
      );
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
              // Live numbers for this account from /reports/dashboard.
              final d = state.dashboard;
              final rate = d['todayEggRate'] is Map ? d['todayEggRate'] as Map : const {};
              final weather = d['todayWeather'] is Map ? d['todayWeather'] as Map : const {};
              return UserDashboardBanner(
                totalFarms: state.farms.length,
                totalFlocks: (d['runningFlocks'] as num?)?.toInt() ?? 0,
                totalLiveBirds: (d['totalBirds'] as num?)?.toInt() ?? 0,
                eggRate: (rate['ratePerEgg'] as num?)?.toDouble() ?? 0,
                region: (rate['region'] ?? rate['city'] ?? weather['location'] ?? '-').toString(),
                temperature: (weather['temperatureC'] as num?)?.toDouble() ?? 0,
                weatherCondition: (weather['condition'] ?? '-').toString(),
                weatherAdvice: (weather['weatherAdvice'] ?? '').toString(),
                onRefresh: state.refreshFarms,
              );
            }
            final farm = state.farms[index - 1];
            return InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () async {
                final ok = await guard(context, () => state.selectFarm(farm));
                if (!ok || !context.mounted) return;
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
                    AuthImage(photoId: farm.photoId, size: 48, icon: Icons.home_work_outlined),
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

    // Phones: settings live in a slide-out sidebar (☰). Wide screens: the sidebar stays open on the left.
    final wide = MediaQuery.of(context).size.width >= 900;
    final page = Column(
      children: [
        const DonateMorningBanner(),
        Expanded(child: bodyContent),
      ],
    );

    return Scaffold(
      drawer: wide ? null : const AppSidebar(),
      appBar: AppBar(
        title: Text(t('app_name')),
        automaticallyImplyLeading: !wide,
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
      body: wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const AppSidebar(permanent: true),
                const VerticalDivider(width: 1),
                Expanded(child: page),
              ],
            )
          : page,
    );
  }
}
