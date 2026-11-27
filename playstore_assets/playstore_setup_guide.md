# GoalPulse — Google Play Console Complete Setup Guide & Documentation

This document contains everything required to publish and configure **GoalPulse** (`com.asdevelopments.goalpulse`) on Google Play Console, including verified policy-compliant URLs, store listings, graphics assets, questionnaire answers, and in-app rating behavior.

---

## 1. Live Public URLs & Endpoints

| Resource | Live Production URL | Notes |
| :--- | :--- | :--- |
| **Privacy Policy URL** | `https://livescore-backend-g53b.onrender.com/privacy-policy` | Mandatory for Google Play Console App Content. Rebranded to GoalPulse with full GDPR, CCPA, and AdMob disclosures. |
| **Alternative Privacy URL** | `https://livescore-backend-g53b.onrender.com/privacy` | Redirects to primary Privacy Policy. |
| **Terms of Service URL** | `https://livescore-backend-g53b.onrender.com/terms-of-service` | Outlines non-gambling statistical utility rules and user terms. |
| **Alternative Terms URL** | `https://livescore-backend-g53b.onrender.com/terms` | Redirects to primary Terms of Service. |
| **Web Portal / Homepage** | `https://livescore-backend-g53b.onrender.com/` | Clean web landing page for GoalPulse. |
| **app-ads.txt URL** | `https://livescore-backend-g53b.onrender.com/app-ads.txt` | AdMob publisher verification file (`pub-5250495353597843`). |
| **Support Email** | `support@asdevelopments.com` | Official contact address for Play Store developer profile and user inquiries. |
| **Developer Name** | `Asdevelopments LTD` | Official Google Play developer entity. |

---

## 2. In-App Rating & Review System

The app includes an in-app rating and review system via `RatingService`:

1. **Automatic Session Prompt**:
   - The app monitors user engagement. On the user's **3rd active session**, a dialog appears after the main screen loads:
     - Header: 5 glowing gold stars (`⭐⭐⭐⭐⭐`).
     - Prompt: *"Enjoying GoalPulse? Your rating helps us keep delivering fast live scores, AI match predictions, and deep tactical statistics. It only takes a second!"*
     - Button 1: **Rate on Google Play** → Directly launches `market://details?id=com.asdevelopments.goalpulse` (with web fallback `https://play.google.com/store/apps/details?id=com.asdevelopments.goalpulse`) and saves `has_rated = true`.
     - Button 2: **Remind Later** → Postpones the prompt by 4 sessions.
     - Button 3: **Not Now** → Dismisses and records user choice without intruding again.
2. **Manual Rating Entrypoint**:
   - Users can tap **Rate App** at any time under **More** → **Support & Legal**. This triggers the rating dialog and redirects to the Play Store listing.

---

## 3. Store Listing Copy (Exact Copy & Paste)

### App Name (28 / 30 characters)
```text
GoalPulse - Live Football AI
```

### Short Description (76 / 80 characters)
```text
Fast live football scores, AI match forecasts, tactical stats & video clips.
```

