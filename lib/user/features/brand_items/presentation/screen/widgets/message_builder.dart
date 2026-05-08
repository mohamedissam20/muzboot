import 'package:flutter/cupertino.dart';
import 'package:shopping/user/core/utils/color_manager.dart';
import 'package:shopping/user/core/utils/text_styles.dart';

class MessageBuilder extends StatelessWidget {
  final String message;
  const MessageBuilder({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                message,
                style: TextStyles.font24Regular(
                  context: context,
                ).copyWith(color: ColorManager.grey(context: context)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
