# Verification notes

- Dart 3.8.1 parsed/formatted all eight Dart application and test source files.
- Catalogue: 40 distinct item names, 20 marked available, 20 unavailable,
  pricing between IQD 3,000 and IQD 7,000. Every catalogue asset exists.
- Loaded and visually inspected all 41 reference images (including the banner).
- Tested the SQLite cart implementation in a minimal Dart web harness with
  the pinned sqflite_common_ffi_web 1.0.1+1 / SQLite 2.9.4 packages and the same
  packaged sqlite3.wasm. Chrome reported PASS for add twice, quantity update
  and delete. The harness uses sqflite_common directly rather than Flutter's
  sqflite import and replaces Flutter's kIsWeb with the web compilation flag.
- Queried the actual Wikipedia API for Camellia japonica: HTTP 200, article
  text and thumbnail returned. API and thumbnail CORS headers allowed access.
- Full Flutter UI build, Android installation and actual WhatsApp sending
  were not executed in this environment. Run the app locally before submission.
