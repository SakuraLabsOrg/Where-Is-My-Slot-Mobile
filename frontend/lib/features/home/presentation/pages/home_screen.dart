import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/presentation/widgets/error_state_widget.dart';
import '../../../../core/presentation/widgets/skeleton_loader.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../business/presentation/bloc/business_bloc.dart';
import '../../../business/presentation/bloc/business_event.dart';
import '../bloc/home_bloc.dart';
import '../bloc/home_event.dart';
import '../bloc/home_state.dart';
import '../widgets/flash_deals_section.dart';
import '../widgets/offer_feed_card.dart';
import '../widgets/recent_businesses_section.dart';
import '../widgets/popular_near_you_section.dart';
import '../widgets/home_header_widget.dart';

/// HomeScreen displays the 2026 modernized consumer home feed:
/// Location header, Flash deals, Stories, Posts, Recent & Popular businesses.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    context.read<AuthBloc>().add(AuthCheckStatusRequested());
    context.read<HomeBloc>().add(LoadHomeData());
    _loadBusinessIfAuthenticated();
  }

  void _loadBusinessIfAuthenticated() {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      context.read<BusinessBloc>().add(BusinessLoadRequested());
    }
  }

  Future<void> _onRefresh(BuildContext context) async {
    context.read<HomeBloc>().add(LoadHomeData());
    _loadBusinessIfAuthenticated();
    await context.read<HomeBloc>().stream.firstWhere((state) => state is! HomeLoading);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        bottom: false,
        child: BlocListener<AuthBloc, AuthState>(
          listener: (context, authState) {
            if (authState is AuthAuthenticated) {
              context.read<BusinessBloc>().add(BusinessLoadRequested());
            }
          },
          child: BlocBuilder<HomeBloc, HomeState>(
            builder: (context, state) {
              if (state is HomeInitial || state is HomeLoading) {
                return SingleChildScrollView(
                  physics: const NeverScrollableScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const HomeHeaderWidget(),
                      const SizedBox(height: 16),
                      SkeletonLoader.buildStoriesSkeleton(context),
                      const SizedBox(height: 16),
                      SkeletonLoader.buildFeedCardSkeleton(context),
                      SkeletonLoader.buildFeedCardSkeleton(context),
                    ],
                  ),
                );
              }

              if (state is HomeError) {
                return ErrorStateWidget(
                  errorMessage: state.message,
                  onRetry: () => context.read<HomeBloc>().add(LoadHomeData()),
                );
              }

              if (state is HomeLoaded) {
                final posts = state.posts;
                final flashDeals = state.flashDeals;
                final businesses = state.nearbyBusinesses;

                return RefreshIndicator(
                  onRefresh: () => _onRefresh(context),
                  color: theme.colorScheme.primary,
                  backgroundColor: theme.colorScheme.surface,
                  child: CustomScrollView(
                    slivers: [
                      const SliverToBoxAdapter(
                        child: HomeHeaderWidget(),
                      ),
                      SliverList(
                        delegate: SliverChildListDelegate([
                          if (flashDeals.isNotEmpty) ...[
                            FlashDealsSection(deals: flashDeals),
                            const SizedBox(height: 16),
                          ],
                          if (posts.isNotEmpty) ...[
                            OfferFeedCard(post: posts[0]),
                          ],
                          RecentBusinessesSection(businesses: businesses),
                          const SizedBox(height: 16),
                          if (posts.length > 1) OfferFeedCard(post: posts[1]),
                          if (posts.length > 2) OfferFeedCard(post: posts[2]),
                          PopularNearYouSection(businesses: businesses),
                          const SizedBox(height: 16),
                          if (posts.length > 3) ...[
                            ...posts.sublist(3).map((post) => OfferFeedCard(post: post)),
                          ],
                          const SizedBox(height: 100),
                        ]),
                      ),
                    ],
                  ),
                );
              }

              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );
  }
}
