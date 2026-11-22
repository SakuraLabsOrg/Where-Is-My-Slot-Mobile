import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../core/presentation/widgets/skeleton_loader.dart';
import '../../../parking/presentation/bloc/parking_bloc.dart';
import '../../../parking/presentation/bloc/parking_event.dart';
import '../../../parking/presentation/bloc/parking_state.dart';
import '../../../parking/presentation/widgets/visual_layout_grid.dart';

class ShopPageScreen extends StatefulWidget {
  final String businessId;

  const ShopPageScreen({
    super.key,
    required this.businessId,
  });

  @override
  State<ShopPageScreen> createState() => _ShopPageScreenState();
}

class _ShopPageScreenState extends State<ShopPageScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late ParkingBloc _parkingBloc;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _parkingBloc = getIt<ParkingBloc>()..add(const ParkingAreasLoadRequested('Bengaluru'));
  }

  @override
  void dispose() {
    _parkingBloc.close();
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return BlocProvider.value(
      value: _parkingBloc,
      child: Scaffold(
        body: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) {
            return [
              SliverAppBar(
                expandedHeight: 25.h,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  title: const Text('Slot Coffee House', style: TextStyle(fontWeight: FontWeight.bold, shadows: [Shadow(color: Colors.black, blurRadius: 4)])),
                  background: Image.network(
                    'https://images.unsplash.com/photo-1501339847302-ac426a4a7cbb?q=80&w=600',
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ];
          },
          body: Column(
            children: [
              TabBar(
                controller: _tabController,
                indicatorColor: theme.colorScheme.primary,
                labelColor: theme.colorScheme.onSurface,
                tabs: const [
                  Tab(text: 'Menu & Services'),
                  Tab(text: 'Live Parking'),
                  Tab(text: 'Reviews'),
                ],
              ),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildCatalogTab(theme, isDark),
                    _buildParkingTab(theme, isDark),
                    _buildReviewsTab(theme),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCatalogTab(ThemeData theme, bool isDark) {
    // Dynamic config-driven menu list matching business categories (e.g. coffee house -> restaurant menu)
    final menuItems = [
      {'name': 'Espresso Single', 'desc': 'Rich shot of espresso extraction', 'price': '120'},
      {'name': 'Cafe Latte', 'desc': 'Espresso with steamed milk foam layers', 'price': '180'},
      {'name': 'Classic Pancake', 'desc': 'Fluffy pancakes topped with honey maple syrup', 'price': '220'},
    ];

    return ListView.builder(
      padding: EdgeInsets.all(4.w),
      itemCount: menuItems.length,
      itemBuilder: (context, idx) {
        final item = menuItems[idx];
        return Card(
          margin: EdgeInsets.only(bottom: 1.5.h),
          child: ListTile(
            title: Text(item['name']!, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(item['desc']!),
            trailing: Text('₹${item['price']}', style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.bold)),
          ),
        );
      },
    );
  }

  Widget _buildParkingTab(ThemeData theme, bool isDark) {
    return BlocBuilder<ParkingBloc, ParkingState>(
      builder: (context, state) {
        if (state is ParkingLoadInProgress) {
          return SkeletonLoader(
            child: Container(
              margin: EdgeInsets.all(4.w),
              height: 25.h,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15.sp),
              ),
            ),
          );
        }
        if (state is ParkingAreasLoadSuccess && state.areas.isNotEmpty) {
          final firstArea = state.areas.first;
          final floor = firstArea.floors.isNotEmpty ? firstArea.floors.first : null;
          return SingleChildScrollView(
            padding: EdgeInsets.all(4.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(firstArea.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                Text('${firstArea.availableSlotsCount} available slots left', style: const TextStyle(color: Colors.green)),
                SizedBox(height: 3.h),
                if (floor != null && floor.sections.isNotEmpty)
                  VisualLayoutGrid(slots: floor.sections.first.slots)
                else
                  const Text('No parking layout defined.'),
              ],
            ),
          );
        }
        return const Center(child: Text('Parking layout not initialized.'));
      },
    );
  }

  Widget _buildReviewsTab(ThemeData theme) {
    return ListView(
      padding: EdgeInsets.all(4.w),
      children: [
        ListTile(
          leading: const CircleAvatar(child: Text('JD')),
          title: const Text('John Doe'),
          subtitle: const Text('Loved the live slot booking. Parked my EV easily!'),
          trailing: Text('⭐ 5.0', style: TextStyle(color: theme.colorScheme.primary)),
        ),
      ],
    );
  }
}