### Full Description
```text
Welcome to GoalPulse — your ultimate football companion powered by advanced AI match forecasts, second-by-second live scores, in-depth tactical statistics, and match video highlights! 

Whether you are following top-flight European football, international tournaments, or over 1,000+ global leagues, GoalPulse delivers real-time updates directly to your pocket.

🤖 AI Match Forecasts & Statistical Analysis
Get ahead of kickoff with our algorithmic match analysis engine:
• Expected Goals (xG): Statistical modeling of attacking efficiency and defensive performance.
• Win Probabilities: Likelihood breakdowns for Home Win, Draw, and Away Win outcomes.
• Projected Scorelines: Calculated using historical team form, head-to-head records, and home advantages.
• Tactical Match Breakdown: In-depth analysis covering pressing dynamics, counter-attacking threats, and key matchups.
• Statistical Signals: Projections for Both Teams to Score (BTTS) and total match goal volume.

⚡ Real-Time Live Scores & Match Timeline
• Instant goal alerts with scorer, assist, and VAR check updates.
• Interactive 2D pitch tracker following ball possession, dangerous attacks, shots, and set-pieces.
• Detailed chronological match timelines (cards, substitutions, and penalties).

📊 In-Depth Stats, Head-to-Head & Tables
• Comprehensive head-to-head (H2H) clash history between clubs.
• Live league tables, home/away form splits, and top goalscorer charts.
• Detailed match statistics: possession %, total shots, shots on target, corners, fouls, and goalkeeper saves.

📋 Confirmed Lineups & Tactical Formations
• Starting XIs and substitute benches announced prior to kickoff.
• Visual tactical pitch formations displaying player positions and squad numbers.

📺 Video Highlights & TV Guide
• Verified broadcast and streaming schedules so you always know where to watch.
• Post-match video summaries and official event clips.

📰 24/7 Football News & Previews
• Curated daily football news, transfer updates, and expert match previews.
• Select your favorite teams to receive a personalized news and scores feed.

🏆 Global Football Coverage
Follow over 1,000+ domestic leagues, continental championships, and cup tournaments across England, Spain, Italy, Germany, France, the Americas, Asia, and international competitions.

Disclaimer:
AI forecasts, win probabilities, and expected goals (xG) provided in GoalPulse are mathematical statistical estimates intended solely for informational and entertainment purposes. GoalPulse does not offer gambling services, betting tips, or facilitate wagers.
```

---

## 4. Visual Assets Directory & Specifications

All graphics are created, formatted to Google Play's exact specifications, and verified free of policy violations (zero unauthorized trademarks, no betting terminology):

