# Project instructions

Before changing a feature, inspect its existing implementation and follow the project's established conventions in `docs/DEVELOPMENT_STANDARDS.md` and the applicable `.agents/rules/` files.

For a feature the user explicitly selects, follow `docs/FEATURE_PACKAGE_WORKFLOW.md`. That workflow is the user's default for reusable feature work and takes precedence over generic preferences for fewer layers: create the expected Clean Architecture seams and integration/export points, keeping pass-through implementations small. Group handlers, views, and states by coherent functional cluster rather than by individual control.

Work only on the feature currently selected by the user. Respect feature-specific constraints on external services, endpoints, credentials, live data, and connected devices. After each of the three workflow stages, report concrete changes, evidence, limitations, and remaining actions.
