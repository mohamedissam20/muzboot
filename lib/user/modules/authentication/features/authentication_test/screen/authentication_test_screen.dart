import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/modules/authentication/domain/entities/authentication_user_entity.dart';

class AuthenticationTestScreen extends StatelessWidget {
  final AuthenticationUserEntity? user;
  final Future<void> Function() onLogout;

  const AuthenticationTestScreen({
    required this.user,
    required this.onLogout,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Authentication test result')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: ListView(
            padding: EdgeInsets.all(20.r),
            shrinkWrap: true,
            children: [
              Icon(Icons.verified_rounded, color: colors.primary, size: 48.r),
              SizedBox(height: 12.h),
              Text(
                'Authentication succeeded',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              SizedBox(height: 8.h),
              Text(
                'User data returned by Authentication',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              SizedBox(height: 22.h),
              Card(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 8.h),
                  child: Column(
                    children: [
                      if (user == null)
                        const Padding(
                          padding: EdgeInsets.all(16),
                          child: Text('No user data was passed to this screen.'),
                        )
                      else ...[
                        buildValueRow(context, 'User ID', user!.id),
                        buildValueRow(
                          context,
                          'Account type',
                          user!.isAnonymous ? 'Anonymous' : 'Email account',
                        ),
                        buildValueRow(context, 'Email', user!.email),
                        buildValueRow(
                          context,
                          'Email confirmed at',
                          user!.emailConfirmedAt,
                        ),
                        buildValueRow(context, 'Phone', user!.phone),
                        buildValueRow(
                          context,
                          'Phone confirmed at',
                          user!.phoneConfirmedAt,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              SizedBox(height: 20.h),
              FilledButton.icon(
                onPressed: onLogout,
                icon: const Icon(Icons.logout_rounded),
                label: const Text('Log out'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildValueRow(BuildContext context, String label, String? value) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final String displayValue = value == null || value.trim().isEmpty
        ? '—'
        : value;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 150.w,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: SelectableText(
              displayValue,
              textAlign: TextAlign.end,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}
