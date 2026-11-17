# TOMATODOC — Build v2 (17 Nov 2026)

Nayi copy — original zip (`workspace/tomato-fyp/original/fyp.zip`) untouched hai.

## Is build mein kya naya hai

1. **Splash** — approved splash v2 image full-screen, phir:
   - Pehli baar app khule to **Onboarding (3 screens)** — Scan karo / AI detect karega / Ilaaj aur healthy fasal (approved v2 images, Skip + Shuru Karo).
   - Dusri baar se seedha Home.
2. **Guest-first flow** — Home, Library, History, Settings guest dekh sakta hai. **Scan par login gate**: Scan tab, hero Scan card, Camera/Gallery buttons ya Sample Leaf par tap karne par "Login Required" dialog aata hai. Login ke baad wahi scan khul jata hai.
3. **Firebase Auth (asli login)** — mock login khatam. Email/Password se Firebase Authentication. Login, Sign Up aur Logout par loading indicator hai. Login screen par **"Continue as Guest"** button bhi hai. Approved logo login/register header aur Home AppBar mein lag gaya.
4. **Guest Sample Pics** — Home par "Try a Sample Leaf" section: har beemari ki 1 asli leaf photo (10 PlantVillage dataset se, Powdery Mildew wali generated image). Tap karo to photo Scan flow mein load ho jati hai.
5. **App icon + naam** — approved "AI Scan Leaf" logo app icon bana diya gaya (saare Android densities), aur phone par naam ab **TOMATODOC** dikhega ("frontend" nahi).
6. **Code rules** — naya code MVC + **Provider** (package:provider) + 1 file = 1 class. Purana kaam karta hua Riverpod code (Scan/History/Theme/Language) chheda nahi gaya taake app na toote.

## Haroon ko apne laptop par karna hai (zaroori)

1. **Firebase console mein Email/Password ON karo** (nahi to login fail hoga):
   Firebase Console → TOMATODOC project → Build → Authentication → Sign-in method → **Email/Password → Enable → Save**.
2. Terminal mein project folder mein:
   - `cd frontend`
   - `flutter pub get`
   - `flutter run` (phone connect karke ya emulator par)
3. Backend laptop par chalana hai (pehle wale steps): `Backend/` mein venv + `uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload`, phir phone ke liye `api_constants.dart` mein laptop ki IP lagani hai (emulator par 10.0.2.2 theek hai).

## Is VM par kya check hua

- `flutter pub get` — OK (Flutter 3.47.5).
- `flutter analyze` — **No issues found**.
- **Android Gradle build is VM par test NAHI hua** — is VM par Android SDK nahi hai. Pehla `flutter run` apne laptop par karo aur koi error aaye to screenshot bhej do.

## Abhi baaki hai (baad mein)

- Firestore par result save karna — is par faisla abhi baaki hai (result abhi bhi local SharedPreferences mein save hota hai).
- Report mein Section 6.5.2 ke screenshots — chalte hue app se lene hain.
- Ch7 test cases ke actual results — final demo par bharne hain.

## Fix round — 17 Nov 2026 (shaam, audit ke baad)

Haroon ne kaha: 3 aur 4 ke ilawa baaki sab fix kar do. Ye sab is zip mein hai:

1. **INTERNET permission** — AndroidManifest mein add kar di (release APK mein backend + Firebase chalega).
2. **Backend URL Settings mein** — Settings → Backend / Server → apne laptop ki IP likho (jaise `http://192.168.1.5:8000`). Save hoti hai, app restart par bhi rehti hai. Khali chhoro to emulator default use hoga.
3. **History single delete** — har record par delete button, confirm dialog ke saath; uski photo bhi delete hoti hai.
4. **Result auto-save** — Result screen khulte hi History mein save ho jata hai; Save button dabana zaroori nahi raha.
5. **History photo persist** — photo ab app ke apne folder mein copy hoti hai, camera ki temp file delete ho to bhi History mein photo rehti hai.
6. **Forgot Password** — Login par "Forgot Password?" — email likho, reset email aa jayega.
7. **Profile edit** — Settings → Edit Profile (naam) aur Change Password.
8. **Translations** — Onboarding, login gate dialog, sample section, naye dialogs — en + ur_roman dono mein.
9. **Hardcoded rang** — 106 se 2 reh gaye (sirf alpha shadows, wo theek hain). Baaki sab AppColors palette mein.
10. **Images WebP** — 3.7MB → ~310KB, app halki ho gayi.
11. **Tests** — `test/` folder mein 3 test files, 9 tests, sab pass (`flutter test`).
12. **iOS icon** — approved logo se 19 sizes + 1024 master.
13. **Onboarding responsive** — image ki height screen ke hisaab se (chhote/bade phone par theek).

**Abhi bhi pending (Haroon ne save karne ko kaha):** Analysis screen Back/Cancel, Voice flutter_tts (Android), poora responsive, Riverpod→Provider migration, Firestore result storage (faisla baaki), Firebase console mein Email/Password Enable (Haroon ko karna hai).
