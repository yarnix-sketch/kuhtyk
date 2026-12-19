# Як опублікувати Кухтик у Google Play

Покроково, від нуля до сторінки в маркеті. Кроки 1–4 робляться один раз.

## 1. Акаунт розробника Google Play
1. https://play.google.com/console → зареєструватися (разовий внесок 25 $).
2. Особистий акаунт потребує перевірки особи (паспорт) і телефону.
3. **Важливо для нових особистих акаунтів:** перед публікацією для всіх Google вимагає закрите тестування щонайменше з 12 тестувальниками протягом 14 днів поспіль. Збери 12 друзів/родичів з Android і їхні Gmail заздалегідь.

## 2. Ключ підпису (зберігай назавжди!)
```bash
keytool -genkey -v -keystore ~/kuhtyk-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```
Створи файл `android/key.properties` (у git він не потрапляє):
```
storePassword=<пароль>
keyPassword=<пароль>
keyAlias=upload
storeFile=/повний/шлях/kuhtyk-upload.jks
```
Втратиш ключ, і оновлювати додаток стане складно. Зроби копію в надійне місце.

## 3. Google Drive (резервна копія)
1. https://console.cloud.google.com → новий проєкт «Kuhtyk».
2. APIs & Services → Library → увімкни **Google Drive API**.
3. OAuth consent screen: тип External, назва «Кухтик», email підтримки, посилання на політику `https://yarnix-sketch.github.io/kuhtyk/privacy.html`. Scope: `.../auth/drive.file` (не потребує перевірки Google). Опублікуй екран (In production).
4. Credentials → Create OAuth client ID:
   - **Android**: пакет `ua.kuhtyk.app`, SHA-1 твого ключа (`keytool -list -v -keystore ~/kuhtyk-upload.jks -alias upload`). Після першого завантаження в Play створи ще один Android-клієнт з SHA-1 з Play Console → Test and release → App integrity → App signing key.
   - **Web application**: скопіюй його Client ID, це `GOOGLE_SERVER_CLIENT_ID`.

## 4. Сайт для шерінгу і політики (GitHub Pages)
1. У репозиторії `kuhtyk`: Settings → Pages → Source: branch `main`, папка `/docs`.
2. Сайт буде на `https://yarnix-sketch.github.io/kuhtyk/`. Там: головна, `privacy.html`, і `r/` (сторінка, що відкриває рецепт від друга).
3. У `docs/privacy.html` пошта підтримки вже вписана: yarnix.support@gmail.com.
4. *Необовʼязково, щоб посилання відкривались одразу в додатку без браузера:* створи репозиторій `yarnix-sketch.github.io` і поклади туди `.well-known/assetlinks.json` (шаблон у `docs/assetlinks.example.json`, впиши SHA-256 ключа з Play Console). Без цього посилання відкриває сторінку з кнопкою «Відкрити в Кухтику», яка теж запускає додаток.

Якщо назва репозиторію чи адреса сайту інша, зміни її в `lib/config.dart` і в `android/app/src/main/AndroidManifest.xml`.

## 5. Збірка
```bash
flutter build appbundle --release --dart-define=GOOGLE_SERVER_CLIENT_ID=<web-client-id>
```
Файл: `build/app/outputs/bundle/release/app-release.aab`.
Або через GitHub Actions (`.github/workflows/build.yml`): додай секрети `ANDROID_KEYSTORE_BASE64` (`base64 -w0 kuhtyk-upload.jks`), `ANDROID_STORE_PASSWORD`, `ANDROID_KEY_PASSWORD`, `ANDROID_KEY_ALIAS`, `GOOGLE_SERVER_CLIENT_ID`. Готовий AAB буде в Artifacts кожного запуску.

Для кожного нового релізу збільшуй `version:` у `pubspec.yaml` (наприклад `1.0.1+2`; число після `+` має зростати).

## 6. Play Console
Create app → назва «Кухтик», мова українська, App, Free.

**Main store listing** (тексти в `store/listing-uk.md`):
- Іконка 512×512: `store/icon-512.png`
- Feature graphic 1024×500: `store/feature-graphic-1024x500.png`
- Скріншоти телефону: `store/screenshots/`

**App content:**
- Privacy policy: `https://yarnix-sketch.github.io/kuhtyk/privacy.html`
- Ads: No ads
- App access: All functionality available without special access
- Content rating: анкета IARC, категорія Reference/Utility, на всі питання «Ні» → 3+
- Target audience: 13+ (простіше за вимогами, ніж «для дітей»)
- Data safety: Data collected: **No**. Data shared: **No**. (Рецепти зберігаються на пристрої і на власному Диску користувача, розробник їх не отримує.) Encrypted in transit: Yes. Users can request deletion: видалення в додатку.
- Government app / Financial features / Health: No.

**Testing → Closed testing:** створи трек, додай 12+ тестувальників (email-список), завантаж AAB, розішли посилання на тест. Через 14 днів → Apply for production.

## 7. iOS (пізніше)
Потрібні Mac з Xcode і Apple Developer (99 $/рік). Bundle id `ua.kuhtyk.app`. Для Google Drive в `ios/Runner/Info.plist` додати `GIDClientID` (iOS OAuth client) і його reversed client id у `CFBundleURLSchemes`.
