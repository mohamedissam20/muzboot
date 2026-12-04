import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/core/router/routes.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:go_router/go_router.dart';

class OnBoardingScreen extends StatelessWidget {
  const OnBoardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(0),
        child: AppBar(surfaceTintColor: Colors.transparent, elevation: 0),
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            MaterialButton(
              onPressed: () {
                AppConstants.cacheHelper.saveData(
                  key: "onBoardingSkip",
                  value: true,
                );
                context.go(Routes.authenticationScreen);
              },
              color: Colors.green,
              minWidth: 30,
              child: Text("on boarding skip"),
            ),
          ],
        ),
      ),
    );
  }
}
