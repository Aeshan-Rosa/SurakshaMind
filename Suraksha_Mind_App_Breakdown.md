# Suraksha Mind - App Breakdown

**Project Name:** Suraksha Mind  
**Tagline:** AI Mental Health & Psychosocial Companion (Sinhala & English)  
**Target Users:** School students and youth affected by Cyclone Ditwah (especially in Negombo and other areas)  
**Goal:** Provide private, immediate, and stigma-free mental health support.

## 🎨 Overall Theme & Design Style

- **Color Palette:**
  - Primary: Soft Teal (#4ECDC4) & Calm Green (#A8E6CF)
  - Accent: Gentle Blue (#45B8AC)
  - Background: Light Cream / Off-White (#F8F9FA)
  - Text: Dark Gray / Deep Teal

- **Mood:** Calm, Safe, Hopeful, Friendly, Minimalist
- **Style:** Clean, modern, rounded corners, soft illustrations, plenty of white space
- **Tone:** Supportive, non-judgmental, encouraging
- **Language:** Full support for **Sinhala & English** (switchable)

---

## 📱 Key Features List

### Core Features
- **Mood Check-in** — Type or voice input ("How are you feeling today?")
- **AI Chat Companion** — Instant empathetic responses + coping tips
- **Sentiment Analysis** — AI detects mood (happy, anxious, sad, angry, etc.)
- **Breathing Exercises** — Guided breathing animations (4-7-8, box breathing, etc.)
- **Daily Mood Tracking** — Calendar view with simple emojis
- **Quick Helpline Access** — One-tap call to 1926 (National Mental Health) & 1333
- **Privacy Mode** — 100% anonymous, no account required, all data stored locally

### Additional Features (Phase 2)
- Daily motivational quotes / affirmations (Sinhala & English)
- Progress streaks & gentle reminders
- Emergency "I'm not okay" button with fast helpline
- Sleep & relaxation audio guides
- Anonymous community stories (moderated)

---

## 🗂️ App Screens / Pages Required

### 1. **Onboarding / Splash Screens** (3 screens)
- Welcome + App purpose
- Language Selection (Sinhala / English)
- Quick privacy assurance

### 2. **Home / Dashboard** (Main Screen)
- Greeting + "How are you feeling today?"
- Quick mood buttons
- Daily streak
- Shortcuts to Chat, Exercises, Helpline

### 3. **AI Chat Screen**
- Chat interface with AI companion
- Voice input button
- Suggested quick replies

### 4. **Mood Tracker**
- Calendar view
- History of past moods
- Simple statistics

### 5. **Breathing & Exercises**
- List of exercises
- Guided breathing player with animation

### 6. **Helpline / Support**
- Big emergency buttons
- List of helplines with descriptions
- "I'm not feeling safe" option

### 7. **Settings**
- Language switch
- Notification preferences
- Privacy info
- About the app

### 8. **Profile / Progress** (Optional)
- Personal mood journey
- Achievements / streaks

---

## 🛠️ Flutter Tech Stack Suggestion

- **Framework:** Flutter
- **Language:** Dart
- **State Management:** Provider, Riverpod, or Bloc
- **AI Integration:** Gemini API called from Flutter using Dart HTTP/client packages
- **Local Storage:** Hive / SharedPreferences
- **Voice Input:** Flutter `speech_to_text`
- **Animations:** Flutter built-in animations / Lottie
- **Privacy:** Local-first approach, with no cloud data required for the basic version

---

## Optional Next Deliverables

- **Simple wireframe description** for each screen
- **User flow diagram** in text
- **Feature priority table** (MVP vs Future)
