import 'package:flutter/material.dart';
import '../../../../core/di/dependency_injection.dart';
import '../models/offer_model.dart';

abstract class OfferRepository {
  static OfferRepository get instance => getIt<OfferRepository>();

  ValueNotifier<List<Offer>> get offersNotifier;

  void loadInitialOffers();
  void addOffer(Offer offer);
  void updateOffer(Offer offer);
  void deleteOffer(String id);
}

class MockOfferRepositoryImpl implements OfferRepository {
  @override
  final ValueNotifier<List<Offer>> offersNotifier = ValueNotifier<List<Offer>>([]);

  @override
  void loadInitialOffers() {
    if (offersNotifier.value.isEmpty) {
      offersNotifier.value = [
        Offer(
          id: '1',
          title: 'Buy 1 Get 1 Free on Large Pizzas',
          description: 'Valid on dine-in and delivery. T&C applies.',
          discountPercentage: 50.0,
          startDate: DateTime.now(),
          endDate: DateTime.now().add(const Duration(days: 7)),
          category: 'Food & Beverage',
          status: 'Active',
          images: const ['https://placehold.co/600x400/FF5733/FFFFFF/png?text=Pizza+Deal'],
        ),
        Offer(
          id: '2',
          title: 'Flat 30% Off on Sneakers',
          description: 'Applicable to select Jordan and Air Max items.',
          discountPercentage: 30.0,
          startDate: DateTime.now().subtract(const Duration(days: 2)),
          endDate: DateTime.now().add(const Duration(days: 5)),
          category: 'Fashion & Apparel',
          status: 'Active',
          images: const ['https://placehold.co/600x400/8B5CF6/FFFFFF/png?text=Sneakers+Sale'],
        ),
      ];
    }
  }

  @override
  void addOffer(Offer offer) {
    offersNotifier.value = [...offersNotifier.value, offer];
  }

  @override
  void updateOffer(Offer offer) {
    offersNotifier.value = offersNotifier.value.map((o) => o.id == offer.id ? offer : o).toList();
  }

  @override
  void deleteOffer(String id) {
    offersNotifier.value = offersNotifier.value.where((o) => o.id != id).toList();
  }
}
