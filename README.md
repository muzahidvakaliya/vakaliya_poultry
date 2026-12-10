# Vakaliya Poultry Solution

Digital **BV 300 Flock Record** app (Flutter) for farm → flock → daily logging, reports, vaccinations, and export.

## Features

- **Farms** → select farm → **Add Flock**
- **Today's Entry** (big button on the flock screen): type only today's **mortality** and **eggs collected**.
  The app works out birds in hand, production % vs BV 300, feed used (BV 300 g/bird × birds, or your own number),
  and updates the farm's **feed stock** and **egg stock**. Warns on high mortality, low production and low feed.
  First time: use **Add feed purchase** to enter the feed you have now. Sell eggs with **Sell eggs**.
- Daily log: feed, eggs, mortality, culls, remarks
- **Add mortality** / **Add eggs** quick actions
- Auto-count **production %** and **g feed / bird**
- **Required feed** & **required production** vs BV 300 standards
- **Next vaccination** from Venkateshwara schedule
- Reports + CSV export + full JSON export of the account
- White modern UI
- **All data on the server** (login required), English / Hindi / Gujarati

## Run

1. **Enable Windows Developer Mode** (needed for Flutter plugins):
   `start ms-settings:developers`
2. Add Flutter to PATH (SDK is at `.tools/flutter` in this repo):

```powershell
$env:PATH = "C:\Muzahid\VAKALIYA POULTRY SOLUTION\.tools\flutter\bin;$env:PATH"
cd "C:\Muzahid\VAKALIYA POULTRY SOLUTION\vakaliya_poultry"
flutter pub get
flutter run
```

> Tip: If builds fail because of spaces in the folder name, move/copy the project to a path like `C:\Muzahid\VakaliyaPoultry`.

For Android phone: enable USB debugging, then `flutter devices` and `flutter run`.
For Windows desktop: `flutter run -d windows` (after Developer Mode).

## Data: saved on the server (Phase 1)

The app no longer stores farm data on the phone. Every farm, flock, daily log and stock movement is
saved in MongoDB through the Spring Boot API (`vakaliya_poultry_backend`). The phone keeps only the
login token, the user's name and the server address.

- **Log in / sign up:** the first screen. Farmers create their own account (mobile number + password);
  each account sees only its own farms.
- **Server address:** on the login screen under *Server settings*.
  - Android emulator: `10.0.2.2:8080` (default)
  - Real phone on the same Wi-Fi: your computer's IP, e.g. `192.168.1.5:8080`
  - Web / desktop: `localhost:8080` (default)
  - Debug builds may use plain `http`; release builds need an `https` server.
- **Old data on the phone:** *Side menu (☰) → Upload old phone data* sends records saved by the previous app
  version (or a backup `.json` file) to the account once, then marks the phone file as uploaded.
- **Export:** *Side menu (☰) → Export* downloads everything in the account as one JSON file.
- **Photos:** tap your picture in the side menu for a profile photo; on a farm's page tap the camera icon for a farm photo.

## Tests

```bash
flutter test                                   # calculator + full app flow against a fake server
API_TEST_URL=http://localhost:8080/api flutter test test/api_contract_test.dart   # against the real backend
```

## App flow

1. Home: list farms / Add Farm  
2. Farm: list flocks / Add Flock (+ disinfection checklist)  
3. Flock detail: stats, required vs actual, quick actions, daily log  
4. Reports / Vaccinations / Export  

## BV 300 reference included

Rearing weeks 1–18, production objectives, vaccination schedule, disinfection steps — digitized from the flock record book photos.
