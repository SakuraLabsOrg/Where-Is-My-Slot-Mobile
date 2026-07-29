import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/presentation/widgets/app_glass_card.dart';
import '../../../../../core/presentation/widgets/app_chip.dart';
import '../../../../../core/presentation/widgets/app_snackbar.dart';
import '../../../../onboarding/data/repositories/business_repository.dart' show ListedBusiness;

/// BusinessAboutTab generates an Apple Maps & Settings-inspired Business Profile view
/// with rich icon badges, grouped sections, and interactive contact actions.
class BusinessAboutTab extends StatelessWidget {
  final ListedBusiness business;

  const BusinessAboutTab({
    super.key,
    required this.business,
  });

  Future<void> _launchUrl(BuildContext context, String urlString) async {
    if (urlString.isEmpty) return;
    final Uri url = Uri.parse(urlString.startsWith('http') ? urlString : 'https://$urlString');
    try {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } catch (_) {
      if (context.mounted) {
        AppSnackBar.show(context, message: 'Could not open link', type: SnackBarType.error);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final fullAddress = [
      if (business.plotNo != null && business.plotNo!.isNotEmpty) business.plotNo,
      if (business.buildingName != null && business.buildingName!.isNotEmpty) business.buildingName,
      if (business.streetName != null && business.streetName!.isNotEmpty) business.streetName,
      if (business.address.isNotEmpty) business.address,
      if (business.landmark != null && business.landmark!.isNotEmpty) 'Near ${business.landmark}',
      if (business.area != null && business.area!.isNotEmpty) business.area,
      business.city,
      business.state,
      if (business.pincode.isNotEmpty) business.pincode,
    ].where((e) => e != null && e.isNotEmpty).join(', ');

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Store Bio Section
          if (business.description.isNotEmpty) ...[
            AppGlassCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.info_outline_rounded, size: 18, color: AppColors.primary),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'About the Business',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    business.description,
                    style: TextStyle(
                      fontSize: 13.5,
                      height: 1.45,
                      color: isDark ? AppColors.darkSecondaryText : AppColors.secondaryText,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],

          // Location & Address Group
          AppGlassCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.accentYellow.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.location_on_rounded, size: 18, color: AppColors.accentYellowDark),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'Location & Address',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  fullAddress.isNotEmpty ? fullAddress : '${business.city}, ${business.state}',
                  style: TextStyle(
                    fontSize: 13.5,
                    height: 1.4,
                    color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
                  ),
                ),
                if (business.googleMapsUrl != null && business.googleMapsUrl!.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  InkWell(
                    onTap: () => _launchUrl(context, business.googleMapsUrl!),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(Icons.near_me_rounded, size: 16, color: AppColors.primary),
                          SizedBox(width: 6),
                          Text(
                            'Open in Google Maps',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Contact Details Group
          AppGlassCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.accentGreen.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.phone_in_talk_rounded, size: 18, color: AppColors.accentGreen),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'Contact & Social',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _buildContactTile(
                  Icons.phone_rounded,
                  'Phone Number',
                  business.phone,
                  isDark,
                  onTap: () => _launchUrl(context, 'tel:${business.phone}'),
                ),
                if (business.whatsappNumber != null && business.whatsappNumber!.isNotEmpty) ...[
                  Divider(height: 20, color: isDark ? AppColors.darkBorder : AppColors.border),
                  _buildContactTile(
                    Icons.chat_bubble_rounded,
                    'WhatsApp',
                    business.whatsappNumber!,
                    isDark,
                    onTap: () => _launchUrl(
                      context,
                      'https://wa.me/${business.whatsappNumber!.replaceAll(RegExp(r"[^0-9]"), "")}',
                    ),
                  ),
                ],
                if (business.email.isNotEmpty) ...[
                  Divider(height: 20, color: isDark ? AppColors.darkBorder : AppColors.border),
                  _buildContactTile(
                    Icons.email_rounded,
                    'Email Address',
                    business.email,
                    isDark,
                    onTap: () => _launchUrl(context, 'mailto:${business.email}'),
                  ),
                ],
                if (business.websiteUrl != null && business.websiteUrl!.isNotEmpty) ...[
                  Divider(height: 20, color: isDark ? AppColors.darkBorder : AppColors.border),
                  _buildContactTile(
                    Icons.language_rounded,
                    'Website',
                    business.websiteUrl!,
                    isDark,
                    onTap: () => _launchUrl(context, business.websiteUrl!),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Amenities Group
          if (business.amenities.isNotEmpty) ...[
            AppGlassCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.blueAction.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.stars_rounded, size: 18, color: AppColors.blueAction),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Amenities & Features',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: business.amenities
                        .map((a) => AppChip(label: a, isSelected: false, onTap: () {}))
                        .toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],

          // Parking Information Group
          if (business.parkingAvailable) ...[
            AppGlassCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.local_parking_rounded, size: 18, color: AppColors.primary),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Parking Information',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Available Parking Slots: ${business.parkingSlots ?? 0}',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.bold,
                      color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
                    ),
                  ),
                  if (business.valetParkingAvailable) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Valet Parking Available (Capacity: ${business.valetCapacity ?? 0})',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? AppColors.darkSecondaryText : AppColors.secondaryText,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],
        ],
      ),
    );
  }

  Widget _buildContactTile(
    IconData icon,
    String label,
    String value,
    bool isDark, {
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark ? AppColors.darkSecondaryText : AppColors.secondaryText,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppColors.darkPrimaryText : AppColors.primaryText,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppColors.secondaryText),
        ],
      ),
    );
  }
}
