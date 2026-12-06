<img src="poster.png" alt="Campus Carpool">

# Campus Carpool

Students post the trips they are already making, and anyone heading the same way books a seat and splits the fare.

![Flutter](https://img.shields.io/badge/Flutter-3.47-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.13-0175C2?logo=dart&logoColor=white)
![Material 3](https://img.shields.io/badge/Material%203-1B6B4A)
![Platform](https://img.shields.io/badge/Android-APK-3DDC84?logo=android&logoColor=white)

[Demo](#demo) · [Features](#features) · [Screenshots](#screenshots) · [Download](#download) · [How it is built](#how-it-is-built) · [Run it yourself](#run-it-yourself)

---

## Demo

<p align="center">
  <img src="demo.gif" width="280" alt="Campus Carpool walkthrough">
</p>

One run through the app: create an account as a driver, browse the rides other students posted, open one and book two seats, publish a ride of your own, then check My trips and your profile.

---

## The problem

Getting to AUCA Gishushu in the morning means a crowded bus or a taxi fare nobody wants to pay alone. Meanwhile half-empty cars make the same trip every day. Campus Carpool puts those two groups in front of each other.

## Features

**Accounts**
- Sign up as a passenger, or as a driver who can also ride
- Your name, email and phone, kept on the device
- The app remembers you between launches

**Offering a ride**
- Publish a trip with a start, a destination, a date, a time, seats and a price
- Add a note so passengers know the car and the meeting point
- Cancel a ride, with a warning when seats are already booked

**Finding a ride**
- A board of upcoming rides, soonest first, with the full ones filtered out
- Search by where you are leaving from and where you are going
- Open a ride to see the driver, the phone number, the note and the exact time

**Booking**
- Take one to four seats and see the total fare before you confirm
- Seats left update straight away, and a full ride stops taking bookings
- Give a seat back, and it returns to the pool

**My trips**
- Two tabs: the rides you drive, and the rides you ride on
- Drivers see how many seats have gone

## Screenshots

<img src="screenshots/01-sign-in.png" width="200"> <img src="screenshots/02-find-a-ride.png" width="200"> <img src="screenshots/03-ride-details.png" width="200">

<img src="screenshots/04-offer-a-ride.png" width="200"> <img src="screenshots/05-my-trips.png" width="200"> <img src="screenshots/06-profile.png" width="200">

## Download

[**Download the APK**](https://github.com/ishimwemireille/campus_carpool/releases/latest)

Android 5.0 or newer. Allow installing from unknown sources, then open the file.

## How it is built

| Layer | What is in it |
| --- | --- |
| `lib/models/` | `AppUser`, `Ride`, `Booking`. Plain Dart classes with `toJson` and `fromJson`. |
| `lib/services/` | `Store`, a `ChangeNotifier` holding every ride, booking and account. |
| `lib/screens/` | One file per screen: sign in, the ride board, ride details, offer a ride, my trips, profile. |
| `lib/widgets/` | `RideCard` and `EmptyState`, reused by every list. |
| `lib/theme.dart` | One seed colour, from which Material 3 builds the palette. |

**State management.** `Store` extends `ChangeNotifier` and is the single source of truth. `main.dart` wraps the app in a `ListenableBuilder`, so a change in one tab is visible in the others without any screen keeping its own copy of the data.

**Storage.** Rides, bookings and accounts are encoded as JSON and written to `shared_preferences`, so the list survives closing the app. There is no server: the app runs entirely on the phone, which keeps it usable with no data bundle. Moving the same `Store` onto a REST or Firebase backend would touch only `lib/services/`.

**Rules the app enforces.** A ride cannot start and end in the same place, a departure cannot be in the past, a price must be a number, a booking cannot exceed the free seats, and the same person cannot book one ride twice.

```
lib/
├── main.dart            app, routing and the bottom tabs
├── theme.dart           colours, cards, buttons, inputs
├── models/              user, ride, booking
├── services/store.dart  the data and the rules
├── screens/             six screens
└── widgets/             the pieces the screens share
```

## Run it yourself

Flutter 3.27 or newer, and an Android emulator or phone.

```bash
git clone https://github.com/ishimwemireille/campus_carpool.git
cd campus_carpool
flutter pub get
flutter run
```

Build the APK yourself:

```bash
flutter build apk --release
```

It lands in `build/app/outputs/flutter-apk/app-release.apk`.

Nothing to configure first. The app ships with three example rides so a fresh install is not an empty screen.

## Author

**Ishimwe Mireille** · Student ID 26828
