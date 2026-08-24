import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/presentation/widgets/skeleton_loader.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../business/presentation/bloc/business_bloc.dart';
import '../../../business/presentation/bloc/business_event.dart';
import '../../../business/presentation/bloc/business_state.dart';
import '../widgets/guest_profile_view.dart';
import '../widgets/authenticated_profile_view.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    context.read<AuthBloc>().add(AuthCheckStatusRequested());
    context.read<BusinessBloc>().add(BusinessLoadRequested());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Profile', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        bottom: false,
        child: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, authState) {
            if (authState is AuthLoading || authState is AuthCheckingSession) {
              return SkeletonLoader.buildGuestProfileSkeleton(context);
            }

            if (authState is AuthAuthenticated) {
              return BlocBuilder<BusinessBloc, BusinessState>(
                builder: (context, bizState) {
                  final business = bizState.ownedBusinesses.isNotEmpty
                      ? bizState.ownedBusinesses.first
                      : null;
                  return AuthenticatedProfileView(
                    user: authState.user,
                    business: business,
                  );
                },
              );
            }

            return const GuestProfileView();
          },
        ),
      ),
    );
  }
}
