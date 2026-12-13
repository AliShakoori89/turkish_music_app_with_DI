# Ritim – Turkish Music App

Ritim is a Flutter-based Turkish music application that allows users to discover, search, download, and listen to music. The project is structured around a feature-oriented architecture, with a focus on maintainability, separation of concerns, and testability.

## Features

- User authentication and profile management
- Browse music categories
- Discover singers and albums
- Search for songs
- Explore new songs
- Music playback
- Playlist management
- Recently played songs
- Download management
- Privacy policy and user consent

## Tech Stack

- **Flutter** – Cross-platform application development
- **Dart** – Programming language
- **BLoC** – State management
- **GetIt** – Dependency injection
- **Dio** – HTTP networking
- **flutter_dotenv** – Environment configuration
- **Audio Service** – Background audio playback
- **Flutter Local Notifications** – Download and playback notifications

## Architecture

The project follows a feature-oriented structure inspired by Clean Architecture principles.

Each feature is organized into separate layers where applicable:

- **Presentation:** UI components, BLoC, and state management.
- **Domain:** Entities, repository contracts, and use cases.
- **Data:** Data sources, models, mappers, and repository implementations.

Shared application infrastructure is organized under `Core`, while database-related resources are maintained separately.

## Project Structure

```text
lib/
├── Core/
│   ├── Const/
│   ├── DI/
│   ├── Servises/
│   └── Utils/
│       ├── helpers/
│       └── widgets/
├── data/
│   └── data_base/
└── Features/
    ├── All_Singer_Page/
    ├── Authentication_Page/
    ├── Category_Songs_Page/
    ├── Download_Page/
    ├── Home_Page/
    ├── Main_Page/
    ├── New_Song_Page/
    ├── Playlist_Page/
    ├── Play_Song_Page/
    ├── Privacy_Screen_Page/
    ├── Profile_Page/
    ├── Recently_Played_List_Page/
    ├── Search_Page/
    ├── Singer_Page/
    └── Song_Page/
```

### Core

Contains shared application infrastructure, including:

- Constants
- Dependency injection configuration
- Shared services
- Common utilities, helpers, and widgets

### Features

Contains the application's individual functional modules. Each feature is responsible for its own functionality and related application logic.

### Data

Contains shared database-related resources.

## Getting Started

### Prerequisites

Make sure you have installed:

- Flutter SDK
- Dart SDK
- Git

### 1. Clone the repository

```bash
git clone https://github.com/AliShakoori89/turkish_music_app.git
```

### 2. Navigate to the project directory

```bash
cd turkish_music_app
```

### 3. Install dependencies

```bash
flutter pub get
```

### 4. Configure environment variables

Create your local `.env` file using the example configuration:

**Windows PowerShell:**

```powershell
Copy-Item .env.example .env
```

Open `.env` and replace the placeholder with your actual API key:

```env
MAP_APIKEY=YOUR_API_KEY_HERE
```

Do not commit your `.env` file or expose private credentials in the repository.

### 5. Run the application

```bash
flutter run
```

## Testing

Run all project tests:

```bash
flutter test
```

Run static code analysis:

```bash
flutter analyze
```

## Development

The project uses GetIt for dependency injection and BLoC for state management.

When adding or modifying a feature, keep responsibilities separated between presentation, domain, and data layers. Prefer dependency injection and repository abstractions to keep business logic independent of external data sources.

## Security

- Keep local environment files out of version control.
- Do not commit API keys, access tokens, or other credentials.
- Restrict client-side API keys to the required APIs and application platforms whenever possible.

## License

No license has been specified yet. All rights reserved unless a license is added to this repository.