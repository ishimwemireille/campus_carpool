<img src="poster.png" alt="Campus Carpool">

# Campus Carpool — Share the Ride, Split the Fare

A Flutter app that puts students who drive to campus in front of students who need a lift, so a half-empty car becomes a cheaper trip for everyone.

> *Fewer empty seats. Smaller fares. Same journey.*

[![Flutter](https://img.shields.io/badge/FLUTTER-3.47-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/DART-3.13-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)
[![ChangeNotifier](https://img.shields.io/badge/CHANGENOTIFIER-1B6B4A?style=for-the-badge)](https://api.flutter.dev/flutter/foundation/ChangeNotifier-class.html)
[![SharedPreferences](https://img.shields.io/badge/SHARED_PREFS-2.3-4ECDC4?style=for-the-badge)](https://pub.dev/packages/shared_preferences)
[![Android](https://img.shields.io/badge/ANDROID-APK-3DDC84?style=for-the-badge&logo=android&logoColor=white)](https://github.com/ishimwemireille/campus_carpool/releases/latest)

[Highlights](#-project-highlights) · [Demo](#-video-demonstration) · [Download](#-download-for-android) · [Screenshots](#-application-screenshots) · [Architecture](#-architecture-overview) · [Run it](#-getting-started)

---

## 🚀 Project Highlights

- **Post a Trip You Are Already Making:** A driver publishes a route, a date, a time, the number of free seats and a price per seat.
- **Browse What Is Leaving Soon:** The board lists upcoming rides, soonest first, and hides the ones that are already full.
- **Search by Route:** Filter by where you are leaving from and where you are going, with a live count of matches.
- **Book One to Four Seats:** The total fare is shown on the button before you confirm anything.
- **Live Seat Counts:** Free seats drop the moment a booking is made, and a full ride stops accepting passengers.
- **Release a Seat:** Give a booked seat back and it returns to the pool immediately.
- **Cancel a Ride:** Drivers can pull a ride, and are warned first when passengers have already booked.
- **Two Sides of One Trip:** My trips splits into the rides you drive and the rides you ride on.
- **Driver and Passenger in One Account:** Offering a ride never stops you booking someone else's.
- **Contact Details Where They Matter:** The driver's name and phone number sit on the ride, so arranging a pickup is one tap away.
- **Rules That Refuse Bad Data:** No past departures, no same-place routes, no non-numeric prices, no double bookings, no overbooking.
- **Works With No Signal:** Every ride, booking and account is stored on the phone, so the app opens and works without a data bundle.
- **Nothing Is Lost on Close:** State is written to disk, so the list survives quitting the app.

## 🎬 Video Demonstration

A full run through the app, from an empty install to a booked seat and a published ride.

<p align="center">
  <a href="https://www.youtube.com/watch?v=AQT_VBF8XuE">
    <img src="thumbnail.png" width="720" alt="Watch the Campus Carpool demo">
  </a>
</p>

<p align="center">
  <a href="https://www.youtube.com/watch?v=AQT_VBF8XuE">
    <img src="https://img.shields.io/badge/▶_WATCH_THE_DEMO-FF0000?style=for-the-badge&logo=youtube&logoColor=white" alt="Watch on YouTube">
  </a>
</p>

*The walkthrough covers creating a driver account, searching the board by route, opening a ride, booking two seats, publishing a ride of your own, and the My trips and Profile screens.*

<details>
<summary>Prefer not to leave the page? Watch it here</summary>

<p align="center">
  <img src="demo.gif" width="280" alt="Campus Carpool walkthrough">
</p>

</details>

## 📱 Download for Android

| 📲 Scan to install | 💫 Direct download |
| :---: | :--- |
| <img src="https://api.qrserver.com/v1/create-qr-code/?size=170x170&data=https://github.com/ishimwemireille/campus_carpool/releases/latest" width="170" alt="QR code to the latest release"> | **[Download Campus Carpool v1.0.0 APK](https://github.com/ishimwemireille/campus_carpool/releases/latest)**<br><br>🚀 *No account or server needed*<br>Requires Android 5.0 or newer |
| *Point your camera at the code* | *Served from GitHub Releases* |

Allow installing from unknown sources when Android asks, then open the downloaded file.

## 📸 Application Screenshots

### 🔑 Getting In

| Sign up | Find a ride |
|---|---|
| <img src="screenshots/01-sign-in.png" width="240"> | <img src="screenshots/02-find-a-ride.png" width="240"> |
| One screen handles signing in and creating an account | Upcoming rides, soonest first, full ones hidden |

### 🚗 Booking a Seat

| Ride details | Offer a ride |
|---|---|
| <img src="screenshots/03-ride-details.png" width="240"> | <img src="screenshots/04-offer-a-ride.png" width="240"> |
| The driver, the phone number, the note and the fare | Route, date, time, seats and price in one form |

### 🎟 Keeping Track

| My trips | Profile |
|---|---|
| <img src="screenshots/05-my-trips.png" width="240"> | <img src="screenshots/06-profile.png" width="240"> |
| Split into the rides you drive and the ones you ride | Your details and a count of both kinds of trip |

## 🧩 Architecture Overview

Campus Carpool is a local-first Flutter app. One object owns the data, the screens only draw it, and nothing is duplicated between tabs.

| Layer | Responsibility | Implementation |
|---|---|---|
| Entry | App setup, theme and the bottom tabs | `lib/main.dart` |
| Theme | Colours, cards, inputs and buttons from one seed colour | `lib/theme.dart` |
| Models | Users, rides and bookings, with JSON in and out | `lib/models/` |
| State and Data | The single source of truth, and the rules it enforces | `lib/services/store.dart` |
| Screens | One file per screen, six in total | `lib/screens/` |
| Widgets | The ride card and empty state every list reuses | `lib/widgets/` |

### Application Data Flow

```mermaid
graph TD
    classDef user fill:#F5F7F6,stroke:#1D1D1F,stroke-width:2px,color:#000;
    classDef ui fill:#1B6B4A,stroke:#0E1F18,stroke-width:2px,color:#fff;
    classDef state fill:#6EE7B0,stroke:#0E1F18,stroke-width:2px,color:#000;
    classDef rules fill:#54C5F8,stroke:#0E1F18,stroke-width:2px,color:#000;
    classDef disk fill:#757575,stroke:#0E1F18,stroke-width:2px,color:#fff;

    User([Student]):::user -->|Taps, types| UI[Screens<br/>Find a ride · My trips · Profile]:::ui

    UI -->|Calls a method| Store[Store<br/>ChangeNotifier]:::state
    Store -->|notifyListeners| Rebuild[ListenableBuilder<br/>rebuilds every screen]:::ui
    Rebuild --> UI

    Store -->|Checks first| Rules{Is it allowed?}:::rules
    Rules -->|No| Message[Error message<br/>nothing changes]:::rules
    Rules -->|Yes| Apply[Update rides<br/>and bookings]:::state

    Apply -->|Encodes to JSON| Disk[(SharedPreferences<br/>on the phone)]:::disk
    Disk -.->|Read once at startup| Store
```

### State Management — ChangeNotifier

`Store` extends `ChangeNotifier` and holds every ride, booking and account in the app. `main.dart` wraps the whole app in a single `ListenableBuilder`, so one call to `notifyListeners` redraws whichever screens are showing.

No screen keeps its own copy of the data. That is why booking a seat on the Find a ride tab is already reflected in My trips and on the Profile counters before you get there.

### The Rules the Store Enforces

Every change goes through `Store` first, and it refuses anything that would corrupt the data:

1. A departure time in the past is rejected.
2. A route that starts and ends in the same place is rejected.
3. A price that is not a whole number is rejected.
4. A booking larger than the free seats is rejected, and says how many are left.
5. Booking the same ride twice is rejected.
6. Cancelling a booking returns the seats, and never pushes the count below zero.
7. Cancelling a ride removes its bookings with it, after warning the driver.

Each of these returns a message the screen shows, rather than failing silently.

## 🛠 Technology Stack

| Category | Technology |
|---|---|
| Framework | Flutter |
| Programming Language | Dart |
| State Management | ChangeNotifier and ListenableBuilder |
| Local Storage | SharedPreferences, as JSON |
| Date and Time Formatting | intl |
| Design | Theme built from a single seed colour |
| Target Platform | Android, built as an APK |
| Code Quality | Flutter Lints, clean analyzer |

## 📂 Project Folder Structure

```text
campus_carpool/
│
├── android/
├── screenshots/
│
├── lib/
│   ├── models/
│   │   ├── app_user.dart        a driver or a passenger
│   │   ├── ride.dart            a trip on the board
│   │   └── booking.dart         a seat taken on a ride
│   │
│   ├── services/
│   │   └── store.dart           the data, the rules, the persistence
│   │
│   ├── screens/
│   │   ├── login_screen.dart
│   │   ├── home_screen.dart
│   │   ├── ride_details_screen.dart
│   │   ├── offer_ride_screen.dart
│   │   ├── my_trips_screen.dart
│   │   └── profile_screen.dart
│   │
│   ├── widgets/
│   │   ├── ride_card.dart       one ride, as a row
│   │   └── empty_state.dart     shown wherever a list is empty
│   │
│   ├── theme.dart
│   └── main.dart
│
├── poster.png
├── demo.gif
├── pubspec.yaml
└── README.md
```

## ✅ Features in Detail

| Feature | Details |
|---|---|
| Accounts | Create an account as a passenger, or as a driver who can also ride. The app remembers you between launches. |
| Offering a Ride | Publish a route with a date, a time, one to six seats, a price per seat and an optional note about the car and meeting point. |
| Finding a Ride | A board of upcoming rides with free seats, sorted by departure, excluding your own. |
| Searching | Filter the board by starting point and destination, with a live count of how many rides match. |
| Ride Details | Full route, departure, seats free out of total, fare per seat, driver name, phone number and note. |
| Booking | Take one to four seats and see the total fare before confirming. |
| Seat Accounting | Seats free update instantly, and a full ride refuses new bookings. |
| Releasing a Seat | Cancel your booking and the seats go back to the ride. |
| Cancelling a Ride | Drivers can remove a ride, with a warning showing how many seats are already booked. |
| My Trips | Driving and Riding tabs, each listing the relevant rides with their actions. |
| Profile | Your name, role, email, phone, rides offered and seats booked, plus sign out. |
| Empty States | Every list that can be empty explains what to do instead of showing a blank screen. |
| Offline | No network calls at all. The app is fully usable with no connection. |

## 🔧 Getting Started

### Prerequisites

- Flutter SDK 3.27 or newer
- Dart SDK 3.6 or newer
- Android Studio or VS Code, with the Flutter and Dart plugins
- An Android emulator, or a phone with USB debugging on

### Installation

**1. Clone the repository**

```bash
git clone https://github.com/ishimwemireille/campus_carpool.git
cd campus_carpool
```

**2. Install dependencies**

```bash
flutter pub get
```

**3. Run the app**

```bash
flutter run
```

**4. Build the release APK**

```bash
flutter build apk --release
```

The file lands at `build/app/outputs/flutter-apk/app-release.apk`.

### Nothing to configure first

There is no backend, no API key and no configuration file. The app ships with three example rides from other drivers, so a fresh install opens onto a working board rather than an empty screen.

## 🧪 Verifying It Works

The analyzer runs clean:

```bash
flutter analyze
```

Worth checking by hand:

- Create an account with the driver switch on, then with it off.
- Search for a place that exists, and one that does not.
- Book two seats and watch the count fall on the board.
- Try to book the same ride twice.
- Try a departure time earlier than now.
- Publish a ride, then cancel it from My trips.
- Close the app completely and reopen it, and confirm the list survived.

## 💾 Persistence Strategy

Campus Carpool stores everything on the device and nothing on a server.

Rides, bookings and accounts are each encoded as a JSON list and written to `SharedPreferences` whenever they change. On startup `Store.load()` reads them back, restores the signed-in user, and seeds the three example rides only when the ride list is empty.

The trade-off is deliberate. Students on a prepaid bundle can open the app and plan a trip with no connection and no cost. The cost is that rides do not yet travel between phones.

**Moving to a backend** would touch one file. Screens call `Store` and never touch storage, so swapping the SharedPreferences reads and writes inside `lib/services/store.dart` for REST or Firestore calls would leave all six screens unchanged.

## 🗺 Roadmap

- A shared backend so rides from other students appear on your phone
- Push notifications when a passenger books or a driver cancels
- A map picker for pickup points instead of typed place names
- Ratings after a completed trip

## 👤 Author

**Ishimwe Mireille**
Student ID 26828
