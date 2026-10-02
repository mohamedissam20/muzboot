---
trigger: always_on
description: "Flutter UI styling, theme-aware colors, TextStyles, and ScreenUtil."
---

# UI Rules

Use centralized UI abstractions.

## TextStyles

Prefer existing TextStyles helpers.

Example:

TextStyles.font20Bold(
  context: context,
).copyWith(
  color: ColorManager.themeReverseColor(
    context: context,
  ),
)

Do not create arbitrary TextStyle objects when an existing helper is appropriate.

## Colors

Use ColorManager and theme-aware color helpers.
Avoid hardcoded Colors.white/black when an existing theme-aware abstraction is available.

## Responsive dimensions

Use flutter_screenutil:
- `.r`
- `.w`
- `.h`

Examples:
- 10.r
- 100.w
- 50.h

Avoid unnecessary fixed dimensions.

Before creating new text styles, colors, spacing, radii, or reusable widgets, check the existing design system.
