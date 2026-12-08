# 🌟 SensoryQuest

**SensoryQuest** is an inclusive, autism-friendly educational and sensory exploration Flutter application designed to assist children with neurodiverse needs, speech delays, or sensory sensitivities. Built with accessibility, calm visual design, and engaging interactive learning modules, SensoryQuest provides a supportive environment for learning, communication, and emotional growth.

---

## 🚀 Key Modules & Features

### 🌸 1. 3D Flower Garden Game
- **Interactive 3D World**: Custom-built 3D Canvas rendering engine with interactive flora and fauna (flowers, butterflies, interactive cat, dinosaur, and fish pond).
- **Educational Quizzes**: Pick flowers to trigger fun educational facts and multi-choice quizzes.
- **Sensory-Friendly Controls**: Includes Calm vs. Fast speed toggles, Auto-Pick mode, and Text-to-Speech (TTS) integration.
- **Interactive Map Mode**: Interactive overhead map view showing flower locations, animals, and player positioning.
- **Certificate Generator**: Interactive celebration at game completion.

### 💬 2. AAC (Augmentative & Alternative Communication) Builder
- Enables non-verbal or speech-delayed children to express thoughts, needs, and feelings visually by building sentences using image cards.

### ✍️ 3. Draw ABC & Letter Tracing
- Guided letter tracing and drawing activities to support fine motor skills and early literacy.

### 🤝 4. Social Choices & Scenarios
- Scenario-based decision-making activities designed to develop social understanding and practical life skills.

### 🎭 5. Emotion Quest
- Emotion recognition games and activities focused on social-emotional learning and identifying feelings.

### 📅 6. Visual Schedule & Routine Planner
- Structured daily routine builder to reduce anxiety around transitions and daily tasks.

### 👤 7. Child Profile Customization
- Personalized child profile supporting custom avatars, names, ages, and theme border colors.

---

## 🛠️ Tech Stack & Dependencies

- **Framework**: [Flutter](https://flutter.dev/) (Dart SDK `^3.0.0`)
- **State Management & Engine**: Native Flutter `CustomPainter`, `ChangeNotifier`
- **Text-to-Speech**: [`flutter_tts`](https://pub.dev/packages/flutter_tts)
- **Preferences & Storage**: [`shared_preferences`](https://pub.dev/packages/shared_preferences)
- **Effects & Animations**: [`confetti`](https://pub.dev/packages/confetti)

---

## 📁 Project Structure

```
sensory_quest/
├── assets/images/       # App graphics, avatars, and UI assets
├── lib/
│   ├── flower_garden.dart          # 3D Flower Garden custom engine & screens
│   ├── gameselection.dart          # Game selection interface
│   ├── home.dart                   # Main dashboard & navigation hub
│   ├── main.dart                   # Application entry point
│   ├── user_profile.dart           # User profile management page
│   ├── modules/
│   │   ├── aac_builder_screen.dart # AAC Sentence Builder
│   │   ├── emotion_quest_screen.dart # Emotion Quest Screen
│   │   └── flower_game_screen.dart # Legacy Flower Game Screen
│   ├── schedule/
│   │   └── schdule.dart            # Visual Schedule Planner
│   ├── screen/
│   │   └── draw_abc_screen.dart    # Draw ABC & Tracing screen
│   └── social/
│       ├── data.dart               # Social choice data & scenarios
│       ├── gameplay_screen.dart    # Interactive scenario player
│       └── socialchoices.dart      # Social choices grid view
└── pubspec.yaml         # Dependencies and asset declarations
```

---

## ⚡ Getting Started

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (`>= 3.0.0`)
- Android Studio / VS Code with Flutter extension
- Android Device/Emulator or iOS Simulator

### Installation

1. **Clone the Repository**:
   ```bash
   git clone https://github.com/your-username/sensory_quest.git
   cd sensory_quest
   ```

2. **Install Dependencies**:
   ```bash
   flutter pub get
   ```

3. **Run the App**:
   ```bash
   flutter run
   ```

---

## 🎨 Sensory-Friendly Design Philosophy

- **Low Overload**: High-contrast, soft color palettes designed to minimize sensory overload.
- **Audio Guidance**: Voice narration powered by Text-to-Speech (TTS) for accessibility.
- **Adaptive Speed**: Allows children to move through activities at their own pace without timers or stress.

---

## 📄 License

Distributed under the MIT License. See `LICENSE` for more information.
