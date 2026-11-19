import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:shopping/user/core/utils/color_manager.dart';
import 'package:shopping/user/core/utils/text_styles.dart';

class MessageBuilder extends StatelessWidget {
  final String message;
  const MessageBuilder({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.6,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 32.0, horizontal: 16.0),
          child: Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyles.font24Regular(
              context: context,
            ).copyWith(color: ColorManager.grey(context: context)),
          ),
        ),
      ),
    );
  }
}
