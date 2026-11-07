# FinLog Frontend

Flutter client for FinLog, a monthly cash ledger. It records income,
allocates money to budget items, and records expenses against those
allocations.

The UI follows the paper-ledger direction in `DESIGN.md`: light theme,
editorial typography, muted paper background, and ledger green for primary
actions. The backend contract lives in `API_DOCUMENTATION.md`.

## Requirements

- Flutter 3.13.7
- Dart 3.1.3
- A FinLog API server

## Run

Install dependencies:

```powershell
flutter pub get
```

Start the app against the default development API at
`http://localhost:8000/api`:

```powershell
flutter run
```

Override the API origin at build time:

```powershell
flutter run --dart-define=API_BASE_URL=http://localhost:8000/api
```

For a release web build:

```powershell
flutter build web --dart-define=API_BASE_URL=http://localhost:8000/api
```

## Verify

```powershell
dart format lib test
flutter analyze
flutter test
flutter build web
```

## Structure

- `lib/core`: auth session, Dio client, API errors, form helpers, theme,
  period state, storage, and formatters.
- `lib/data`: typed API repositories, models, payloads, and filter params.
- `lib/modules/auth`: login and register flows.
- `lib/modules/dashboard`: monthly balance, allocations, and transactions.
- `lib/modules/plan`: category, allocation item, and monthly target CRUD.
- `lib/shared`: reusable ledger widgets and form sheets.
- `lib/routes`: route table, bindings, and auth guards.
- `test`: validators, formatter and payload contracts, and login rendering.

## Session rules

The access token and cached user are stored under `finlog_token` and
`finlog_user`. A cached session is restored before `runApp`, then refreshed
from `/me`. A 401 clears the session and returns the user to the login page.

## Design notes

`DESIGN.md` records the energy, rhythm, and motion dials, the palette, and
the reasons for a light-only interface.
