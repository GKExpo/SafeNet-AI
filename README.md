## ⚠️ Temporary Service Outage

The application servers for this project are currently offline due to technical issues.

We are working to resolve the problem as soon as possible. Thank you for your patience and understanding.

Sorry for the inconvenience.



# SafeNet AI - Smart Cybersecurity Assistant


SafeNet AI is a mobile-first cybersecurity assistant built with Flutter and FastAPI. It helps users scan suspicious links and messages, review risk explanations, chat with an AI assistant, and track scan history in a polished Android experience.

## Highlights

- Flutter Android app with Material 3 light theme
- Link scanner powered by VirusTotal, Google Safe Browsing, and custom heuristics
- Message scanner powered by HuggingFace plus local phishing/scam rules
- Groq-powered assistant for explanations and cybersecurity Q&A
- Animated onboarding, dashboard, history, feedback, and chat flows
- Local app history plus backend scan persistence
- APK build output ready for GitHub Releases

## Project structure

```text
backend/
  app/
    core/
    models/
    routes/
    services/
  data/
  .env.example
  main.py
  requirements.txt

frontend/
  android/
  lib/
    models/
    screens/
    services/
    widgets/
  pubspec.yaml
```

## Backend setup

1. Install Python 3.11 or newer.
2. Create a virtual environment inside `backend/`.
3. Install dependencies:

```bash
cd backend
pip install -r requirements.txt
```

4. Copy `backend/.env.example` to `backend/.env`.
5. Add your API keys:

```env
HF_API_KEY=...
VT_API_KEY=...
GOOGLE_SAFE_API_KEY=...
GROQ_API_KEY=...
GROQ_MODEL=llama-3.1-8b-instant
```

6. Start the FastAPI server:

```bash
cd backend
uvicorn main:app --reload --host 0.0.0.0 --port 8000
```

## Flutter setup

1. Install Flutter and Android Studio.
2. Restore Flutter packages:

```bash
cd frontend
flutter pub get
```

3. Run on emulator:

```bash
flutter run
```

4. Run on physical device with your PC IP:

```bash
flutter run --dart-define=API_BASE_URL=http://YOUR_LOCAL_IP:8000
```

The default Android emulator backend URL is already set to `http://10.0.2.2:8000`.

## Build APK

Debug build:

```bash
cd frontend
flutter build apk --debug
```

Release build:

```bash
cd frontend
flutter build apk --release --dart-define=API_BASE_URL=http://YOUR_LOCAL_IP:8000
```

Generated files:

- `frontend/build/app/outputs/flutter-apk/app-debug.apk`
- `frontend/build/app/outputs/flutter-apk/app-release.apk`

## API routes

- `POST /api/scan/url`
- `POST /api/scan/message`
- `POST /api/chat`
- `GET /api/history`
- `GET /api/dashboard`
- `POST /api/feedback`

## Security notes

- Do not hardcode API keys in Flutter or Android resources.
- Keep secrets only in `backend/.env`.
- `API Keys.txt` is ignored and should not be committed.

## Releases

The intended distribution flow is:

1. Build the APK from `frontend/`
2. Push the repository to GitHub
3. Upload the APK to a GitHub Release so users can download it directly
