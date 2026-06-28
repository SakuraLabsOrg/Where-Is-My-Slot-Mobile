import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import '../../../../core/presentation/widgets/app_back_button.dart';

class NotificationCenterScreen extends StatelessWidget {
  const NotificationCenterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final notifications = [
      {
        'title': 'New Follower',
        'body': 'Alice Smith followed your business profile.',
        'time': '2m ago',
        'icon': Icons.person_add_alt_rounded,
        'color': Colors.blue,
      },
      {
        'title': 'Offer Liked',
        'body': 'John Doe liked your offer "Buy 1 Get 1 Free Large Pizzas".',
        'time': '15m ago',
        'icon': Icons.favorite_rounded,
        'color': Colors.redAccent,
      },
      {
        'title': 'Offer Saved',
        'body': 'Robert Brown bookmarked your active sneaker sale.',
        'time': '1h ago',
        'icon': Icons.bookmark_rounded,
        'color': Colors.green,
      },
      {
        'title': 'Offer Shared',
        'body': 'Lisa Ray shared your promo deal with 3 friends.',
        'time': '2h ago',
        'icon': Icons.share_rounded,
        'color': Colors.amber,
      },
      {
        'title': 'Offer Expired',
        'body': 'Your coupon discount for Nike Official has expired.',
        'time': '1d ago',
        'icon': Icons.timer_off_rounded,
        'color': Colors.grey,
      },
    ];

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Notifications',
          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        leading: const AppBackButton(),
      ),
      body: SafeArea(
        child: notifications.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.notifications_none_rounded, size: 24.sp, color: Colors.grey),
                    SizedBox(height: 2.h),
                    const Text('No notifications yet'),
                  ],
                ),
              )
            : ListView.builder(
                padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.h),
                itemCount: notifications.length,
                itemBuilder: (context, index) {
                  final notif = notifications[index];
                  return Container(
                    margin: EdgeInsets.only(bottom: 1.5.h),
                    padding: EdgeInsets.all(4.w),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF242424) : Colors.white,
                      borderRadius: BorderRadius.circular(16.sp),
                      border: Border.all(
                        color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFE5E7EB),
                        width: 1.2,
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundColor: (notif['color'] as Color).withValues(alpha: 0.1),
                          child: Icon(
                            notif['icon'] as IconData,
                            color: notif['color'] as Color,
                            size: 15.sp,
                          ),
                        ),
                        SizedBox(width: 4.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    notif['title'] as String,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13.5.sp,
                                      color: theme.colorScheme.onSurface,
                                    ),
                                  ),
                                  Text(
                                    notif['time'] as String,
                                    style: TextStyle(
                                      fontSize: 11.sp,
                                      color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 0.5.h),
                              Text(
                                notif['body'] as String,
                                style: TextStyle(
                                  fontSize: 12.5.sp,
                                  color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                                  height: 1.3,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }
}
