import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/features/authentication/register/presentation/controller/register_states.dart';

class EmailPhoneSwitcher extends StatelessWidget {
  final RegistrationIdentifier selectedIdentifier;
  final ValueChanged<RegistrationIdentifier> onChanged;
  final String semanticsLabel;
  final bool isEnabled;

  const EmailPhoneSwitcher({
    super.key,
    required this.selectedIdentifier,
    required this.onChanged,
    required this.semanticsLabel,
    required this.isEnabled,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Semantics(
      label: semanticsLabel,
      child: Container(
        padding: EdgeInsets.all(4.r),
        decoration: BoxDecoration(
          color: colors.surfaceContainerHigh.withValues(alpha: 0.72),
          borderRadius: BorderRadius.circular(15.r),
          border: Border.all(color: colors.outlineVariant),
        ),
        child: Row(
          children: [
            EmailPhoneSwitcherOption(
              identifier: RegistrationIdentifier.email,
              selectedIdentifier: selectedIdentifier,
              isEnabled: isEnabled,
              onTap: () => onChanged(RegistrationIdentifier.email),
            ),
            EmailPhoneSwitcherOption(
              identifier: RegistrationIdentifier.phone,
              selectedIdentifier: selectedIdentifier,
              isEnabled: isEnabled,
              onTap: () => onChanged(RegistrationIdentifier.phone),
            ),
          ],
        ),
      ),
    );
  }
}

class EmailPhoneSwitcherOption extends StatelessWidget {
  final RegistrationIdentifier identifier;
  final RegistrationIdentifier selectedIdentifier;
  final bool isEnabled;
  final VoidCallback onTap;

  const EmailPhoneSwitcherOption({
    super.key,
    required this.identifier,
    required this.selectedIdentifier,
    required this.isEnabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final bool isSelected = identifier == selectedIdentifier;
    final String label = identifier == RegistrationIdentifier.email
        ? 'Email'
        : 'Phone';
    final IconData icon = identifier == RegistrationIdentifier.email
        ? Icons.email_outlined
        : Icons.phone_iphone_rounded;

    return Expanded(
      child: Semantics(
        button: true,
        selected: isSelected,
        enabled: isEnabled,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            color: isSelected
                ? colors.surfaceContainerLowest
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12.r),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: colors.shadow.withValues(alpha: 0.07),
                      blurRadius: 8.r,
                      offset: Offset(0, 2.r),
                    ),
                  ]
                : null,
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: isEnabled ? onTap : null,
              borderRadius: BorderRadius.circular(12.r),
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 8.w),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      icon,
                      size: 17.r,
                      color: isSelected
                          ? colors.primary
                          : colors.onSurfaceVariant,
                    ),
                    SizedBox(width: 7.w),
                    Text(
                      label,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: isSelected
                            ? colors.onSurface
                            : colors.onSurfaceVariant,
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
