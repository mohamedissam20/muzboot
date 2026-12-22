# Router animations

This folder owns route transition decisions and the animation that renders
them. Route paths and the current route pair come from the app router and
`AppNavigatorObserver`; this folder does not own navigation or the route stack.

## How a transition runs

1. A user flow sets one named flag in `RouteAnimationFlagsManager` when it needs
   a special transition.
2. The `AppNavigatorObserver` records ordinary pushes, pops, and replacements
   in `navTracker`. `RouteSessionResetManager.resetTo` records the current and
   destination paths itself because a router-session reset does not produce an
   ordinary push or pop.
3. `RouteAnimationManager` gets the route pair and asks
   `RouteTransitionResolver` for the entering and outgoing offsets.
4. The new page enters using its `animation`. The route underneath moves using
   `secondaryAnimation`. When leaving Splash, `CircularRevealClipper` renders
   the existing circular reveal instead of a slide.
5. A special flag remains active until its route animation completes or is
   dismissed. If `resetTo` replaces the router first, the old animation listener
   is detached while the flag values are kept. The new route then attaches a
   listener to its own animation and clears the flags when that animation ends.

## Transition rules

The resolver starts with the standard horizontal transition: the incoming page
starts at the right edge and the outgoing page moves to the left. It applies
the special rules in order, and the later matching rule sets the final offsets.
The Join Us flag keeps its existing lifetime and controls the opening and
reverse transition while it is active. A matching login/logout transition is
resolved after it, so horizontal logout wins if both flags are active during a
router-session replacement.

The invalid-route-extra guard is a manager-level exception: when it is the
destination, it appears in place without a slide or the Splash reveal. After a
successful logout, it navigates to Register in the current router session, so
the existing login/logout flag lets the guard slide right while Register
enters from the left.

| Condition | Incoming page | Outgoing page |
| --- | --- | --- |
| Opening Register after Welcome OnBoarding completes, while its flag is active | From the bottom | Remains in place |
| Login or logout to Register (except from Remember Me), or to Remember Me; overrides Join Us if both match | From the left | To the right |
| Leaving onboarding for a non-authentication route, unless Guest or login/logout is active | From the bottom | Remains in place |

The authentication route set used by the last rule is Register, Forget
Password, Reset Password, Remember Me, and Verify OTP. Basic Info, location,
the test result, and application routes are outside that set, matching the
existing routing behavior.

After a successful password reset, the existing Register route is revealed
with `popUntil`; there is no dedicated Reset Password-to-Register transition
rule.

## Flags and route-reset behavior

- `isLoginOrLogoutTransition` is set after Register login, OTP verification,
  and logout. It selects the horizontal transition when the destination is
  Register or Remember Me.
- `isGuestTransition` marks successful Guest navigation so the onboarding
  cancellation rule does not change that route's animation.
- `isOpeningRegisterFromOnboarding` marks Register opened after Welcome
  OnBoarding and selects the existing slide-up transition. The host route sets
  the flag because the welcome module does not depend on Authentication.

Do not clear these flags just because a route session is reset. The reset
replaces the old animation object, so the manager detaches the old listener and
preserves the flag values until the new route attaches its own listener. Keep
`transitionDuration` and `reverseTransitionDuration` together in
`RouteAnimationManager` so forward and reverse motion stay synchronized.
