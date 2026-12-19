# TextMe

A Flutter starter for an in-app messaging app with username-based profiles,
TextMe IDs, chats, and call entry points.

## Run

Install the Flutter SDK, then run:

```sh
flutter pub get
flutter run
```

## Starter limitations

This is a UI prototype, not a production messaging service. Profiles and
messages exist only in memory on the current device. The generated `TM-######`
value is a demo TextMe ID, not a phone number and not guaranteed to be unique.
Google authentication, cross-device chat delivery, persistent accounts, and
audio/video calling need backend and provider configuration before they can
work between users.
