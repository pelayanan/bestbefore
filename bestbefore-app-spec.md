# BestBefore — Smart Pantry & Expiry Tracker
**Android App Concept & Build Specification**

| | |
|---|---|
| **App Title** | BestBefore |
| **Tagline** | Never waste food again. |
| **Platform** | Android (Kotlin + Jetpack Compose) |
| **Category** | Productivity / Lifestyle |

## 1. Concept Summary
BestBefore helps households track expiry dates for everything in the fridge, freezer, and pantry. Users log items when they shop, get timely reminders before food spoils, and see simple stats on how much food and money they've saved over time.

## 2. App Icon

**Concept:** a minimal food silhouette paired with a small clock accent, representing "time-aware" food tracking.

- **Shape:** rounded square, Android adaptive icon (foreground + background layers)
- **Background:** soft gradient, fresh green `#4CAF50` → lime `#AEEA00`
- **Foreground:** white flat-line icon of a milk carton (or apple), with a small clock face overlapping the bottom-right corner
- **Style:** flat, 2D, Material You–friendly, no drop shadows or gradients on the foreground
- **Assets needed:** `ic_launcher_foreground.xml`, `ic_launcher_background.xml`, plus a 512×512 PNG for the Play Store listing

## 3. Target Users
- Families and home cooks trying to cut food waste
- Students or people living alone with a small fridge
- Budget-conscious shoppers avoiding duplicate purchases
- Environmentally-conscious users

## 4. Core Features
1. Add items with name, category, quantity, and expiry date
2. Optional barcode scan to auto-fill product name
3. Local push notifications before an item expires (configurable lead time)
4. Dashboard sorted by urgency — expiring today / this week / fresh
5. Mark items as Used, Wasted, or Thrown Away
6. Stats screen — waste vs. used ratio, estimated money saved, no-waste streak
7. Search and filter by category or status
8. Light / dark theme support

## 5. Complete User Workflow

### Screen 1 — Splash & Onboarding
- Animated logo splash (1–2 sec)
- Three intro slides: "Track what you have" → "Get reminded before it's too late" → "See how much you save"
- Request notification permission, then optionally camera permission (for barcode scanning)
- "Get Started" → Home

### Screen 2 — Home / Dashboard
- Header with greeting and an "X items expiring soon" summary chip
- Three sections: **Expiring Today**, **This Week**, **Fresh**
- Each item is a card: category icon/photo, name, days left (color-coded red / orange / green)
- Floating action button (+) opens Add Item
- Bottom navigation: Home · Add · Stats · Settings

### Screen 3 — Add New Item
- Fields: name, category (Fridge / Freezer / Pantry), quantity, expiry date (date picker), optional photo
- "Scan Barcode" button opens the camera and auto-fills name/category on match
- Save returns to Home with the new item visible

### Screen 4 — Item Detail
- Large photo/icon, name, category, countdown to expiry
- Actions: **Mark as Used**, **Mark as Wasted**, **Edit**, **Delete**
- Edit reuses the Add Item form, pre-filled

### Screen 5 — Stats & Insights
- Chart: items Used vs. Wasted per week
- Estimated money saved (from an optional average-item-price setting)
- "No-waste streak" counter and a simple rotating tip card

### Screen 6 — Settings
- Notification lead time (1 / 3 / 7 days before expiry)
- Theme: Light / Dark / System
- Manage categories, clear data, about

## 6. Navigation Map

```mermaid
flowchart TD
    A[Splash] --> B[Onboarding]
    B --> C[Home / Dashboard]
    C --> D[Add New Item]
    C --> E[Item Detail]
    C --> F[Stats]
    C --> G[Settings]
    D --> C
    E --> C
    E --> D
```

## 7. Data Model

| Field | Type | Notes |
|---|---|---|
| id | UUID | primary key |
| name | String | item name |
| category | Enum | Fridge / Freezer / Pantry |
| quantity | Int | optional |
| expiryDate | Date | required |
| addedDate | Date | auto-set |
| photoUri | String? | optional |
| status | Enum | Active / Used / Wasted |

## 8. Suggested Tech Stack
- **UI:** Kotlin + Jetpack Compose, Material 3
- **Local storage:** Room database
- **Reminders:** WorkManager + AlarmManager
- **Barcode scanning (optional):** ML Kit Barcode Scanning API
- **Min SDK:** 26 (Android 8.0) · **Target SDK:** latest stable

## 9. Suggested Project Folder Structure

```
bestbefore-app/
├── app/
│   ├── src/main/java/...   (Kotlin source)
│   ├── src/main/res/       (icons, layouts, strings)
│   └── build.gradle.kts
├── docs/
│   ├── index.html          ← generated documentation (see Section 10)
│   └── screenshots/        ← generated screenshots (see Section 10)
└── README.md
```

## 10. Instructions for the Building AI

*(Written to be handed directly to a coding AI, e.g. Claude Code, to build this app.)*

Build the **BestBefore** Android app exactly as specified in Sections 1–8. Once the app runs successfully:

1. Create a `docs/` folder inside the app's project root.
2. Run the app on an emulator or device and capture a screenshot of every screen from Section 5: Onboarding, Home/Dashboard, Add New Item, Item Detail, Stats, and Settings.
3. Save every screenshot as a PNG inside `docs/screenshots/`.
4. Generate one self-contained `docs/index.html` file (inline or same-folder CSS only — no external CDN dependencies) containing:
   - App title, tagline, and a short overview
   - The icon concept
   - One section per screen, each pairing its screenshot with a short explanation of what it does
   - A simple representation of the navigation flow from Section 6
5. Keep the HTML clean and readable — a header, section spacing, and consistent typography are enough; no build tools required.
6. Keep all generated documentation and screenshot files inside `docs/` only — do not scatter them elsewhere in the project.
