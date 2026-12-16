import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:shopping/user/core/components/shared_button.dart';
import 'package:shopping/user/modules/authentication/core/routes/authentication_route_paths.dart';
import 'package:shopping/user/core/utils/text_styles.dart';

class GuestConversationsView extends StatelessWidget {
  const GuestConversationsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'No data to show, please join us',
            style: TextStyles.font24Regular(context: context),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 16.h),
          SharedButton(
            text: 'Join us',
            func: () => context.push(AuthenticationRoutePaths.registerScreen, extra: true),
          ),
        ],
      ),
    );
  }
}
