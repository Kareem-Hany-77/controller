<div align="center">

# 🎮 CONTROLLER

### Book your PlayStation in seconds

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-DD2C00?style=for-the-badge&logo=firebase&logoColor=white)
![Android](https://img.shields.io/badge/Android-3DDC84?style=for-the-badge&logo=android&logoColor=white)

**Pick a console. Choose your time. Show your QR. Play.**

[✨ Features](#-features) • [📱 Screens](#-screens) • [🔄 Flow](#-how-a-booking-works) • [🚀 Setup](#-getting-started)

<br>

<img src="docs/screenshots/home.png" width="230" alt="Home screen"> &nbsp; <img src="docs/screenshots/book.png" width="230" alt="Booking screen"> &nbsp; <img src="docs/screenshots/ticket.png" width="230" alt="QR ticket">

</div>

---

## 💡 About

**Controller** is a Flutter app for an online PlayStation cafe. Customers book a PS4 or PS5 by date, start time and hours, choose their controllers and get a QR code. The admin receives bookings, accepts or rejects them, scans the QR code on arrival and manages consoles and prices.

## ✨ Features

<table>
<tr>
<th width="50%">👤 Customer</th>
<th width="50%">🛠️ Admin</th>
</tr>
<tr>
<td valign="top">

- 🔐 Register and log in with phone and password
- 🎯 Filter by **All / PS5 / PS4 / VIP**
- 🟢 See **Free now** or **Busy until**
- 📅 Pick date, start time and hours
- 🎮 Choose **1 to 4 controllers**
- ❄️ **VIP room with AC** on VIP consoles
- 🚫 Double booking blocked automatically
- 🎟️ **QR ticket** for every booking
- 🗂️ Upcoming and past bookings with status
- ❌ Cancel the next booking before it starts
- ⏱️ Total hours played and booking count

</td>
<td valign="top">

- 🔔 **New bookings** badge
- 📊 Today's stats: New, Today, Hours
- 🔍 Filter by today, date or status
- ✅ **Accept or reject** new bookings
- ✏️ Edit or delete bookings, price recalculated
- 📷 **Scan QR** and check customers in
- 🕹️ Add, edit, hide or show consoles
- 💰 Edit PS4, PS5, controller and VIP prices

</td>
</tr>
</table>

## 📱 Screens

> UI designs from the project documentation

<div align="center">

### Customer

<img src="docs/screenshots/login.png" width="230" alt="Login"> &nbsp; <img src="docs/screenshots/profile.png" width="230" alt="Profile">

### Admin

<img src="docs/screenshots/admin-bookings.png" width="230" alt="Bookings"> &nbsp; <img src="docs/screenshots/admin-edit.png" width="230" alt="Edit booking"> &nbsp; <img src="docs/screenshots/admin-scan.png" width="230" alt="Scan QR">

<img src="docs/screenshots/admin-consoles.png" width="230" alt="Consoles"> &nbsp; <img src="docs/screenshots/admin-prices.png" width="230" alt="Prices">

</div>

## 🔄 How a booking works

```mermaid
flowchart LR
    A([Choose console and time]) --> B([Controllers and VIP]) --> C([Confirm])
    C --> D[Pending + QR]
    D --> E{Admin}
    E -->|Accept| F[Confirmed]
    E -->|Reject| X[Cancelled]
    F --> G([Scan at cafe]) --> H[Done: hours added]
```

## 💰 Price

> **Total = (PS price + extra controller price × (controllers − 1) + VIP price if VIP) × hours**

| PS5 | + 1 extra controller | + VIP | × Hours | Total |
|:---:|:---:|:---:|:---:|:---:|
| 60 | 10 | 20 | 2 | **180 EGP** |

Prices are per hour. New prices apply to **new bookings only**.

## 🧩 Class structure

```mermaid
classDiagram
    Account <|-- User
    Account <|-- Admin
    User "1" --> "*" Booking
    Console "1" --> "*" Booking
    class Account { name; phone; password; role; totalHours; login(); logout() }
    class User { checkAvailability(); bookPS(); chooseControllers(); chooseVIP(); myBookings(); cancelBooking(); getTotalHours() }
    class Admin { receiveBookings(); editBooking(); deleteBooking(); scanQR(); editPS(); editPrices() }
    class Console { id; type; isVIP; status; isFree() }
    class Booking { id; user; console; date; startTime; hours; controllers; price; status; qrCode; calculatePrice(); generateQR() }
    class Prices { ps4; ps5; extraController; vip }
```

## 📁 Project structure

```
lib/
├── 📦 model/      Data classes (account, console, booking, prices)
├── ⚙️ service/    Logic and data handling
├── 🧱 widgets/    Reusable UI parts
└── 📱 screens/    Customer and admin screens
```

## 🚀 Getting started

**Requirements:** [Flutter SDK](https://docs.flutter.dev/get-started/install) and Android SDK

```bash
git clone https://github.com/Kareem-Hany-77/controller.git
cd controller
flutter pub get
flutter run
```

<details>
<summary><b>📦 Build the APK</b></summary>
<br>

1. Add this line at the end of `android/gradle.properties`:

   ```
   kotlin.incremental=false
   ```

2. Build:

   ```bash
   flutter clean
   flutter pub get
   flutter build apk --release
   ```

3. Find it at `build/app/outputs/flutter-apk/app-release.apk`

</details>

<details>
<summary><b>🔑 Default admin</b></summary>
<br>

| Phone | Password |
|---|---|
| `01000000000` | `admin123` |

Customers register inside the app. Change the admin password before real use.

</details>

## 🎨 Design

![Ink](https://img.shields.io/badge/Ink-0B0C15-0B0C15?style=flat-square)
![Card](https://img.shields.io/badge/Card-151729-151729?style=flat-square)
![Off-white](https://img.shields.io/badge/Off--white-F4F1EA-F4F1EA?style=flat-square)
![Magenta](https://img.shields.io/badge/Magenta-FF3DC8-FF3DC8?style=flat-square)
![Cyan](https://img.shields.io/badge/Cyan-05D9E8-05D9E8?style=flat-square)

**Fonts:** Space Grotesk (titles) and Inter (text)

---

<div align="center">

**Made by Kareem, Alaa, Amr, Amir and Mohamed** 🎮

</div>
