# 🔤 Boggle

Boggle built with Flutter — 90-second rounds, trace adjacent letters to spell words. The board is rolled from the real 16-cube "New Boggle" dice set (not uniform random letters), so you never get an unplayable board glutted with Q, X, and Z.

![Flutter](https://img.shields.io/badge/-Flutter-02569B?style=flat-square&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/-Dart-0175C2?style=flat-square&logo=dart&logoColor=white)
![Platform](https://img.shields.io/badge/platform-Windows%20%7C%20Web%20%7C%20Android%20%7C%20iOS-informational?style=flat-square)

## Scope note

Words are checked against a curated few-hundred-word list, not a full dictionary — some valid English words won't be recognized. A production Boggle solver would ship a proper word list; this is a deliberate cut for a casual single-file game.

## Getting started

```
flutter pub get
flutter run
flutter test
```
