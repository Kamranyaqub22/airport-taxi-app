# Airport Taxi Hub — Flutter App + Node.js Backend

A full-featured airport taxi booking app built with **Flutter** (iOS + Android) and a **Node.js** backend API, replicating the core functionality of [airporttaxihub.com](https://airporttaxihub.com).

---

## App Architecture

```
AirportTaxiApp/
├── lib/                          # Flutter app
│   ├── main.dart                 # Entry point
│   ├── core/
│   │   ├── config/app_config.dart  # API keys & settings
│   │   ├── router/app_router.dart  # go_router navigation
│   │   └── theme/app_theme.dart    # Brand colours & typography
│   ├── models/
│   │   └── booking.dart          # Booking model + Hive adapter
│   ├── services/
│   │   ├── fare_calculator_service.dart  # Pricing engine
│   │   └── api_service.dart              # HTTP client (Dio)
│   └── screens/
│       ├── splash/               # Animated splash screen
│       ├── home/                 # Booking form + Google Places
│       ├── vehicle_selection/    # Vehicle cards + fare table
│       ├── passenger_details/    # Passenger info + extras
│       ├── payment/              # Stripe payment sheet
│       ├── confirmation/         # Booking confirmed
│       ├── my_rides/             # Booking history
│       └── tracking/             # Live driver map
├── ios/Runner/Info.plist         # iOS permissions + API key
├── backend/                      # Node.js API
│   ├── server.js                 # Express app
│   ├── routes/
│   │   ├── distance.js           # Google Distance Matrix proxy
│   │   ├── payments.js           # Stripe PaymentIntent + webhook
│   │   └── bookings.js           # CRUD + confirmation emails
│   ├── package.json
│   └── .env.example              # Environment variable template
└── pubspec.yaml                  # Flutter dependencies
```

---

## Booking Flow

```
Home (address + date + passengers)
  ↓
Vehicle Selection (fare table — all 7 vehicle types)
  ↓
Passenger Details (name / email / phone / extras)
  ↓
Payment (Stripe payment sheet)
  ↓
Confirmation (email sent + booking saved locally)
  ↓
Tracking (live Google Map + driver info)
```

---

## Pricing Engine

Reverse-engineered from airporttaxihub.com:

```
fare = (base_rate + distance_miles × £2.80) × vehicle_multiplier
```

| Vehicle              | Base  | Multiplier |
|----------------------|-------|------------|
| Saloon               | £34   | 1.00×      |
| Estate               | £39   | 1.14×      |
| Executive            | £45   | 1.33×      |
| People Carrier       | £45   | 1.33×      |
| Exec People Carrier  | £64   | 1.82×      |
| Minibus 8 Pax        | £67   | 1.87×      |
| Minibus 16 Pax       | £155  | 4.06×      |

All fares are **fixed** — no surge pricing.

---

## Setup (Step by Step)

### Prerequisites
- Flutter 3.19+ (`flutter --version`)
- Dart 3.0+
- Node.js 18+
- Stripe account
- Google Cloud account (Places API + Maps SDK + Distance Matrix)

---

### 1. Get API Keys

#### Google Cloud
1. Go to [console.cloud.google.com](https://console.cloud.google.com)
2. Create a project → Enable these APIs:
   - Maps SDK for iOS
   - Maps SDK for Android
   - Places API (New)
   - Distance Matrix API
3. Create an API key → Restrict by bundle ID for production

#### Stripe
1. Go to [dashboard.stripe.com](https://dashboard.stripe.com)
2. Developers → API Keys
3. Copy **Publishable Key** and **Secret Key**
4. For webhooks: Developers → Webhooks → Add endpoint → copy signing secret

---

### 2. Configure the Flutter App

Edit `lib/core/config/app_config.dart`:

```dart
static const String googleApiKey = 'YOUR_GOOGLE_API_KEY';
static const String stripePublishableKey = 'pk_test_YOUR_KEY';
static const String baseUrl = 'http://localhost:3000/api'; // your backend URL
```

Edit `ios/Runner/Info.plist` — replace `YOUR_GOOGLE_API_KEY`.

Also add to `android/app/src/main/AndroidManifest.xml`:
```xml
<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="YOUR_GOOGLE_API_KEY"/>
```

---

### 3. Start the Backend

```bash
cd backend
cp .env.example .env
# Edit .env and fill in your Stripe + Google + SMTP keys
npm install
npm run dev
```

Backend runs at `http://localhost:3000`

---

### 4. Run the Flutter App

```bash
# Install dependencies
flutter pub get

# Run on iOS simulator
flutter run -d iPhone

# Run on Android emulator
flutter run -d android

# Build iOS release
flutter build ios --release
```

---

### 5. Test Stripe Payments

Use Stripe test cards:
- ✅ Success: `4242 4242 4242 4242` · any future date · any CVC
- ❌ Decline: `4000 0000 0000 0002`
- 🔐 3DS: `4000 0025 0000 3155`

---

## Deployment

### Backend — Railway / Render / Fly.io
```bash
# Set environment variables in your hosting dashboard
# Then push to your Git remote
```

### App — App Store
1. Update `AppConfig.baseUrl` to your production API URL
2. Register app ID at [developer.apple.com](https://developer.apple.com)
3. `flutter build ipa --release`
4. Upload with Transporter or Xcode

---

## Production Upgrades (Recommended)

| Feature | Recommendation |
|---------|---------------|
| Database | Replace in-memory store with **PostgreSQL** (via Prisma) or **MongoDB** |
| Auth | Add **Firebase Auth** or **Supabase Auth** for user accounts |
| Driver App | Build a separate Flutter app for drivers with Firebase Realtime updates |
| Push Notifications | **Firebase Cloud Messaging** for booking updates |
| Flight Tracking | **AviationStack API** to auto-detect delays |
| Admin Dashboard | **Next.js** admin panel to manage bookings & assign drivers |
| Email | Replace nodemailer with **Resend** or **SendGrid** for reliability |

---

## Support

- Email: support@airporttaxihub.com
- Built with Flutter 3, Node.js 20, Stripe, Google APIs
