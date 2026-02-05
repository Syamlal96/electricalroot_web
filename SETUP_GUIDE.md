
# Google Sign-In Setup Guide

To enable "Sign in with Google" on Android, you must configure a Firebase Project. This is a security requirement by Google.

## Step 1: Create a Firebase Project
1. Go to the [Firebase Console](https://console.firebase.google.com/).
2. Click **Add project** and name it `ElectricalRoot`.
3. Disable Google Analytics (optional, simplifies setup) and create the project.

## Step 2: Add Android App
1. In the project dashboard, click the **Android Icon** (robot).
2. **Android package name**: Enter `com.example.electrical_root` (This matches your `android/app/build.gradle` config).
3. **App nickname**: `ElectricalRoot App`.
4. **Debug signing certificate SHA-1**:
   - Open your project terminal.
   - Run the following command:
     ```powershell
     cd android
     ./gradlew signingReport
     ```
   - Look for the `SHA1` under `Task :app:signingReport` -> `Variant: debug` -> `Config: debug`.
   - Copy that SHA1 string (e.g., `5E:8F:16:06:2E:A3:CD:2C:4A:0D:54:78:76:BA:AD:6F:47:D1:26:FA`) and paste it into the Firebase field.
5. Click **Register app**.

## Step 3: Add google-services.json
1. Download the `google-services.json` file provided by Firebase.
2. Move this file into your project folder: `android/app/google-services.json`.

## Step 4: Enable Authentication
1. In Firebase Console, go to **Build** -> **Authentication**.
2. Click **Get Started**.
3. Select **Google** from the Sign-in method list.
4. Click **Enable**.
5. Select your support email and **Save**.

## Step 5: Build & Run
Now you can build the APK and run it on your phone.
```powershell
flutter build apk --release
```
