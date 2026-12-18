import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../shared_field_components.dart';

class LocationNameFormField extends StatelessWidget {
  final TextEditingController controller;
  final bool isEnabled;
  final bool isValidField;
  final ValueChanged<String> onChanged;
  final FocusNode? focusNode;

  const LocationNameFormField({
    super.key,
    required this.controller,
    required this.isEnabled,
    required this.isValidField,
    required this.onChanged,
    this.focusNode,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      focusNode: focusNode,
      enabled: isEnabled,
      textCapitalization: TextCapitalization.words,
      textInputAction: TextInputAction.done,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      style: SharedFieldComponents.fieldStyle(
        context: context,
        isValidField: isValidField,
      ),
      cursorColor: SharedFieldComponents.cursorColor(context: context),
      cursorHeight: SharedFieldComponents.cursorHeight,
      validator: validateLocationName,
      onChanged: onChanged,
      decoration: SharedFieldComponents.decoration(
        context: context,
        isValidField: isValidField,
        isEnabled: isEnabled,
        labelText: 'Location name',
        hintText: 'Home, Work, or another name',
        prefixIcon: Icon(
          Icons.bookmark_outline_rounded,
          size: 18.r,
          color: SharedFieldComponents.iconColor(
            context: context,
            isValidField: isValidField,
          ),
        ),
      ),
    );
  }

  String? validateLocationName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "Location name can't be empty";
    }
    if (value.trim().length > 80) {
      return 'Location name must be 80 characters or fewer';
    }
    return null;
  }
}
