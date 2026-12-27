# Core components

Reusable presentation components live here. Import `components.dart` for the
public component API, or import a single file when a caller needs only one
component.

## Theme and sizing

Widgets read `Theme.of(context)` and `MediaQuery` directly, so their colors,
type, and accessibility behavior follow the active theme configured by the
host app. The user app currently installs `AppThemes.lightTheme` and
`AppThemes.darkTheme`. Components that use ScreenUtil require the host app to
initialize ScreenUtil before building them, as the app roots already do.

Avoid passing a `ThemeData` or `ColorScheme` into these components. Pass
content, actions, and state that belong to the host workflow.

## Host integration

- Put `FreeDraggableContainer` directly under a `Stack`; `AnimatedPositioned`
  needs that parent. Give its optional controller one mounted owner at a time.
- Give `RouteReturnListener` the host router's `RouteObserver<PageRoute<dynamic>>`
  and register that same observer with the host navigator.
- `AfterLoadingCustomWidget<C, S>` is generic over the host's Cubit and state.
  Supply loading and failure state selectors, plus loading and failure text.
  It owns the shared loading card and retry-only failure card without depending
  on an app-specific state hierarchy.
- `showToast` can receive a `BuildContext` to use the active app theme. Calls
  without a context use `AppThemes.lightTheme` colors because a platform toast
  has no inherited widget context.
- Authentication motion components load named Lottie assets from the host
  asset bundle. Add the selected files to the consuming app's asset manifest.
- `VerificationScreenBody` builds its six OTP fields with `material_ui` and
  uses the shared button. Keep its shared visual components in app Core because
  both Authentication email verification and the separate phone-verification
  flow use this body. Authentication screens import shared visual components
  directly from `authentication_visual_components.dart`.

`components.dart` exports the supported widgets and helpers. Add new shared
components there, and document any host-owned observer, asset, or controller
setup alongside the component.

Depending on which widgets are used, the host also needs `flutter_bloc`,
`flutter_screenutil`, `flutter_animate`, `marquee`, `lottie`,
`fluttertoast`, and `cached_network_image`.

`ImageCarousel` owns its page controller, current image selection, and temporary
navigation controls. It reads colors from the active theme, accepts an optional
square dimension, and renders an empty state when its image list is empty.
