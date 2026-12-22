# Router animations

This folder owns route transition decisions and the animation that renders
them. Route paths and the current route pair come from the app router and
`AppNavigatorObserver`; this folder does not own navigation or the route stack.

## How a transition runs

1. A user flow sets a clearly named flag in `RouteAnimationFlagsManager` when
   it needs a special transition.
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
The guest-mode Register flag keeps its existing lifetime and controls the
opening and reverse transition while it is active. A matching successful
authentication transition is resolved after it, so its horizontal movement
wins if both flags are active during a router-session replacement.

The invalid-route-extra guard is a manager-level exception: when it is the
destination, it appears in place without a slide or the Splash reveal. After a
successful logout, it navigates to Register in the current router session, so
the existing login/logout flag lets the guard slide right while Register
enters from the left.

| Condition | Incoming page | Outgoing page |
| --- | --- | --- |
| Opening Register in guest mode, while its flag is active | From the bottom | Remains in place |
| Authentication/logout transition to Register from an application route, or to Remember Me; Register opened from a startup or Authentication route skips this motion | From the left | To the right |
| Leaving Welcome OnBoarding for an application route, unless guest or successful authentication navigation is active | From the bottom | Remains in place |

`AuthenticationRoutePaths.authenticationRoutePathsForRegisterLogoutDetection`
lists Authentication paths used to distinguish normal Register navigation from
logout. The resolver checks the source path before applying the horizontal
Register transition. Splash and Welcome OnBoarding paths are checked separately
so each module continues to own its route path.

After a successful password reset, the existing Register route is revealed
with `popUntil`; there is no dedicated Reset Password-to-Register transition
rule.

## Flags and route-reset behavior

- `isNavigatingAfterSuccessfulAuthentication` is set after successful Register
  login or OTP verification. It selects the horizontal transition when the
  destination is Register or Remember Me and prevents the Welcome OnBoarding
  transition from overriding navigation after authentication.
- `isNavigatingToAppAsGuest` is set after Guest succeeds and the app opens its
  Home route. It prevents the Welcome OnBoarding transition from overriding
  that guest navigation.
- `isOpeningRegisterInGuestMode` is set by the Authentication Register route
  when its `guestMode` argument is `true`. It makes Register enter from the
  bottom while the current page stays still.

Do not clear these flags just because a route session is reset. The reset
replaces the old animation object, so the manager detaches the old listener and
preserves the flag values until the new route attaches its own listener. Keep
`transitionDuration` and `reverseTransitionDuration` together in
`RouteAnimationManager` so forward and reverse motion stay synchronized.
