import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/features/authentication/account_access/presentation/controller/account_access_cubit.dart';
import 'package:shopping/user/features/authentication/account_access/presentation/controller/account_access_states.dart';

class SupabaseHomeScreen extends StatelessWidget {
  const SupabaseHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AccountAccessStates state = context.read<AccountAccessCubit>().state;
    if (state is! AccountAccessReady) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final String fullName = state.profile.profile.fullName;
    final String? imageLink = state.profile.profile.imageLink;
    final double latitude = state.profile.homeLocation.latitude;
    final double longitude = state.profile.homeLocation.longitude;
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your account'),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            onPressed: context.read<AccountAccessCubit>().signOut,
            icon: const Icon(Icons.logout_rounded),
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
                BlocSelector<AccountAccessCubit, AccountAccessStates, String?>(
                  selector: (AccountAccessStates state) =>
                      state is AccountAccessFailure ? state.message : null,
                  builder: (BuildContext context, String? failureMessage) {
                    if (failureMessage == null) return const SizedBox.shrink();
                    return Padding(
                      padding: EdgeInsets.only(top: 16.h),
                      child: Text(
                        failureMessage,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(color: colors.error),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
