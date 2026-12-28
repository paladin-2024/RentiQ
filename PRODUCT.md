# Product

<!-- impeccable:product-schema 1 -->

## Platform

adaptive

## Stack

Flutter (BLoC, Clean Architecture) for the app. Spring Boot with PostgreSQL for the backend, which owns all data, booking rules and authentication (JWT). Firebase is removed.

## Users

- **Renters** in DR Congo who need a car for a few days and want to compare several rental companies in one place.
- **Rental companies** that list their cars and approve or decline booking requests.

## Product Purpose

RentiQ is a multi-company car rental SaaS. Renters browse, book and follow their trips; each company manages its own fleet and bookings. Success is a confirmed booking that never overlaps another booking for the same car.

## Positioning

One app shows the real availability of cars from several Congolese rental companies, with prices in USD and CDF.

## Operating Context

Launch market: DR Congo, with Goma and Kinshasa first. Payment methods in this market: M-Pesa, Airtel Money and Orange Money.

## Capabilities and Constraints

- Every car and booking belongs to one company. A company can never see or change another company's data.
- Availability and price are decided by the backend, never by the app.
- Interface languages: French and English.
- Assumed, not confirmed: phones are the primary device, often used outdoors and on unreliable networks.
- Undecided: mobile money provider or aggregator, commission model, driver-included rentals, identity and licence checks, cancellation policy.

## Brand Commitments

- Name: RentiQ.
- Icons come from Hugeicons (interface) and 3dicons.co (illustration).
- The look must be unique and must not resemble existing car rental apps. Typography must be strong.

## Evidence on Hand

None. There are no real companies, cars, photos, prices, reviews or customer numbers yet. All seeded data is sample data and must be labelled as such.

## Product Principles

1. Show whether a car is free on the chosen dates before anything else about it.
2. Show the full price in both currencies before the renter commits.
3. A booking's state is always clear to both the renter and the company.
4. The app stays useful when the network drops.
