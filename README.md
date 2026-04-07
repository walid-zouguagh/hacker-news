# hacker_news

A full-featured mobile client for Hacker News built with **Flutter**, featuring custom authentication, real-time data fetching, and a reverse-engineered submission system.

## Getting Started
```
lib/
├── models/           # The "Blueprints" (Post, User Comment)
├── services/         # The "Engine" (API calls & Login logic)
├── screens/          # The "Pages" (Home, Login, WebView)
├── widgets/          # The "Parts" (PostTile, CustomButton)
├── utils/            # The "Tools" (Time formatters, Constants)
└── main.dart         # The "Entry Point" #hacker_news
```


## 📌 Project Overview
This project demonstrates proficiency in mobile development, state management, and network security across four key milestones:

* **Part 1:** Real-time data fetching using the official Firebase API.
* **Part 2:** In-app WebView integration for seamless article reading.
* **Part 3:** Custom **Cookie-based Authentication** system.
* **Part 4:** User actions (Upvoting, Creating Posts, and Deleting) using reverse-engineered HTTP requests.

---

## ✨ Features

* **Authentication:** Persistent login sessions using browser-like cookie handling and `SharedPreferences`.
* **Live Feed:** Fetched the top 500 stories from the Hacker News API using parallel `Future.wait` requests.
* **Interactive UI:**
    * **Optimistic UI Updates:** Instant score increments when upvoting.
    * **Conditional Rendering:** "Delete" buttons appear only on posts owned by the logged-in user.
    * **Pull-to-Refresh:** Sync with the latest HN top stories.
* **Content View:** In-app browser to read articles without leaving the app.
* **Post Management:** Create new stories (Link or Text) and delete recent submissions (within the 2-hour HN window).

---

## 🛠️ Tech Stack

* **Frontend:** Flutter & Dart
* **State Management:** `Provider` (using `ChangeNotifier` and Cascade `..` operators)
* **Networking:** `http` package for REST API and manual Header/Cookie manipulation.
* **Persistence:** `shared_preferences` for session tokens.
* **Tools:**
    * RegExp for HTML scraping (extracting security `fnid` tokens).
    * Ubuntu-based development environment.

---

## 🏗️ Architecture

The app follows a clean **Provider-Service** pattern:

* **Models:** Data structures for `Post` and `User`.
* **Services:** Logic for API calls, Web Scraping, and Auth.
* **Providers:** Global state management for posts and authentication status.
* **Widgets:** Modularized UI components like `PostTile`.

---

## 🚀 How to Run

1.  **Clone the repository:**
    ```bash
    git clone [https://github.com/walid-zouguagh/hacker_news.git](https://github.com/walid-zouguagh/hacker_news.git)
    ```
2.  **Install dependencies:**
    ```bash
    flutter pub get
    ```
3.  **Run the application:**
    * *Note: For Part 3 & 4 (Auth), please use an Android Emulator to avoid CORS issues found in Web browsers.*
    ```bash
    flutter run
    TMPDIR=~/flutter_tmp flutter run -d chrome
    ```
4. **Clear Build Cache (Recommended if adding new assets):**
    ```bash
    flutter clean
    ```
---

## 🧠 Technical Challenges Overcome

### 1. The "fnid" Security Token
To prevent spam, Hacker News requires a dynamic `fnid` token for every post submission. This project implements a **Fetch-Extract-Post** cycle that scrapes the submission page for this token before sending the final data to the `/r` endpoint.

### 2. Cookie Management
Unlike modern JWT-based apps, this client manages manual `Cookie` headers to maintain a session with the `news.ycombinator.com` server, allowing for protected actions like upvoting.

### 3. Parallel Data Fetching
To display all 500 top stories efficiently, the app utilizes `Future.wait` to perform concurrent network requests, significantly reducing load times compared to standard sequential loops.

---

## 👨‍💻 Author
**Walid Zouguagh**
*Software Developer (Backend & Mobile)*
[GitHub Profile](https://github.com/walid-zouguagh)

**ADNANE EL MIR**
*Software Developer (Backend & Mobile)*
