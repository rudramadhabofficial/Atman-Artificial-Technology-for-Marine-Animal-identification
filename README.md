# Atman - Smart Fish Identification App

**Atman** is an intelligent Flutter application designed to identify different species of marine animals (fish) using artificial intelligence. The app leverages the power of Google's Generative AI (Gemini) to analyze images of fish captured from the camera or selected from the gallery. It then provides detailed information about the identified species. 

It also includes features for generating PDF reports, viewing current market prices, saving identification history locally using SQLite, and sharing results. The application is styled with a modern dark theme.

## 🚀 Key Features

*   **AI-Powered Fish Identification:** Uses Google Generative AI (Gemini) to identify marine life accurately from user-provided images.
*   **Image Processing:** Integrates `image_picker` to allow users to take a photo directly or upload one from their device gallery.
*   **Local History & Database:** Utilizes `sqflite` for storing identification history and user profiles locally on the device.
*   **PDF Report Generation:** Generates comprehensive PDF reports of the identified fish and its details using the `pdf` and `printing` packages.
*   **Share Results:** Built-in sharing capabilities (`share_plus`) to easily share your findings with others.
*   **Market Trends:** Includes a dedicated page for tracking fish market prices and trends.
*   **Modern UI:** A sleek dark-themed user interface designed for readability and aesthetic appeal.

## 🛠️ Technology Stack

*   **Framework:** [Flutter](https://flutter.dev/) (Dart)
*   **AI Integration:** `google_generative_ai` (Gemini API)
*   **Local Storage:** `sqflite` (SQLite database)
*   **PDF Generation:** `pdf`, `printing`
*   **Image Handling:** `image_picker`
*   **Other Utilities:** `share_plus`, `intl`, `path`

## 📂 Project Structure

```text
atman/
├── android/               # Android native code
├── ios/                   # iOS native code
├── lib/                   # Main Dart source code
│   ├── models/            # Data models
│   │   ├── fish_result.dart   # Model for fish identification results
│   │   └── user_model.dart    # Model for user profile
│   ├── pages/             # UI Screens
│   │   ├── dashboard_page.dart # Main user dashboard
│   │   ├── home_page.dart      # Identification interface
│   │   ├── login_page.dart     # Authentication page
│   │   ├── market_page.dart    # Market trends and prices
│   │   └── profile_page.dart   # User profile management
│   ├── services/          # Business logic and external integrations
│   │   ├── gemini_service.dart # API service for Google Generative AI
│   │   ├── pdf_service.dart    # Service to generate and print PDF reports
│   │   └── sqlite_service.dart # Local database management
│   └── main.dart          # Application entry point
├── pubspec.yaml           # Dependencies and configurations
└── README.md              # Project documentation
```

## ⚙️ How It Works

1.  **Authentication:** The app starts at the Login Page (`login_page.dart`), where the user authenticates.
2.  **Dashboard:** Post-login, the user is navigated to the Dashboard (`dashboard_page.dart`), which acts as the main hub.
3.  **Identification (Home Page):** The core functionality lives here. The user picks an image using `image_picker`. The image is passed to `gemini_service.dart`.
4.  **AI Processing:** The Gemini service sends the image to Google's Generative AI API and retrieves a structured response identifying the fish, along with relevant details.
5.  **Storage:** The result is mapped to the `FishResult` model and stored locally in the SQLite database via `sqlite_service.dart`.
6.  **Reporting:** The user can opt to generate a detailed PDF report using `pdf_service.dart` or share the result directly.
7.  **Market & Profile:** Users can browse market data (`market_page.dart`) or update their details (`profile_page.dart`).

## 💻 Getting Started

### Prerequisites

*   Install [Flutter SDK](https://docs.flutter.dev/get-started/install) (>=3.0.0 <4.0.0).
*   Set up an emulator or connect a physical device for Android/iOS.
*   Get a Gemini API Key from [Google AI Studio](https://aistudio.google.com/) (You will need to configure this in the `gemini_service.dart` or via an environment variable).

### Installation

1.  **Clone the repository (if applicable):**
    ```bash
    git clone <repository_url>
    cd atman
    ```

2.  **Install dependencies:**
    ```bash
    flutter pub get
    ```

3.  **Run the application:**
    ```bash
    flutter run
    ```

## 📜 License

This project is open-source. Please feel free to contribute or modify.
