---
trigger: always_on
description: "go_router, navigation tracking, StatefulShellRoute, observers, and custom transitions."
---

# Navigation Rules

Use go_router.

Preserve the existing routing architecture, including when present:
- root navigator
- StatefulShellRoute
- branches
- goBranch
- route observers
- page keys
- matchedLocation
- CustomTransitionPage
- transitionDuration
- push/pop/replace
- navigation history
- NavTracker

## Navigation tracking

Treat branch switches according to the project's established path-transition model. Do not invent a separate branch event if the project intentionally treats branch changes as normal path changes.

Preserve established fromPath/toPath, track, trackPop, and reset semantics unless explicitly changing them.

## Custom animations

Before modifying an animation bug, trace:

User action
→ callback
→ Cubit
→ state
→ BlocListener
→ router
→ observer
→ NavTracker
→ CustomTransitionPage
→ transitionsBuilder
→ animation flags
→ animation completion
→ flag reset

Do not change navigation flags blindly.
Preserve special cases unless there is a demonstrated reason to remove them.
