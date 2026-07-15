import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../flash_sales/data/datasources/flash_deals_remote_datasource.dart';
import '../../../flash_sales/data/models/flash_sale_model.dart';
import '../../../business/data/datasources/business_remote_datasource.dart';
import '../../../onboarding/data/repositories/business_repository.dart';
import '../../../posts/data/datasources/posts_remote_datasource.dart';
import '../../../posts/data/models/post_model.dart';
import 'home_event.dart';
import 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final PostsRemoteDataSource _postsSource;
  final FlashDealsRemoteDataSource _flashDealsSource;
  final BusinessRemoteDataSource _businessSource;

  HomeBloc({
    required PostsRemoteDataSource postsSource,
    required FlashDealsRemoteDataSource flashDealsSource,
    required BusinessRemoteDataSource businessSource,
  })  : _postsSource = postsSource,
        _flashDealsSource = flashDealsSource,
        _businessSource = businessSource,
        super(HomeInitial()) {
    on<LoadHomeData>(_onLoadHomeData);
    on<RefreshPosts>(_onRefreshPosts);
  }

  Future<void> _onLoadHomeData(
    LoadHomeData event,
    Emitter<HomeState> emit,
  ) async {
    emit(HomeLoading());

    // Fire all three requests concurrently
    final results = await Future.wait([
      _postsSource.getPosts(),
      _flashDealsSource.getFlashDeals(),
      _businessSource.exploreBusinesses(),
    ]);

    final postsResult = results[0];
    final flashResult = results[1];
    final businessResult = results[2];

    // Parse posts
    final posts = postsResult.isSuccess
        ? _parsePosts(postsResult.dataOrThrow)
        : <PostModel>[];

    // Parse flash deals
    final flashDeals = flashResult.isSuccess
        ? _parseFlashDeals(flashResult.dataOrThrow)
        : <FlashDealModel>[];

    // Parse businesses
    final businesses = businessResult.isSuccess
        ? _parseBusinesses(businessResult.dataOrThrow)
        : <ListedBusiness>[];

    emit(HomeLoaded(
      posts: posts,
      flashDeals: flashDeals,
      nearbyBusinesses: businesses,
    ));
  }

  Future<void> _onRefreshPosts(
    RefreshPosts event,
    Emitter<HomeState> emit,
  ) async {
    final current = state is HomeLoaded ? state as HomeLoaded : null;
    final result = await _postsSource.getPosts();
    if (result.isSuccess) {
      final posts = _parsePosts(result.dataOrThrow);
      emit(HomeLoaded(
        posts: posts,
        flashDeals: current?.flashDeals ?? const [],
        nearbyBusinesses: current?.nearbyBusinesses ?? const [],
      ));
    }
  }

  // ---------------------------------------------------------------------------
  // Parsers
  // ---------------------------------------------------------------------------

  List<PostModel> _parsePosts(Map<String, dynamic> response) {
    try {
      final data = response['data'];
      final List? list;
      if (data is List) {
        list = data;
      } else if (data is Map && data['posts'] is List) {
        list = data['posts'] as List;
      } else {
        list = null;
      }
      if (list != null) {
        return list
            .whereType<Map<String, dynamic>>()
            .map((json) => PostModel.fromJson(json))
            .toList();
      }
    } catch (_) {}
    return [];
  }

  List<FlashDealModel> _parseFlashDeals(Map<String, dynamic> response) {
    try {
      final data = response['data'];
      final List? list;
      if (data is List) {
        list = data;
      } else if (data is Map && data['flashDeals'] is List) {
        list = data['flashDeals'] as List;
      } else {
        list = null;
      }
      if (list != null) {
        return list
            .whereType<Map<String, dynamic>>()
            .map((json) => FlashDealModel.fromJson(json))
            .toList();
      }
    } catch (_) {}
    return [];
  }

  List<ListedBusiness> _parseBusinesses(Map<String, dynamic> response) {
    try {
      final data = response['data'];
      final List? list;
      if (data is List) {
        list = data;
      } else if (data is Map && data['businesses'] is List) {
        list = data['businesses'] as List;
      } else {
        list = null;
      }
      if (list != null) {
        return list
            .whereType<Map<String, dynamic>>()
            .map((json) => ListedBusiness.fromJson(json))
            .toList();
      }
    } catch (_) {}
    return [];
  }
}
