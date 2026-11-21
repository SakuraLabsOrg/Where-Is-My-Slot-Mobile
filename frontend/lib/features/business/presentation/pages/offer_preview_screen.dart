import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:go_router/go_router.dart';
import '../../data/models/offer_model.dart';
import '../../data/repositories/offer_repository.dart';
import '../../../home/presentation/widgets/offer_feed_card.dart';
import '../../../posts/domain/entities/post_entity.dart';
import '../../../../core/presentation/widgets/app_back_button.dart';
import '../../../../core/presentation/widgets/app_snackbar.dart';

class OfferPreviewScreen extends StatelessWidget {
  final Offer offer;
  const OfferPreviewScreen({super.key, required this.offer});

  void _publish(BuildContext context) {
    OfferRepository.instance.addOffer(offer.copyWith(status: 'Active'));
    AppSnackBar.show(
      context,
      message: 'Offer published successfully!',
      type: SnackBarType.success,
    );
    // Pop back past create offer page to dashboard
    context.pop(); // pop preview
    context.pop(); // pop create screen
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Offer Preview',
          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        leading: const AppBackButton(),
        actions: [
          TextButton(
            onPressed: () => _publish(context),
            child: Text(
              'PUBLISH',
              style: TextStyle(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.bold,
                fontSize: 14.sp,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.h),
                child: Text(
                  'Here is how your offer will look to customers in the local social feed:',
                  style: TextStyle(
                    fontSize: 13.5.sp,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
              ),
              OfferFeedCard(
                post: PostEntity(
                  id: offer.id,
                  businessId: 'Your Business',
                  text: '${offer.title}\n\n${offer.description}',
                  image: offer.images.isNotEmpty ? offer.images.first : null,
                  tags: ['FLAT ${offer.discountPercentage.toInt()}% OFF'],
                  location: 'Dine-in / Takeaway',
                  views: 0,
                  createdAt: offer.startDate,
                  updatedAt: offer.startDate,
                ),
              ),
              SizedBox(height: 4.h),
            ],
          ),
        ),
      ),
    );
  }
}