| Asset | Resolution / Format | Workspace Path |
| :--- | :--- | :--- |
| **High-Res App Icon** | 512 × 512 px PNG (32-bit color, max 1MB) | [00_app_icon_512x512.png](file:///c:/Users/Asdevelopments%20LTD/Desktop/apps/livescore/playstore_assets/00_app_icon_512x512.png) |
| **Feature Graphic** | 1024 × 500 px JPG (max 15MB) | [01_feature_graphic_1024x500.jpg](file:///c:/Users/Asdevelopments%20LTD/Desktop/apps/livescore/playstore_assets/01_feature_graphic_1024x500.jpg) |
| **Phone Screenshot 1 (Scores)** | 1080 × 2400 px JPG | [02_screenshot_livescores.jpg](file:///c:/Users/Asdevelopments%20LTD/Desktop/apps/livescore/playstore_assets/02_screenshot_livescores.jpg) |
| **Phone Screenshot 2 (Lineups)** | 1080 × 2400 px JPG | [03_screenshot_lineups_pitch.jpg](file:///c:/Users/Asdevelopments%20LTD/Desktop/apps/livescore/playstore_assets/03_screenshot_lineups_pitch.jpg) |
| **Phone Screenshot 3 (Stats)** | 1080 × 2400 px JPG | [04_screenshot_match_stats.jpg](file:///c:/Users/Asdevelopments%20LTD/Desktop/apps/livescore/playstore_assets/04_screenshot_match_stats.jpg) |
| **Phone Screenshot 4 (Clubs)** | 1080 × 2400 px JPG | [05_screenshot_favorite_clubs.jpg](file:///c:/Users/Asdevelopments%20LTD/Desktop/apps/livescore/playstore_assets/05_screenshot_favorite_clubs.jpg) |
| **Phone Screenshot 5 (News)** | 1080 × 2400 px JPG | [06_screenshot_breaking_news.jpg](file:///c:/Users/Asdevelopments%20LTD/Desktop/apps/livescore/playstore_assets/06_screenshot_breaking_news.jpg) |
| **7-inch Tablet Screenshots** | 5 high-res JPGs | Folder: [playstore_assets/tablet_7inch](file:///c:/Users/Asdevelopments%20LTD/Desktop/apps/livescore/playstore_assets/tablet_7inch) |
| **10-inch Tablet Screenshots** | 5 high-res JPGs | Folder: [playstore_assets/tablet_10inch](file:///c:/Users/Asdevelopments%20LTD/Desktop/apps/livescore/playstore_assets/tablet_10inch) |
| **Promo Video** | MP4 Video (YouTube upload link) | [playstore_promo_video.mp4](file:///c:/Users/Asdevelopments%20LTD/Desktop/apps/livescore/playstore_assets/playstore_promo_video.mp4) |

---

## 5. App Content Questionnaire Answers (Step-by-Step)

In Play Console, go to **Policy and programs** → **App content**:

### 1. Privacy Policy
* **URL**: `https://livescore-backend-g53b.onrender.com/privacy-policy`

### 2. Ads
* **Does your app contain ads?**: **Yes, my app contains ads**.

### 3. App Access
* **Special credentials required?**: **All functionality is available without special access**.

### 4. Content Ratings (IARC)
* **Email address**: `support@asdevelopments.com`
* **Category**: Select **Utility, Productivity, Communication, or Other**.
* **Violence / Sexual content / Offensive language / Controlled substances**: Select **No** to all.
* **Gambling**: *"Does the app contain simulated gambling or facilitate real money wagering?"* → **NO**.
* **Miscellaneous**: *"Does the app physically change device settings?"* → **No**.
* **Rating Summary**: Everyone (PEGI 3 / USK 0 / ESRB Everyone).

### 5. Target Audience & Content
* **Target age group**: Select **18 and over**.
  > [!TIP]
  > Selecting 18+ avoids Google's stringent *Designed for Families* policies, complex COPPA advertising compliance, and lengthy manual review cycles for children's apps.
* **Appeal to children**: Select **No**.

### 6. News Apps
* Select: **No** (*GoalPulse is an informational sports scores utility with RSS summaries, not a primary journalism outlet*).

### 7. COVID-19 Contact Tracing
* Select: **My app is not a publicly available COVID-19 contact tracing or status app**.

### 8. Data Safety
* **Does your app collect or share any user data?**: **Yes**.
* **Is data encrypted in transit?**: **Yes** (all API communications use HTTPS / TLS 1.3).
* **Can users request data deletion?**: **Yes** (via `support@asdevelopments.com`).
* **Data types collected**:
  * **Device or other IDs**: Select **Device or other IDs** (AdMob Advertising ID / Instance ID).
    * Shared: Yes (Google Mobile Ads).
    * Purpose: **Advertising or marketing**, **Analytics**.
  * **App info and performance**: Select **Crash logs**, **Diagnostics**.
    * Collected: Yes.
    * Purpose: **Analytics**.

### 9. Advertising ID
* **Does your app use advertising ID?**: **Yes**.
* **Reasons**: Check **Advertising or marketing** and **Analytics**.

### 10. Financial Features & Health
* **Financial Features**: **My app doesn't provide any financial features**.
* **Health / Government**: **No** to both.

---

## 6. Production Release Details

* **Bundle Path**: [GoalPulse-release.aab](file:///c:/Users/Asdevelopments%20LTD/Desktop/apps/livescore/playstore_assets/GoalPulse-release.aab)
* **Version Name**: `1.0.0`
* **Version Code**: `5` (higher than previously uploaded version code 3 and 4)
* **Target SDK**: 36 (Android 16)
* **Compile SDK**: 36
* **16 KB Memory Page Size Support**: **Verified** (`BundleConfig.pb` flag enabled, 64-bit ELF `PT_LOAD` segments aligned to 64 KB `0x10000`).
* **Release Name**:
  ```text
  1.0.0 (5)
  ```
* **Release Notes (en-US)**:
  ```text
  • Official initial release of GoalPulse!
  • Second-by-second live football scores, lineups, and live 2D pitch tracker.
  • AI Match Forecasts: Expected Goals (xG), win probabilities, and tactical insights.
  • League tables, top scorers, and head-to-head statistics across 1,000+ leagues.
  • Verified TV broadcast guides and match video highlight summaries.
  • Performance improvements and full Android 16 (API 36) support.
  ```
