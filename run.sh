# Firebase keys live in firebase.env.json (gitignored), e.g.
# {"FIREBASE_API_KEY": "...", "FIREBASE_APP_ID": "...", "FIREBASE_MESSAGING_SENDER_ID": "..."}
flutter run -d chrome --web-port 8080 --dart-define-from-file=firebase.env.json
