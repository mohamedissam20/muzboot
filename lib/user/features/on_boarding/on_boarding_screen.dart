import 'package:go_router/go_router.dart';
import 'package:shopping/user/core/utils/constants.dart';
import 'package:flutter/material.dart';
import 'package:shopping/user/core/router/routes.dart';

class OnBoardingScreen extends StatelessWidget {
  const OnBoardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(0),
        child: AppBar(
          surfaceTintColor: Colors.transparent,
          elevation: 0,
        ),
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            MaterialButton(
              onPressed: (){
                Constants.cacheHelper.saveData(key: "onBoardingSkip", value: true);
                context.replace(Routes.registerScreen);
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