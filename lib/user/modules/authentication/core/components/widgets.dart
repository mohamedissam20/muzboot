import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/core/components/authentication_visual_components.dart';

/// Compatibility helpers for older authentication widgets. New screens should
/// compose the shared design components directly.
class AuthenticationWidgets {
  static Widget logo({required String lottieName}) =>
      AuthenticationMotionBadge(lottieName: lottieName);

  static Widget title({required BuildContext context, required String text}) =>
      Text(text, style: Theme.of(context).textTheme.headlineSmall);

  static Widget body({required BuildContext context, required String text}) =>
      Text(
        text,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
          height: 1.45,
        ),
      );
}
