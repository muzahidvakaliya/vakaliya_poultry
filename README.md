# Vakaliya Poultry Solution

Digital **BV 300 Flock Record** app (Flutter) for farm → flock → daily logging, reports, vaccinations, and export.

## Features

- **Farms** → select farm → **Add Flock**
- Daily log: feed, eggs, mortality, culls, remarks
- **Add mortality** / **Add eggs** quick actions
- Auto-count **production %** and **g feed / bird**
- **Required feed** & **required production** vs BV 300 standards
- **Next vaccination** from Venkateshwara schedule
- Reports + CSV export + full JSON backup (save to Google Drive via share)
- White modern UI
- **Swappable data layer**: Local → Drive backup → future MongoDB/API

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

## Data design (Mongo-ready)

Single JSON document shape (`AppDatabase`):

```json
{
  "version": "1.0.0",
  "farms": [...],
  "flocks": [...],
  "dailyRecords": [...],
  "lastUpdated": "..."
}
```

| Now | Later |
|-----|--------|
| `LocalDataSource` (device JSON) | `RemoteApiDataSource` → Mongo collections `farms`, `flocks`, `dailyRecords` |
| Export/import JSON + share to Drive | Same documents via REST API |

Switch backend in **Settings** (`PoultryRepository.setBackend`).

## App flow

1. Home: list farms / Add Farm  
2. Farm: list flocks / Add Flock (+ disinfection checklist)  
3. Flock detail: stats, required vs actual, quick actions, daily log  
4. Reports / Vaccinations / Export  

## BV 300 reference included

Rearing weeks 1–18, production objectives, vaccination schedule, disinfection steps — digitized from the flock record book photos.
