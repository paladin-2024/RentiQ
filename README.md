# RentiQ

Car rental in DR Congo, across several rental companies. Flutter app (BLoC, Clean Architecture) with a Spring Boot and PostgreSQL backend.

```bash
cd backend && docker compose up -d && ./mvnw spring-boot:run -Dspring-boot.run.profiles=dev
flutter run -d chrome   # in a second terminal, from the project root
```

Sign in with `client@rentiq.test` (renter) or `goma@rentiq.test` (company), password `rentiq-demo`. Sample companies, cars and prices are invented.

Fonts: Ojuju and Hanken Grotesk (SIL Open Font License). Icons: Hugeicons Free, and 3dicons.co (CC0).
