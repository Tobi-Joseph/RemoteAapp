# Remote App (GET and POST)

A separate Flutter project demonstrating remote API communication.

## Features
- Sends an HTTP GET request to retrieve a list of posts.
- Displays the returned posts.
- Sends an HTTP POST request with a title, body, and user ID.
- Displays the server's response.
- Includes loading states, timeout handling, and error messages.

## API
This project uses JSONPlaceholder: https://jsonplaceholder.typicode.com

Important: JSONPlaceholder is a public testing API. Its POST endpoint returns a simulated created record; it does not permanently store submitted posts.

## Run
1. Install Flutter SDK and Android Studio (or another supported device target).
2. Extract this folder.
3. Open a terminal in `remote_app`.
4. Run:

```bash
flutter pub get
flutter run
```

An internet connection is required for the GET and POST demonstrations.

## Main implementation
- `lib/main.dart`: HTTP GET/POST logic, JSON parsing, and user interface.
- `pubspec.yaml`: Flutter and HTTP package dependencies.
