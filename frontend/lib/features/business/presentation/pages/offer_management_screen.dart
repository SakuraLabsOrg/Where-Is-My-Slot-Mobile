import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../data/models/offer_model.dart';
import '../../data/repositories/offer_repository.dart';
import '../../../../core/presentation/widgets/empty_state_widget.dart';
import '../../../../core/presentation/widgets/app_back_button.dart';
import '../../../../core/presentation/widgets/app_snackbar.dart';

class OfferManagementScreen extends StatefulWidget {
  const OfferManagementScreen({super.key});

  @override
  State<OfferManagementScreen> createState() => _OfferManagementScreenState();
}

class _OfferManagementScreenState extends State<OfferManagementScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    OfferRepository.instance.loadInitialOffers();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _changeStatus(Offer offer, String newStatus) {
    OfferRepository.instance.updateOffer(offer.copyWith(status: newStatus));
    AppSnackBar.show(
      context,
      message: 'Offer status changed to $newStatus',
      type: SnackBarType.info,
    );
  }

  void _deleteOffer(String id) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.sp)),
        title: const Text('Delete Offer'),
        content: const Text('Are you sure you want to delete this offer permanently?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogCtx), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogCtx);
              OfferRepository.instance.deleteOffer(id);
              AppSnackBar.show(
                context,
                message: 'Offer deleted successfully',
                type: SnackBarType.success,
              );
            },
            child: const Text('Delete', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Manage Offers',
          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        automaticallyImplyLeading: false,
        leading: context.canPop() ? const AppBackButton() : null,
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          dividerColor: Colors.transparent,
          indicatorColor: theme.colorScheme.primary,
          labelColor: theme.colorScheme.primary,
          unselectedLabelColor: theme.colorScheme.onSurface.withValues(alpha: 0.5),
          labelStyle: TextStyle(fontSize: 13.5.sp, fontWeight: FontWeight.bold),
          unselectedLabelStyle: TextStyle(fontSize: 13.5.sp, fontWeight: FontWeight.normal),
          tabs: const [
            Tab(text: 'Active'),
            Tab(text: 'Draft'),
            Tab(text: 'Expired'),
            Tab(text: 'Archived'),
          ],
        ),
      ),
      body: SafeArea(
        child: ValueListenableBuilder<List<Offer>>(
          valueListenable: OfferRepository.instance.offersNotifier,
          builder: (context, offers, _) {
            return TabBarView(
              controller: _tabController,
              children: [
                _buildOffersList(context, offers.where((o) => o.status == 'Active').toList(), theme, isDark, 'Active'),
                _buildOffersList(context, offers.where((o) => o.status == 'Draft').toList(), theme, isDark, 'Draft'),
                _buildOffersList(context, offers.where((o) => o.status == 'Expired').toList(), theme, isDark, 'Expired'),
                _buildOffersList(context, offers.where((o) => o.status == 'Archived').toList(), theme, isDark, 'Archived'),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildOffersList(
    BuildContext context,
    List<Offer> filteredOffers,
    ThemeData theme,
    bool isDark,
    String statusTab,
  ) {
    if (filteredOffers.isEmpty) {
      return EmptyStateWidget(
        icon: Icons.local_offer_outlined,
        title: 'No $statusTab offers found',
        subtitle: 'You can create a new slot offer promotion anytime.',
        actionLabel: 'Create Offer',
        onActionPressed: () => context.push('/business/create-offer'),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.h),
      itemCount: filteredOffers.length,
      itemBuilder: (context, index) {
        final offer = filteredOffers[index];
        return Container(
          margin: EdgeInsets.only(bottom: 2.h),
          padding: EdgeInsets.all(4.w),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF242424) : Colors.white,
            borderRadius: BorderRadius.circular(20.sp),
            border: Border.all(
              color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFE5E7EB),
              width: 1.5,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image
              ClipRRect(
                borderRadius: BorderRadius.circular(12.sp),
                child: CachedNetworkImage(
                  imageUrl: offer.images.isNotEmpty ? offer.images.first : 'https://placehold.co/100x100',
                  width: 20.w,
                  height: 20.w,
                  fit: BoxFit.cover,
                  errorWidget: (_, _, _) => Container(
                    width: 20.w,
                    height: 20.w,
                    color: isDark ? const Color(0xFF1E1E1E) : Colors.grey.shade200,
                    child: const Icon(Icons.local_offer_outlined, color: Colors.grey),
                  ),
                ),
              ),
              SizedBox(width: 4.w),

              // Offer details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.4.h),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(8.sp),
                          ),
                          child: Text(
                            'FLAT ${offer.discountPercentage.toInt()}% OFF',
                            style: TextStyle(
                              fontSize: 10.sp,
                              fontWeight: FontWeight.bold,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                        ),
                        PopupMenuButton<String>(
                          icon: Icon(Icons.more_vert, size: 16.sp, color: theme.colorScheme.onSurface.withValues(alpha: 0.6)),
                          onSelected: (action) {
                            if (action == 'edit') {
                              context.push('/business/create-offer?offerId=${offer.id}');
                            } else if (action == 'delete') {
                              _deleteOffer(offer.id);
                            } else if (action == 'pause') {
                              _changeStatus(offer, 'Draft');
                            } else if (action == 'archive') {
                              _changeStatus(offer, 'Archived');
                            } else if (action == 'publish') {
                              _changeStatus(offer, 'Active');
                            }
                          },
                          itemBuilder: (context) => [
                            const PopupMenuItem(value: 'edit', child: Text('Edit')),
                            if (offer.status == 'Active') ...[
                              const PopupMenuItem(value: 'pause', child: Text('Pause (Draft)')),
                              const PopupMenuItem(value: 'archive', child: Text('Archive')),
                            ] else if (offer.status == 'Draft' || offer.status == 'Archived' || offer.status == 'Expired') ...[
                              const PopupMenuItem(value: 'publish', child: Text('Republish')),
                            ],
                            const PopupMenuItem(value: 'delete', child: Text('Delete', style: TextStyle(color: Colors.redAccent))),
                          ],
                        ),
                      ],
                    ),
                    SizedBox(height: 1.h),
                    Text(
                      offer.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 14.5.sp,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 0.5.h),
                    Text(
                      offer.description,
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
