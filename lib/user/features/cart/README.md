# Cart feature

`cart/` owns cart entries, cart persistence adapters, cart use cases, and the
cart screen. The reusable item component requests cart operations through these
use cases.

## Structure

- `data/`: cart DTO, remote data-source contract and adapter, repository
  implementation.
- `domain/`: cart entities, repository contract, and cart use cases.
- `presentation/`: cart screen and its Cubit/state.
- `feature_dependency_injection.dart`: Cart dependency registration.
- `cart.dart`: public feature entry point and layer exports.

## Integration

The host app must register its shared `DioHelper` and
`SharedRepositoryImplementationMethods` before resolving Cart dependencies.
Call `registerCartFeatureDependencies` before
`registerItemFeatureDependencies`; the item-details Cubit consumes Cart use
cases. Both functions are composed by the user app's central `init()` function.

Cart's current remote adapter still contains the existing endpoint strings and
request format. They were retained as requested. Replace that adapter and the
repository/use-case behavior when the server contract is ready; the presentation
flow can continue to depend on Cart use cases.
