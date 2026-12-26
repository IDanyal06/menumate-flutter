# MenuMate

Week 1 project for the Dawood Tech NextGen App Development Internship.

MenuMate is a restaurant menu and food ordering app built with Flutter and Dart. It displays a local Pakistani menu in PKR (`Rs.`), lets users customize item sizes and add-ons, manage a cart, and place an order with form validation. Theme mode, cart items, and favourites are saved locally on the device using `shared_preferences`.

## Features

- Animated splash screen
- Home screen with search, category filter chips, popular items, and full menu
- Item detail screen with size selection, optional add-ons, and quantity stepper
- Cart using `Provider` (`ChangeNotifier`) with add, update quantity, remove, clear, subtotal, 5% tax, and delivery fee (`Rs. 150`, free for pickup)
- Checkout form with delivery/pickup toggle and validation (name, phone, address)
- Order confirmation screen with order ID and full summary
- Light and dark mode (Material 3) saved locally on device
- Bonus: Favourites screen and Hero animations between list and detail screens
- Responsive layouts for small phones, large phones, and wider screens

## Tech Stack

- Flutter & Dart
- Material 3
- `go_router` for navigation
- `provider` for state management
- `shared_preferences` for saving theme, cart, and favourites
- Local JSON asset (`assets/data/menu.json`)

## Folder Structure

```text
lib/
├── main.dart
├── models/
│   ├── cart_item.dart
│   ├── menu_item.dart
│   └── order.dart
├── providers/
│   ├── cart_provider.dart
│   ├── menu_provider.dart
│   └── theme_provider.dart
├── router/
│   └── app_router.dart
├── screens/
│   ├── cart_screen.dart
│   ├── checkout_screen.dart
│   ├── favourites_screen.dart
│   ├── home_screen.dart
│   ├── item_detail_screen.dart
│   ├── order_confirmation_screen.dart
│   └── splash_screen.dart
├── theme/
│   └── app_theme.dart
└── widgets/
    ├── cart_badge_button.dart
    ├── food_image.dart
    ├── menu_item_card.dart
    └── quantity_stepper.dart
assets/
└── data/
    └── menu.json
```

## Setup & Run

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

To build the release APK:

```bash
flutter build apk --release
```

Output path: `build/app/outputs/flutter-apk/app-release.apk`

## Download APK

Download the latest release APK from [Releases](https://github.com/IDanyal06/menumate-flutter/releases/tag/v1.0.0).

## Screenshots

| Home (Light) | Home (Dark) | Full Menu |
| :---: | :---: | :---: |
| <img src="screenshots/home-light.jpg" width="220" alt="Home Light Mode"> | <img src="screenshots/home-dark.jpg" width="220" alt="Home Dark Mode"> | <img src="screenshots/full-menu.jpg" width="220" alt="Full Menu"> |

| Item Detail | Cart | Favourites |
| :---: | :---: | :---: |
| <img src="screenshots/item-detail.jpg" width="220" alt="Item Detail"> | <img src="screenshots/cart.jpg" width="220" alt="Cart"> | <img src="screenshots/favourites.jpg" width="220" alt="Favourites"> |

| Checkout | Checkout (Filled) | Order Confirmed |
| :---: | :---: | :---: |
| <img src="screenshots/checkout-empty.jpg" width="220" alt="Checkout Form"> | <img src="screenshots/checkout-filled.jpg" width="220" alt="Checkout Filled"> | <img src="screenshots/order-confirmed.jpg" width="220" alt="Order Confirmed"> |

## Demo Video

Check the attached `Demo.mp4` in the [v1.0.0 Release](https://github.com/IDanyal06/menumate-flutter/releases/tag/v1.0.0).
