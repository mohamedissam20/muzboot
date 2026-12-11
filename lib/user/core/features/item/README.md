# Shared item feature

`core/features/item/` owns product models and entities shared by Home, Search,
Favorites, Brand Items, Cart, and product-details presentation. Cart-specific
entries and operations remain owned by `features/cart/`.

## Structure

- `data/` and `domain/` contain shared product and review value types.
- `presentation/product_card/` contains the reusable product card.
- `presentation/product_details/` contains the product-details sheet and its
  presentation Cubit.
- `feature_dependency_injection.dart` registers the product-details Cubit.
- `item.dart` is the public feature entry point.

The product-details Cubit delegates cart actions through Cart use cases. The app
registers Cart dependencies before Item dependencies. Existing Cart adapter
endpoints remain unchanged until the server contract is ready.
