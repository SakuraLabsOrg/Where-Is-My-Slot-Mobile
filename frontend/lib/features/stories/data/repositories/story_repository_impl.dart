import '../../../../core/network/network_result.dart';
import '../../domain/entities/story_entity.dart';
import '../../domain/repositories/story_repository.dart';

class StoryRepositoryImpl implements StoryRepository {
  final List<StoryEntity> _stories = [
    StoryEntity(
      id: 's1',
      businessId: 'mock-biz-nike-id',
      businessName: 'Nike Store',
      businessLogoUrl: 'https://placehold.co/150x150/7C3AED/FFFFFF/png?text=Nike',
      mediaUrl: 'https://placehold.co/600x1000/7C3AED/FFFFFF/png?text=Nike+Air+Max',
      mediaType: StoryMediaType.image,
      ctaUrl: '/offer-detail',
      ctaLabel: 'View Offer',
      viewsCount: 412,
      likesCount: 182,
      isLiked: false,
      createdAt: DateTime.now().subtract(const Duration(hours: 1)),
      expiryTime: DateTime.now().add(const Duration(hours: 23)),
    ),
    StoryEntity(
      id: 's2',
      businessId: 'mock-biz-truffles-id',
      businessName: 'Truffles Cafeteria',
      businessLogoUrl: 'https://placehold.co/150x150/22C55E/FFFFFF/png?text=Truffles',
      // We simulate video stories cleanly. Since real videos can fail to load without internet or server parameters,
      // we point to a simulated video loader layer.
      mediaUrl: 'https://assets.mixkit.co/videos/preview/mixkit-coffee-maker-making-coffee-3580-large.mp4',
      mediaType: StoryMediaType.video,
      ctaUrl: '/offer-detail',
      ctaLabel: 'Claim BOGO',
      viewsCount: 382,
      likesCount: 94,
      isLiked: true,
      createdAt: DateTime.now().subtract(const Duration(minutes: 45)),
      expiryTime: DateTime.now().add(const Duration(hours: 23, minutes: 15)),
    ),
    StoryEntity(
      id: 's3',
      businessId: 'mock-biz-toit-id',
      businessName: 'Toit Craft Brewery',
      businessLogoUrl: 'https://placehold.co/150x150/FACC15/000000/png?text=Toit',
      mediaUrl: 'Happy Hour: Buy 1 Get 1 on all Freshly Brewed Craft Beers from 4 PM to 7 PM! Reserve a table now.',
      mediaType: StoryMediaType.text,
      ctaUrl: '/offer-detail',
      ctaLabel: 'Reserve Slots',
      viewsCount: 150,
      likesCount: 65,
      isLiked: false,
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      expiryTime: DateTime.now().add(const Duration(hours: 22)),
    ),
  ];

  @override
  Future<NetworkResult<List<StoryEntity>>> getActiveStories() async {
    await Future.delayed(const Duration(milliseconds: 600));
    // Filter out expired stories
    final live = _stories.where((s) => s.expiryTime.isAfter(DateTime.now())).toList();
    return Success(live);
  }

  @override
  Future<NetworkResult<void>> viewStory(String storyId) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final index = _stories.indexWhere((s) => s.id == storyId);
    if (index != -1) {
      final s = _stories[index];
      _stories[index] = s.copyWith(viewsCount: s.viewsCount + 1);
    }
    return const Success(null);
  }

  @override
  Future<NetworkResult<void>> likeStory(String storyId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final index = _stories.indexWhere((s) => s.id == storyId);
    if (index != -1) {
      final s = _stories[index];
      _stories[index] = s.copyWith(
        isLiked: !s.isLiked,
        likesCount: s.isLiked ? s.likesCount - 1 : s.likesCount + 1,
      );
    }
    return const Success(null);
  }

  @override
  Future<NetworkResult<StoryEntity>> publishStory(StoryEntity story) async {
    await Future.delayed(const Duration(milliseconds: 1000));
    _stories.add(story);
    return Success(story);
  }
}
