/// Centralised map of every API path relative to the base URL.
///
/// Base URL is set in [EnvConfig] and applied by [DioClient].
/// All paths start with `/` and **must not** include the `/api/v1` prefix
/// (that is already part of [EnvConfig.baseUrl]).
class ApiConstants {
  ApiConstants._();

  // ---------------------------------------------------------------------------
  // System
  // ---------------------------------------------------------------------------
  static const String health = '/health';
  static const String seed = '/seed';

  // ---------------------------------------------------------------------------
  // User Auth  (/auth)
  // ---------------------------------------------------------------------------
  static const String authSendOtp = '/auth/send-otp';
  static const String authVerifyOtp = '/auth/verify-otp';
  static const String authLogin = '/auth/login';
  static const String authRegister = '/auth/register';
  static const String authCheckAvailability = '/auth/check-availability';
  static const String authMe = '/auth/me';
  static const String authSetPassword = '/auth/set-password';

  // ---------------------------------------------------------------------------
  // Business Auth  (/business-auth)
  // ---------------------------------------------------------------------------
  static const String businessAuthSendOtp = '/business-auth/send-otp';
  static const String businessAuthVerifyOtp = '/business-auth/verify-otp';
  static const String businessAuthLogin = '/business-auth/login';
  static const String businessAuthSetPassword = '/business-auth/set-password';

  // ---------------------------------------------------------------------------
  // Businesses  (/businesses)
  // ---------------------------------------------------------------------------
  static const String businessesExplore = '/businesses/explore';
  static const String businessesMe = '/businesses/me';
  static const String businessesOnboard = '/businesses/onboard';
  static const String businessesUploadImage = '/businesses/upload-image';

  /// [id] placeholder — replace before use:
  ///   `ApiConstants.businessById('abc123')`
  static String businessById(String id) => '/businesses/$id';

  // ---------------------------------------------------------------------------
  // Admin  (/admin)
  // ---------------------------------------------------------------------------
  static const String adminBusinesses = '/admin/businesses';
  static const String adminBusinessesAdd = '/admin/businesses/add';
  static String adminApprove(String id) => '/admin/businesses/$id/approve';
  static String adminReject(String id) => '/admin/businesses/$id/reject';

  // ---------------------------------------------------------------------------
  // Posts  (/posts)
  // ---------------------------------------------------------------------------
  static const String posts = '/posts';
  static String postById(String id) => '/posts/$id';
  static String postLike(String id) => '/posts/$id/like';
  static String postComments(String id) => '/posts/$id/comments';
  static String commentById(String id) => '/posts/comments/$id';

  // ---------------------------------------------------------------------------
  // Flash Deals  (/flash-deals)
  // ---------------------------------------------------------------------------
  static const String flashDeals = '/flash-deals';

  // ---------------------------------------------------------------------------
  // Location  (/location)
  // ---------------------------------------------------------------------------
  static const String locationSearch = '/location/search';
  static const String locationSet = '/location/set';

  // ---------------------------------------------------------------------------
  // Legacy aliases — kept for backwards compat during migration
  // ---------------------------------------------------------------------------
  @Deprecated('Use authSendOtp')
  static const String sendOtp = authSendOtp;
  @Deprecated('Use authVerifyOtp')
  static const String verifyOtp = authVerifyOtp;
  @Deprecated('Use authSetPassword')
  static const String setPassword = authSetPassword;
  @Deprecated('Use authLogin')
  static const String login = authLogin;
  @Deprecated('Use authMe')
  static const String me = authMe;
  @Deprecated('Use businessesOnboard')
  static const String onboardBusiness = businessesOnboard;
  @Deprecated('Use businessesUploadImage')
  static const String uploadImage = businessesUploadImage;
  @Deprecated('Use businessesMe')
  static const String businessMe = businessesMe;
}

