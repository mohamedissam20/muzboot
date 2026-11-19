import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/core/text_form_fields/shared_field_components.dart';
import '../utils/color_manager.dart';
import '../utils/text_styles.dart';

class NotesOrDescriptionTextField extends StatelessWidget {
  final TextEditingController controller;
  final bool enable;
  final String? label;

  const NotesOrDescriptionTextField({
    super.key,
    required this.controller,
    required this.enable,
    this.label,
  });

  @override
  Widget build(BuildContext navigationContext) {
    return TextField(
      textAlignVertical: SharedFieldComponents.textAlignVertical,
      maxLines: 3,
      style: SharedFieldComponents.fieldStyle(
        context: navigationContext,
        isValidField: true, // Assuming always valid for this simple field
      ),
      enabled: enable,
      cursorColor: SharedFieldComponents.cursorColor(
        context: navigationContext,
      ),
      cursorHeight: SharedFieldComponents.cursorHeight,
      keyboardType: TextInputType.text,
      onTapOutside: (_) {
        FocusScope.of(navigationContext).unfocus();
      },
      onEditingComplete: () {
        FocusScope.of(navigationContext).unfocus();
      },
      controller: controller,
      autofocus: false,
      decoration: SharedFieldComponents.decoration(
        context: navigationContext,
        isValidField: true,
        isEnabled: enable,
        hintText: label,
        hintStyle: TextStyles.font14Regular(context: navigationContext)
            .copyWith(
              color: ColorManager.themeReverseColor(context: navigationContext),
            ),
      ),
    );
  }
}
