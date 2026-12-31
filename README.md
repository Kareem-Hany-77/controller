# PS Cafe

**Book your PlayStation in seconds.**

PS Cafe is a Flutter app for an online PlayStation cafe. Customers book a PS4 or PS5 by date, start time and number of hours, choose how many controllers they need, and get a QR code for the booking. The admin receives the bookings, accepts or rejects them, scans the QR code when the customer arrives, and manages the consoles and prices.

---

## Features

### Customer

- Register and log in with a phone number and password
- Browse the consoles and filter them by **All / PS5 / PS4 / VIP**
- See if a console is **Free now** or **Busy until** a time
- Pick a date, a start time and the number of hours
- Choose **1 to 4 controllers** (every extra controller adds to the price)
- Choose the **VIP room with AC** when the console is a VIP one
- Double booking is blocked automatically
- Get a ticket with a **QR code** for every booking
- See upcoming and past bookings, with their status
- Cancel the next booking before it starts
- See the total hours played and the number of bookings

### Admin

- See all bookings, with a **new bookings** badge and today's numbers (New, Today, Hours)
- Filter bookings by today, date or status
- **Accept or reject** new bookings
- Edit or delete any booking (the price is recalculated automatically)
- **Scan the booking QR code** and check the customer in
- Add and edit consoles, and hide or show them for customers
- Edit the prices of PS4, PS5, extra controller and VIP

---

## How a booking works

1. The customer chooses a console, a date, a start time and the number of hours.
2. The app shows which hours are free for that console.
3. The customer chooses 1 to 4 controllers (and the VIP room if the console is VIP). The price is calculated.
4. The customer confirms. A **Pending** booking and its QR code are created.
5. The admin accepts the booking (**Confirmed**) or rejects it (**Cancelled**).
6. At the cafe, the admin scans the QR code and checks the customer in.
7. When the session ends, the booking becomes **Done** and its hours are added to the customer's total.

Booking statuses: `Pending`, `Confirmed`, `Done`, `Cancelled`.

---

## Price

The admin sets all prices (in EGP per hour).

```
Price = (PS price per hour
         + extra controller price x (controllers - 1)
         + VIP price if VIP) x hours
```

Example: PS5 = 60, extra controller = 10, VIP = 20. A 2 hour booking with 2 controllers in the VIP room costs `(60 + 10 + 20) x 2 = 180 EGP`.

New prices apply to **new bookings only**. Old bookings keep the price they were saved with.

---

## Class structure

`User` and `Admin` both inherit from `Account`, so login is written once.

| Class | Main data | Main methods |
| --- | --- | --- |
| **Account** | name, phone, password, role, totalHours | login(), logout() |
| **User** | inherits Account | checkAvailability(), bookPS(), chooseControllers(), chooseVIP(), myBookings(), cancelBooking(), getTotalHours() |
| **Admin** | inherits Account | receiveBookings(), editBooking(), deleteBooking(), scanQR(), editPS(), editPrices() |
| **Console (PS)** | id, type (PS4 / PS5), isVIP, status | isFree(date, time, hours) |
| **Booking** | id, user, console, date, startTime, hours, controllers (1-4), price, status, qrCode | calculatePrice(), generateQR() |
| **Prices** | PS4 price, PS5 price, extra controller price, VIP price | set by the Admin |

---

## Project structure

```
lib/
  model/      Data classes (account, console, booking, prices)
  service/    Logic and data handling
  widgets/    Reusable UI parts
  screens/    App screens (customer and admin)
```

---

## Getting started

### Requirements

- [Flutter SDK](https://docs.flutter.dev/get-started/install)
- Android SDK (to build the APK)

### Run the app

```bash
git clone https://github.com/Kareem-Hany-77/controller.git
cd controller
flutter pub get
flutter run
```

### Build the APK

1. Open `android/gradle.properties` and add this line at the end:

   ```
   kotlin.incremental=false
   ```

2. Build:

   ```bash
   flutter clean
   flutter pub get
   flutter build apk --release
   ```

3. The APK is created here:

   ```
   build/app/outputs/flutter-apk/app-release.apk
   ```

---

## Default admin

| Phone | Password |
| --- | --- |
| `01000000000` | `admin123` |

Customers register inside the app. Change the admin password before using the app in a real cafe.

---

## Design

| Color | Hex | Use |
| --- | --- | --- |
| Ink | `#0B0C15` | Background |
| Card | `#151729` | Cards |
| Off-white | `#F4F1EA` | Text and the ticket |
| Magenta | `#FF3DC8` | Main action |
| Cyan | `#05D9E8` | Free, info and secondary |

Fonts: **Space Grotesk** (bold titles) and **Inter** (text).
