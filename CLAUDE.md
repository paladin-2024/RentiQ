# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

RentiQ is a car rental marketplace for DR Congo. Renters book cars from several rental companies; each company manages its own cars and answers requests. Flutter app at the root, Spring Boot backend in `backend/`. Product decisions, and what is still undecided, are in `PRODUCT.md`.

## Commands

Backend (Java 21, Maven, Docker; run from `backend/`):

```bash
docker compose up -d                                          # PostgreSQL on 127.0.0.1:5440
./mvnw spring-boot:run -Dspring-boot.run.profiles=dev            # http://localhost:8090, with sample data
./mvnw test                                                      # starts its own PostgreSQL in Docker
./mvnw test -Dtest=RentiqApiTest#neverDoubleBooksEvenWhenRequestsRace
```

App (run from the root):

```bash
flutter run -d chrome
flutter run --dart-define=API_URL=http://192.168.1.10:8090    # real phone: use this machine's address
flutter build web --no-web-resources-cdn --no-wasm-dry-run --dart-define=API_URL=https://...
flutter analyze
flutter test
flutter test test/app_test.dart --plain-name 'a visitor signs in on the way to booking'
```

Keep `--no-web-resources-cdn`: without it the page stays blank until Google's CDN answers, which fails on weak networks.

Without `API_URL` the app uses `localhost:8090`, or `10.0.2.2:8090` on the Android emulator.

Sample accounts (dev profile only, password `rentiq-demo`): `client@rentiq.test`, `client2@rentiq.test`, `goma@rentiq.test` (company), `kinshasa@rentiq.test` (company).

Outside the dev profile the backend needs `DB_URL`, `DB_USER`, `DB_PASSWORD`, `JWT_SECRET` (32+ bytes) and `USD_CDF_RATE`, plus `ALLOWED_ORIGINS` for the web app.

## Rules that span files

- **A period excludes its return day.** `[from, to)` holds in PostgreSQL (`daterange`), the API and Dart's `Period`. The return day is not charged and is free for the next renter.
- **Overlaps are impossible in the database**, through the `booking_no_overlap` constraint. `PENDING` and `CONFIRMED` bookings hold the car. Unanswered requests expire after 24 hours.
- **Company isolation:** company endpoints take the company id from the JWT `company` claim, never from the request, and every query filters on it.
- **Errors carry a `code`** (`ApiException.Code`). A new code also needs a case in `ContextX.failure` (`lib/core/ui.dart`) and a string in both `.arb` files.
- **Dates in Dart are UTC midnights** (`lib/core/dates.dart`). Do not mix in `DateTime.now()` directly; use `today`.
- Strings live in `lib/l10n/app_fr.arb` (the template) and `app_en.arb`. `l10n.dart` is generated and not committed.

## App structure

`lib/features/<name>/{domain,data,presentation}`: domain holds entities and repository interfaces, data the API versions, presentation the cubits and pages. Screens that load data extend `LoadCubit` and show it with `LoadView`, which keep old data visible when a refresh fails. Tests use the fakes in `test/fakes.dart`.

Import `package:material_ui/material_ui.dart`, not `package:flutter/material.dart`, which is deprecated. Mixing the two breaks theming.

## Design

The look comes from Kuba raffia cloth. `Cloth.of(companyId)` (`lib/core/weave.dart`) gives each company its colours and weave, and that cloth marks the company everywhere: under its cars, on booked calendar days and in the schedule. Keep that meaning; do not use a company's cloth as general decoration.

- Colours: `Tones` in `lib/core/theme.dart`. Raffia gold means selected or primary.
- Type: Ojuju for headings, Hanken Grotesk for everything else.
- Icons: Hugeicons through `Ico`; 3dicons.co "premium" style through `Icon3d`, for illustration only. The site's files have a white background, which was removed by hand here.
