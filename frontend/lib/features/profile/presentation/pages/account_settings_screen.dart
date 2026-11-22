import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/main.dart';
import '../../../business/presentation/bloc/business_bloc.dart';
import '../../../business/presentation/bloc/business_state.dart';
import '../../../onboarding/presentation/bloc/onboarding_state_controller.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/presentation/widgets/app_back_button.dart';
import '../../../../core/presentation/widgets/app_snackbar.dart';
import '../../../../core/presentation/widgets/skeleton_loader.dart';
import '../../../../core/utils/debouncer.dart';
import '../../../auth/domain/repositories/validation_repository.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../auth/domain/entities/user_entity.dart';

class AccountSettingsScreen extends StatefulWidget {
  const AccountSettingsScreen({super.key});

  @override
  State<AccountSettingsScreen> createState() => _AccountSettingsScreenState();
}

class _AccountSettingsScreenState extends State<AccountSettingsScreen> {
  UserEntity? _currentUser;

  final Debouncer _usernameDebouncer = Debouncer(delay: const Duration(milliseconds: 400));
  bool _isCheckingUsername = false;
  bool? _isUsernameAvailable;

  late final TextEditingController _nameController;
  late final TextEditingController _usernameController;
  late final TextEditingController _bioController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _usernameController = TextEditingController();
    _bioController = TextEditingController();
    // Populate text fields from current global AuthBloc state
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      _currentUser = authState.user;
      _nameController.text = _currentUser!.profile.displayName;
      _usernameController.text = _currentUser!.profile.username;
      _bioController.text = _currentUser!.profile.biography ?? '';
    }
  }

  @override
  void dispose() {
    _usernameDebouncer.dispose();
    _nameController.dispose();
    _usernameController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  void _onUsernameChanged(String val) {
    final username = val.trim();
    final currentUsername = _currentUser?.profile.username.trim() ?? '';
    final validationRepo = getIt<ValidationRepository>();

    if (username.isEmpty || username == currentUsername || username.length < 3) {
      setState(() {
        _isCheckingUsername = false;
        _isUsernameAvailable = null;
      });
      return;
    }

    if (validationRepo.isReservedUsername(username) ||
        !validationRepo.isValidUsernameFormat(username)) {
      setState(() {
        _isCheckingUsername = false;
        _isUsernameAvailable = false;
      });
      return;
    }

    setState(() {
      _isCheckingUsername = true;
    });

    _usernameDebouncer.run(() async {
      final res = await validationRepo.checkUsernameAvailability(username);
      if (!mounted) return;
      setState(() {
        _isCheckingUsername = false;
        _isUsernameAvailable = res.isSuccess ? res.dataOrThrow : null;
      });
    });
  }

  Future<void> _saveProfile() async {
    // Backend (auth.routes.ts) does not yet expose a user profile update endpoint,
    // and ProfileRepositoryImpl.updateProfile() currently only calls getMe().
    // Avoid misleading the user with a fake success message.
    if (mounted) {
      AppSnackBar.show(
        context,
        message: 'Profile editing is not yet supported by the server.',
        type: SnackBarType.info,
      );
    }
  }

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor:
            Theme.of(context).brightness == Brightness.dark
                ? const Color(0xFF242424)
                : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Logout',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        content: Text(
          'Are you sure you want to log out?',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              'Cancel',
              style: TextStyle(color: Theme.of(context).colorScheme.primary),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Logout',
              style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      // Dispatch through AuthBloc so ProfileScreen's BlocConsumer fires
      // AuthUnauthenticated and clears business state reactively.
      context.read<AuthBloc>().add(AuthLogoutRequested());
      if (mounted) context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Watch live user from global AuthBloc state so UI updates on login/logout
    final authState = context.watch<AuthBloc>().state;
    final isLoggedIn = authState is AuthAuthenticated;
    final isLoading = authState is AuthLoading || authState is AuthInitial;

    if (isLoading) {
      return Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: const AppBackButton(),
          title: Text(
            'Account Settings',
            style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
        ),
        body: SafeArea(
          child: SkeletonLoader.buildGuestProfileSkeleton(context),
        ),
      );
    }

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: const AppBackButton(),
        title: Text(
          'Account Settings',
          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 1.5.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // ── Not logged in: Login Prompt ───────────────────────
              if (!isLoggedIn) ...[
                _buildCard(
                  isDark: isDark,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(height: 1.h),
                      Container(
                        padding: EdgeInsets.all(4.w),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFACC15).withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.account_circle_outlined,
                          color: const Color(0xFFFACC15),
                          size: 26.sp,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        'Sign In to Your Account',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          fontSize: 16.sp,
                          color: theme.colorScheme.onSurface,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 1.h),
                      Text(
                        'Sign in to manage your profile, list your business, and access personalised settings.',
                        style: TextStyle(
                          fontSize: 13.sp,
                          color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
                          height: 1.45,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 3.h),
                      SizedBox(
                        width: double.infinity,
                        height: 5.5.h,
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFFACC15), Color(0xFFEAB308)],
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                            ),
                            borderRadius: BorderRadius.circular(14.sp),
                          ),
                          child: ElevatedButton(
                            onPressed: () => context.push('/auth'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              foregroundColor: Colors.black,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14.sp),
                              ),
                            ),
                            child: Text(
                              'Sign In / Create Account',
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 1.h),
                    ],
                  ),
                ),
                SizedBox(height: 3.h),
              ],

              // ── Profile Information (logged in only) ──────────────
              if (isLoggedIn) ...[
                _buildSectionLabel('Profile Information', theme),
                _buildCard(
                  isDark: isDark,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Avatar row
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 7.w,
                            backgroundColor:
                                isDark ? const Color(0xFF2A2A2A) : Colors.grey[200],
                            child: Icon(
                              Icons.person_rounded,
                              size: 20.sp,
                              color: isDark ? Colors.grey[600] : Colors.grey[400],
                            ),
                          ),
                          SizedBox(width: 4.w),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Profile Photo',
                                style: TextStyle(
                                  fontSize: 13.5.sp,
                                  fontWeight: FontWeight.w600,
                                  color: theme.colorScheme.onSurface,
                                ),
                              ),
                              SizedBox(height: 0.3.h),
                              GestureDetector(
                                onTap: () => AppSnackBar.show(
                                  context,
                                  message: 'Profile photo upload is coming soon.',
                                  type: SnackBarType.info,
                                ),
                                child: Text(
                                  'Change photo',
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    color: theme.colorScheme.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      _buildDivider(isDark),
                      _buildInputField(
                        label: 'Display Name',
                        controller: _nameController,
                        hint: 'Your full name',
                        theme: theme,
                        isDark: isDark,
                      ),
                      SizedBox(height: 2.h),
                      _buildInputField(
                        label: 'Username',
                        controller: _usernameController,
                        hint: 'e.g. johndoe',
                        theme: theme,
                        isDark: isDark,
                        prefix: '@',
                        onChanged: _onUsernameChanged,
                        suffixIcon: _isCheckingUsername
                            ? const UnconstrainedBox(
                                child: SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                ),
                              )
                            : (_isUsernameAvailable != null
                                ? Icon(
                                    _isUsernameAvailable!
                                        ? Icons.check_circle_rounded
                                        : Icons.cancel_rounded,
                                    color: _isUsernameAvailable!
                                        ? const Color(0xFF22C55E)
                                        : const Color(0xFFEF4444),
                                  )
                                : null),
                      ),
                      if (_isUsernameAvailable == false) ...[
                        SizedBox(height: 0.6.h),
                        Text(
                          'This username is already taken or invalid.',
                          style: TextStyle(
                            fontSize: 11.5.sp,
                            color: const Color(0xFFEF4444),
                          ),
                        ),
                      ] else if (_isUsernameAvailable == true) ...[
                        SizedBox(height: 0.6.h),
                        Text(
                          'Username is available!',
                          style: TextStyle(
                            fontSize: 11.5.sp,
                            color: const Color(0xFF22C55E),
                          ),
                        ),
                      ],
                      SizedBox(height: 2.h),
                      _buildInputField(
                        label: 'Bio',
                        controller: _bioController,
                        hint: 'Tell people about yourself...',
                        theme: theme,
                        isDark: isDark,
                        maxLines: 3,
                      ),
                      SizedBox(height: 2.5.h),
                      SizedBox(
                        width: double.infinity,
                        height: 5.5.h,
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: isDark
                                ? null
                                : const LinearGradient(
                                    colors: [Color(0xFFFACC15), Color(0xFFEAB308)],
                                    begin: Alignment.centerLeft,
                                    end: Alignment.centerRight,
                                  ),
                            color: isDark ? theme.colorScheme.primary : null,
                            borderRadius: BorderRadius.circular(14.sp),
                          ),
                          child: ElevatedButton(
                            onPressed: _saveProfile,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              foregroundColor: Colors.black,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14.sp),
                              ),
                            ),
                            child: Text(
                              'Save Profile',
                              style: TextStyle(
                                fontSize: 14.sp,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 3.h),
              ],

              // ── Theme Preference (always visible) ─────────────────
              _buildSectionLabel('Theme Preference', theme),
              ValueListenableBuilder<ThemeMode>(
                valueListenable: OfferSocialApp.themeNotifier,
                builder: (context, currentMode, _) {
                  return _buildCard(
                    isDark: isDark,
                    child: Column(
                      children: [
                        _buildThemeOption(
                          context: context,
                          title: 'System Default',
                          subtitle: 'Follow device preferences',
                          icon: Icons.brightness_auto_rounded,
                          isActive: currentMode == ThemeMode.system,
                          onTap: () =>
                              OfferSocialApp.themeNotifier.value = ThemeMode.system,
                          showDivider: true,
                          isDark: isDark,
                        ),
                        _buildThemeOption(
                          context: context,
                          title: 'Light Mode',
                          subtitle: 'Sleek white background & contrast',
                          icon: Icons.wb_sunny_rounded,
                          isActive: currentMode == ThemeMode.light,
                          onTap: () =>
                              OfferSocialApp.themeNotifier.value = ThemeMode.light,
                          showDivider: true,
                          isDark: isDark,
                        ),
                        _buildThemeOption(
                          context: context,
                          title: 'Dark Mode',
                          subtitle: 'High contrast black UI & low eye strain',
                          icon: Icons.nightlight_round_rounded,
                          isActive: currentMode == ThemeMode.dark,
                          onTap: () =>
                              OfferSocialApp.themeNotifier.value = ThemeMode.dark,
                          showDivider: false,
                          isDark: isDark,
                        ),
                      ],
                    ),
                  );
                },
              ),

              // ── Business (logged in only) ─────────────────────────
              if (isLoggedIn) ...[
                SizedBox(height: 3.h),
                _buildSectionLabel('Business', theme),
                BlocBuilder<BusinessBloc, BusinessState>(
                  builder: (context, businessState) {
                    final business = businessState.activeBusiness ?? 
                        (businessState.ownedBusinesses.isNotEmpty ? businessState.ownedBusinesses.first : null);
                    final isPending = business != null && business.status == 'PENDING';
                    final hasActiveBusiness = business != null && business.status != 'PENDING';

                    return _buildCard(
                      isDark: isDark,
                      child: Column(
                        children: [
                          if (isPending) ...[
                            _buildActionRow(
                              context: context,
                              icon: Icons.storefront_rounded,
                              iconColor: Colors.orange,
                              title: 'Business Listing (Pending)',
                              subtitle: 'Waiting for admin approval.',
                              showDivider: false,
                              isDark: isDark,
                              onTap: null,
                            ),
                          ] else ...[
                            _buildActionRow(
                              context: context,
                              icon: Icons.storefront_rounded,
                              iconColor: theme.colorScheme.primary,
                              title: hasActiveBusiness ? 'Add Another Business' : 'List My Business',
                              subtitle: hasActiveBusiness
                                  ? 'Expand by listing a new business'
                                  : 'Create a business profile to post offers',
                              showDivider: hasActiveBusiness,
                              isDark: isDark,
                              onTap: () {
                                OnboardingStateController.instance.clear();
                                context.push('/onboarding/basics');
                              },
                            ),
                            if (hasActiveBusiness)
                              _buildActionRow(
                                context: context,
                                icon: Icons.dashboard_outlined,
                                iconColor: AppColors.accentGreen,
                                title: 'Business Dashboard',
                                subtitle: 'Manage offers and analytics',
                                showDivider: false,
                                isDark: isDark,
                                onTap: () => context.go('/business/dashboard'),
                              ),
                          ],
                        ],
                      ),
                    );
                  },
                ),
              ],

              SizedBox(height: 3.h),

              // ── Account / General ─────────────────────────────────
              _buildSectionLabel('General', theme),
              _buildCard(
                isDark: isDark,
                child: Column(
                  children: [
                    _buildActionRow(
                      context: context,
                      icon: Icons.notifications_outlined,
                      iconColor: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                      title: 'Notification Centre',
                      subtitle: 'Manage your alerts',
                      showDivider: true,
                      isDark: isDark,
                      onTap: () => context.push('/notifications'),
                    ),
                    _buildActionRow(
                      context: context,
                      icon: Icons.lock_outline_rounded,
                      iconColor: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                      title: 'Privacy & Security',
                      subtitle: 'Password, data settings',
                      showDivider: true,
                      isDark: isDark,
                    ),
                    _buildActionRow(
                      context: context,
                      icon: Icons.help_outline_rounded,
                      iconColor: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                      title: 'Help & Support',
                      subtitle: 'FAQs and contact us',
                      showDivider: isLoggedIn,
                      isDark: isDark,
                    ),
                    // Logout — only show when logged in
                    if (isLoggedIn)
                      _buildActionRow(
                        context: context,
                        icon: Icons.logout_rounded,
                        iconColor: Colors.redAccent,
                        title: 'Logout',
                        subtitle: 'Sign out of your account',
                        showDivider: false,
                        isDark: isDark,
                        titleColor: Colors.redAccent,
                        onTap: _logout,
                      ),
                  ],
                ),
              ),

              SizedBox(height: 5.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionLabel(String label, ThemeData theme) {
    return Padding(
      padding: EdgeInsets.only(left: 1.w, bottom: 1.2.h),
      child: Text(
        label,
        style: theme.textTheme.titleSmall?.copyWith(
          fontSize: 12.5.sp,
          fontWeight: FontWeight.w700,
          color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
          letterSpacing: 0.6,
        ),
      ),
    );
  }

  Widget _buildCard({required bool isDark, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF242424) : Colors.white,
        borderRadius: BorderRadius.circular(20.sp),
        border: Border.all(
          color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFE5E7EB),
          width: 1.5,
        ),
      ),
      child: child,
    );
  }

  Widget _buildDivider(bool isDark) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 2.h),
      child: Divider(
        height: 1,
        color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFE5E7EB),
      ),
    );
  }

  Widget _buildInputField({
    required String label,
    required TextEditingController controller,
    required String hint,
    required ThemeData theme,
    required bool isDark,
    String? prefix,
    int maxLines = 1,
    ValueChanged<String>? onChanged,
    Widget? suffixIcon,
  }) {
    final borderColor = isDark ? const Color(0xFF2A2A2A) : const Color(0xFFE2E8F0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12.5.sp,
            fontWeight: FontWeight.w600,
            color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
          ),
        ),
        SizedBox(height: 0.8.h),
        TextField(
          controller: controller,
          maxLines: maxLines,
          onChanged: onChanged,
          style: TextStyle(fontSize: 14.sp, color: theme.colorScheme.onSurface),
          decoration: InputDecoration(
            hintText: hint,
            prefixText: prefix,
            suffixIcon: suffixIcon,
            hintStyle: TextStyle(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.35),
              fontSize: 13.5.sp,
            ),
            prefixStyle: TextStyle(
              color: theme.colorScheme.primary,
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
            ),
            filled: true,
            fillColor: isDark ? const Color(0xFF1F1F1F) : const Color(0xFFF8FAFC),
            contentPadding:
                EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.5.h),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.sp),
              borderSide: BorderSide(color: borderColor, width: 1.5),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.sp),
              borderSide: BorderSide(color: borderColor, width: 1.5),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.sp),
              borderSide:
                  BorderSide(color: theme.colorScheme.primary, width: 2.0),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildThemeOption({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isActive,
    required VoidCallback onTap,
    required bool showDivider,
    required bool isDark,
  }) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.sp),
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(vertical: 1.8.h),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 19.sp,
                  color: isActive
                      ? theme.colorScheme.primary
                      : theme.colorScheme.onSurface.withValues(alpha: 0.5),
                ),
                SizedBox(width: 4.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight:
                              isActive ? FontWeight.bold : FontWeight.normal,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 11.5.sp,
                          color:
                              theme.colorScheme.onSurface.withValues(alpha: 0.5),
                        ),
                      ),
                    ],
                  ),
                ),
                if (isActive)
                  Icon(
                    Icons.check_circle_rounded,
                    color: theme.colorScheme.primary,
                    size: 18.sp,
                  ),
              ],
            ),
          ),
          if (showDivider)
            Divider(
              height: 1,
              color: isDark
                  ? const Color(0xFF2A2A2A)
                  : const Color(0xFFE5E7EB),
            ),
        ],
      ),
    );
  }

  Widget _buildActionRow({
    required BuildContext context,
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required bool showDivider,
    required bool isDark,
    Color? titleColor,
    VoidCallback? onTap,
  }) {
    final theme = Theme.of(context);
    final rowContent = Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(vertical: 1.8.h),
          child: Row(
            children: [
              Container(
                width: 9.w,
                height: 9.w,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10.sp),
                ),
                child: Icon(icon, color: iconColor, size: 16.sp),
              ),
              SizedBox(width: 3.5.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: titleColor ?? theme.colorScheme.onSurface,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 11.5.sp,
                        color: theme.colorScheme.onSurface
                            .withValues(alpha: 0.5),
                      ),
                    ),
                  ],
                ),
              ),
              if (onTap != null)
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 13.sp,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.3),
                ),
            ],
          ),
        ),
        if (showDivider)
          Divider(
            height: 1,
            color: isDark
                ? const Color(0xFF2A2A2A)
                : const Color(0xFFE5E7EB),
          ),
      ],
    );

    if (onTap == null) {
      return rowContent;
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.sp),
      child: rowContent,
    );
  }
}
