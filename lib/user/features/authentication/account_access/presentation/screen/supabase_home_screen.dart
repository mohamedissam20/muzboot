import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/core/features/user_profile/domain/entities/completed_user_profile_entity.dart';
import 'package:shopping/user/features/authentication/account_access/presentation/controller/account_access_cubit.dart';
import 'package:shopping/user/features/authentication/account_access/presentation/controller/account_access_states.dart';

class SupabaseHomeScreen extends StatelessWidget {
  const SupabaseHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AccountAccessState state = context.read<AccountAccessCubit>().state;
    final CompletedUserProfileEntity? profile = state.profile;
    if (state.status != AccountAccessStatus.ready || profile == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final String fullName = profile.profile.fullName;
    final String? imageLink = profile.profile.imageLink;
    final double latitude = profile.homeLocation.latitude;
    final double longitude = profile.homeLocation.longitude;
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your account'),
        actions: [
          BlocSelector<AccountAccessCubit, AccountAccessState, bool>(
            selector: (AccountAccessState state) => state.isSigningOut,
            builder: (BuildContext context, bool isSigningOut) {
              return IconButton(
                tooltip: isSigningOut ? 'Signing out' : 'Sign out',
                onPressed: isSigningOut
                    ? null
                    : context.read<AccountAccessCubit>().signOut,
                icon: isSigningOut
                    ? SizedBox.square(
                        dimension: 20.r,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: colors.primary,
                        ),
                      )
                    : const Icon(Icons.logout_rounded),
              );
            },
          ),
          SizedBox(width: 8.w),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: EdgeInsets.all(22.r),
              children: [
                Container(
                  padding: EdgeInsets.all(20.r),
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: BorderRadius.circular(22.r),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 30.r,
                        foregroundImage: imageLink == null
                            ? null
                            : NetworkImage(imageLink),
                        child: imageLink == null
                            ? const Icon(Icons.person_outline_rounded)
                            : null,
                      ),
                      SizedBox(width: 16.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Signed in as',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: colors.onPrimaryContainer),
                            ),
                            SizedBox(height: 3.h),
                            Text(
                              fullName,
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(color: colors.onPrimaryContainer),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 20.h),
                Card(
                  child: Padding(
                    padding: EdgeInsets.all(18.r),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Home',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          'Latitude  ${latitude.toStringAsFixed(6)}\nLongitude  ${longitude.toStringAsFixed(6)}',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 20.h),
                Text(
                  'Your account and profile are connected to Supabase. Shopping features will be added in a later step.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: colors.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
