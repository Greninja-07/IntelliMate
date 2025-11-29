---

# 🚀 Final Capstone: Build "IntelliMate"
**The AI-Powered Automation App**

For the final week, we are building a production-grade automation tool. This app combines everything you've learned: State Management, Local Database, Background Services, and Machine Learning.

**Key Features You Will Build:**
* **The Brain:** An automation engine that runs even when the app is closed.
* **The Senses:** Triggers based on Time, Battery, and Location.
* **The AI:** Text Recognition (OCR) to scan "IntelliCards".
* **The UI:** A "Modern Classic" Glassmorphism interface.

---

### 📚 Additional Resources for Final Task

*Use these docs to help you build the specific modules of IntelliMate.*

> **💡 Pro Tip:** Don't try to build everything at once. Start with the UI, then add the Database (Hive), and finally connect the Background Services.

### 🧠 Module 1: The "Brain" (Database & Logic)

* **Hive (Local DB):** We use Hive to save automation rules because it's faster than SQLite.
  * [Hive Official Documentation](https://docs.hivedb.dev/)
  * [Video: Saving Custom Objects in Hive](https://www.youtube.com/watch?v=xN_OTO5EYKY)
* **Background Services:** How to keep the app running when closed.
  * [WorkManager Package](https://pub.dev/packages/workmanager)
  * [Guide: Flutter Background Processing](https://medium.com/@ravipatel84184/background-processing-in-flutter-applications-a-deep-dive-df3dfbf0e43c)

### 👀 Module 2: The "Eyes" (AI & ML)

* **Google ML Kit:** Used for the Text Recognition feature.
  * [text_recognition package](https://pub.dev/packages/google_mlkit_text_recognition)
* **Encoding Data:** How we turn a Rule object into a text string for the AI to read.
  * [Dart Base64 Encoding Docs](https://api.dart.dev/stable/dart-convert/base64Encode.html)

### ⚡ Module 3: The "Sensors" (Hardware Access)

* **Permissions:** Crucial for Android 13+ and iOS.
  * [permission_handler package](https://pub.dev/packages/permission_handler)
  * [Android Manifest Guide](https://developer.android.com/guide/topics/manifest/manifest-intro)
* **Hardware Packages:**
  * 📍 [Geolocator (GPS)](https://pub.dev/packages/geolocator)
  * 🔋 [Battery Plus](https://pub.dev/packages/battery_plus)

### 🎨 Module 4: "Glass" UI & Assets

* **Glassmorphism:** How to create the frosted glass effect.
  * [Flutter Glassmorphism Tutorial](https://medium.com/@rohitsurage/build-beautiful-glassmorphism-ui-in-flutter-a-beginner-to-advanced-guide-023594a473b3)
* **Widget to Image:** How to save the automation card to the gallery.
  * [screenshot package](https://pub.dev/packages/screenshot)

---

### 🏆 Bonus Challenges

*Want to get an A+? Try adding these features to your IntelliMate app:*

1. **📳 Haptic Feedback:** Make the phone vibrate pattern when a rule triggers using the `vibration` package.
2. **📸 Spy Mode:** Use the `camera` package to silently take a selfie if someone fails the password (Advanced!).
3. **🚗 Speed Trigger:** Use the GPS sensor to trigger 'Do Not Disturb' if the user is moving faster than 30km/h (Driving Mode).
