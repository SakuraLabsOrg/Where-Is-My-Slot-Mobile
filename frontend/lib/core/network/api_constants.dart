/// Centralised map of every API path relative to the base URL.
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
  static const String businessAuthCheckEmail = '/business-auth/check-email';
  static const String businessAuthVerifyOtp = '/business-auth/verify-otp';
  static const String businessAuthRegister = '/business-auth/register';
  static const String businessAuthLogin = '/business-auth/login';


  // ---------------------------------------------------------------------------
  // Businesses  (/businesses)
  // ---------------------------------------------------------------------------
  static const String businessesExplore = '/businesses/explore';
  static const String businessesMe = '/businesses/me';
  static const String businessesOnboard = '/businesses/onboard';
  static const String businessesUploadImage = '/businesses/upload-image';

  static String businessById(String id) => '/businesses/$id';

  // ---------------------------------------------------------------------------
  // External Location APIs
  // ---------------------------------------------------------------------------
  static const String countriesNowIso = 'https://countriesnow.space/api/v0.1/countries/iso';
  static const String countriesNowStates = 'https://countriesnow.space/api/v0.1/countries/states';
  static const String countriesNowCities = 'https://countriesnow.space/api/v0.1/countries/state/cities';
  static const String nominatimSearch = 'https://nominatim.openstreetmap.org/search';
  static const String openStreetMapTileUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';

  // ---------------------------------------------------------------------------
  // Admin  (/admin)
  // ---------------------------------------------------------------------------
  static const String adminBusinesses = '/admin/businesses';
  static const String adminBusinessesAdd = '/admin/businesses/add';
  static String adminApprove(String id) => '/admin/businesses/$id/approve';
  static String adminReject(String id) => '/admin/businesses/$id/reject';

  // ---------------------------------------------------------------------------
  // Posts & Flash Deals
  // ---------------------------------------------------------------------------
  static const String posts = '/posts';
  static String postById(String id) => '/posts/$id';
  static String postLike(String id) => '/posts/$id/like';
  static String postComments(String id) => '/posts/$id/comments';
  static String commentById(String id) => '/posts/comments/$id';
  static const String flashDeals = '/flash-deals';

  // ---------------------------------------------------------------------------
  // Location  (/location)
  // ---------------------------------------------------------------------------
  static const String locationSearch = '/location/search';
  static const String locationSet = '/location/set';
}

