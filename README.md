# SmartBin Android Application

## Overview
This is a Flutter application for the SmartBin waste management system. It allows users to scan SmartBin QR codes, control bin operations via MQTT, earn points for waste disposal, and participate in a gamification system.

## Features
- **Barcode Scanning**: Scan unique SmartBin IDs to identify waste bins
- **MQTT Communication**: Send OPEN/CLOSE commands to ESP32 controllers
- **Gamification System**: Automatic point calculation based on waste weight and category
- **Data Persistence**: Store transaction history and points in SQLite
- **Reward System**: Display rewards catalog (coffee, merchandise, etc.)
- **Leaderboard**: Rank users by accumulated points
- **User Profile Management**: View/edit user info and total points

## Technical Architecture
- **State Management**: Provider pattern
- **Database**: SQLite with sqflite
- **MQTT**: Communication with ESP32 controllers
- **Barcode Scanning**: QR/Barcode scanning module
- **Platform**: Android (mobile), with potential for web and desktop support

## Project Structure
```
lib/
├── models/           # Data models (User, SmartBin, Transaction, etc.)
├── database/         # Database helper and schema
├── services/         # Business logic services (MQTT, barcode, points)
├── screens/          # UI screens
└── main.dart         # App entry point
```

## Setup Instructions
1. Make sure you have Flutter SDK installed
2. Run `flutter pub get` to install dependencies
3. Make sure your development environment supports Android development
4. Connect an Android device or start an Android emulator
5. Run `flutter run` to launch the application

## Dependencies
- `mqtt_client`: For MQTT communication with ESP32
- `barcode_scan2`: For QR/Barcode scanning
- `sqflite`: For SQLite database operations
- `path`: For file path operations
- `provider`: For state management

## Implementation Notes
- The application follows an offline-first architecture
- All data is stored locally in SQLite and can be synced when online
- Security measures are implemented for SmartBin ID validation and input sanitization
- The UI provides a clean, user-friendly interface for the waste management workflow

## Testing
- Unit and widget tests are included in the `test/` directory
- Run `flutter test` to execute tests
- Tests validate the core functionality of the application

## Limitations
- The application has been structured for Android deployment
- Current implementation shows web compilation issues (likely due to database dependencies)
- For full functionality, an MQTT broker and ESP32 controllers are required