# Tezkor Himoya — iOS (App Store)

Flutter ilova. App Store'dagi «LexGo — yuridik yordam» ilovasining yangilanishi.

| | |
|---|---|
| Bundle ID | `org.cognilabs.lexgo` |
| Live Activity | `org.cognilabs.lexgo.LiveActivity` |
| Version | 2.0.0 (100) |
| Backend | `https://lexgo.api.cognilabs.org` |
| Flutter | 3.50 / Dart 3.14 |
| iOS | 15.0+ (iPhone, iPad) |

## Build

```bash
flutter pub get
cd ios && pod install && cd ..
open ios/Runner.xcworkspace
```

Xcode → Runner va TezkorLiveActivity → Signing & Capabilities → Team: DIGIKO MCHJ.

```bash
flutter build ipa --release
open build/ios/archive/Runner.xcarchive
```

Organizer → Distribute App → App Store Connect → Upload.

Har yangi yuklashda build raqamini oshiring (`pubspec.yaml` → `version: 2.0.0+101`).
