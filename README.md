# Hala Flowers

A Flutter flower-shop application for the Mobile Application Development course.
The customer can browse a flower catalogue, check sample availability and prices,
learn about flower care, build a persistent shopping cart and request an order
from the shop through WhatsApp.

## Run (computer)

1. Extract the ZIP to a normal folder. Open the inner `Hala_Flowers` folder in Android Studio.
2. Open its Terminal (the same folder that contains pubspec.yaml).
3. Run:
   ```
   flutter pub get
   flutter run -d web-server --web-hostname 127.0.0.1 --web-port 8765
   ```
   Alternatively double-click RUN_ON_COMPUTER.bat on Windows. It opens the
   ordinary browser at http://127.0.0.1:8765 using Flutter's web server.
4. Open http://127.0.0.1:8765 in your usual Chrome browser. Keep the terminal open. For persistent browser storage, keep the same
   browser and address/port. On the web, use only one application tab.
   The first build may take a few minutes.

## Run (Android phone)

Connect a phone with USB debugging enabled. Accept the authorization prompt on the
phone, select it in Android Studio and press Run. Or run `flutter devices`, then
`flutter run -d DEVICE_ID`. Install the requested Android SDK/NDK in SDK Manager
if Gradle reports a missing version. Flutter web does not need the Android NDK.

## Implementation

- **lib/flower.dart:** Flower class, constructor, attributes, getter and a list of 40 catalogue entries; 20 available and 20 not available. Prices are 3,000–7,000 IQD per stem. Values are examples set for coursework, not a live inventory.
- **lib/api.dart:** GET request to Wikipedia's MediaWiki API using http, async/await and jsonDecode. It extracts the actual article title, extract and reference thumbnail. Search results are informational, not proof of availability. The API needs internet; a photo is shown when supplied by the API.
- **lib/database.dart:** SQLite cart with name, price and quantity. The app inserts a row, updates quantity, reads stored rows, and deletes items. A new database version/name starts a new cart; previous app data is not removed. On Android the sqflite plugin is used; in the browser SQLite uses WebAssembly and IndexedDB storage.
- **lib/main.dart:** MaterialApp, Scaffold, stateful/stateless widgets, setState, cards, lists, text fields, navigation, cart subtotal, and external contact buttons. The cart is read from SQLite, not a fake order screen.
- **lib/database_platform*.dart:** Small platform setup for SQLite. The web version uses the page-local SQLite WASM implementation (one tab at a time).
- **assets/**: 40 individual flower reference images and a distinct cover bouquet. See IMAGE_CREDITS.md for authors and licenses. The four original generated bouquet illustrations remain.
- **web/**: WebAssembly needed by the browser SQLite implementation.

## Requesting a real order

Select an available flower, open its details, tap Add to cart, and View cart.
Change quantities and review the subtotal. Enter name, phone, and delivery
address (or select Pickup). Request order via WhatsApp opens a PRE-FILLED
MESSAGE. The customer reviews and presses Send. The shop confirms inventory,
delivery fee, payment options and order. No online payment is processed by this app.
The cart remains stored until the customer removes items; opening WhatsApp
does not confirm an order. Customer details are included in the draft only
and are not saved in the database.

Care, seasons and approximate vase life are general florist guidance, not
guarantees. Images are reference photos, not evidence of real shop stock.
Additional Wikipedia results may have no image or an imperfect title match.
No secret API key is required.

## Evaluation

The assignment requires database integration, real external API integration,
meaningful OOP, a usable interface, and independent technical understanding.
The student should be able to explain and modify the code, especially the
Flower constructor/getter, async API JSON response, setState, Navigator,
SQLite add/update/delete/query and the cart total loop. Additional libraries
support the required real database and external links. Submit the complete
source, assets and this README through GitHub as required by the instructor.
