import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/repositories/offer_repository.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../business/presentation/bloc/business_bloc.dart';
import '../../../business/presentation/bloc/business_state.dart';
import '../widgets/dashboard/business_overview_card.dart';
import '../widgets/dashboard/business_quick_actions.dart';

/// BusinessDashboardScreen is the primary 2026 workspace landing screen for Business Owners:
/// Displays store overview, active approval status, quick creation tools, and recent activity.
class BusinessDashboardScreen extends StatefulWidget {
  const BusinessDashboardScreen({super.key});

  @override
  State<BusinessDashboardScreen> createState() => _BusinessDashboardScreenState();
}

class _BusinessDashboardScreenState extends State<BusinessDashboardScreen> {
  @override
  void initState() {
    super.initState();
    OfferRepository.instance.loadInitialOffers();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Business Workspace', style: TextStyle(fontWeight: FontWeight.bold)),
        elevation: 0,
      ),
      body: SafeArea(
        child: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, authState) {
            return BlocBuilder<BusinessBloc, BusinessState>(
              builder: (context, bizState) {
                final business = bizState.ownedBusinesses.isNotEmpty
                    ? bizState.ownedBusinesses.first
                    : null;

                final status = business?.status ?? 'APPROVED';

                return ValueListenableBuilder(
                  valueListenable: OfferRepository.instance.offersNotifier,
                  builder: (context, offers, _) {
                    final activeOffersCount = offers.where((o) => o.status == 'Active').length;

                    return SingleChildScrollView(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(Icons.storefront_rounded, color: AppColors.primary, size: 24),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      business?.name ?? 'My Business',
                                      style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
                                      ),
                                    ),
                                    Text(
                                      'Dashboard & Real-time Slot Control',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: isDark ? AppColors.darkSecondaryText : AppColors.secondaryText,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          BusinessOverviewCard(
                            status: status,
                            activeOffersCount: activeOffersCount,
                          ),
                          const SizedBox(height: 24),
                          const BusinessQuickActions(),
                        ],
                      ),
                    );
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }
}
