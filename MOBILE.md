# Hum as an Android + iPhone app (Capacitor)

The app is a thin native shell (Capacitor) that opens your Vercel site full-screen.
Because it loads your live site, **every web update you deploy on Vercel shows up in the app instantly**.
You only rebuild the app when you change native things (icons, permissions, app name).

## One-time setup
1. Install **Node 22+** (nodejs.org). For Android install **Android Studio**. For iPhone you need a **Mac with Xcode**.
2. In this folder run: `npm install`
3. **Supabase → Authentication → URL Configuration → Redirect URLs:** add `com.hum.app://login` and save.
   (This is how Google sign-in returns to the app. Google Cloud needs no change.)
4. Open `capacitor.config.json` and check `server.url` is your Vercel address.

## Android
1. `npx cap sync android` then `npx cap open android` (opens Android Studio; wait for Gradle to finish).
2. **Try it:** plug in a phone with USB debugging on and press ▶ Run.
3. **Share an APK:** Build → Build Bundle(s) / APK(s) → Build APK(s). Send the `.apk` to phones.
4. **Play Store:** Build → Generate Signed Bundle → *Android App Bundle*. Create a keystore and **back it up**
   (lose it and you can't update the app). Upload the `.aab` in Play Console (one-time $25 developer fee).

## iPhone
1. `npx cap sync ios` then `npx cap open ios` (opens Xcode on a Mac).
2. Select the **App** target → *Signing & Capabilities* → choose your Team (a free Apple ID works for testing on your own phone).
3. Pick your iPhone and press ▶ Run. For TestFlight / the App Store you need the Apple Developer Program ($99/year):
   Product → Archive → Distribute App.
4. No Mac? Use a cloud build service that offers macOS (for example Codemagic or Xcode Cloud).

## Changing names
- App name: `capacitor.config.json` (`appName`), then `npx cap sync`.
- App id (`com.hum.app`): change it in `capacitor.config.json`; for Android also `applicationId` in `android/app/build.gradle`;
  for iPhone the Bundle Identifier in Xcode. The sign-in link `com.hum.app://login` can stay as it is.
- Icons / launch screen: replace the images in `assets/` and run `npm run assets`.

## What to know
- **Pop-out windows and dragging are turned off on phones.** Tap a person's tile to enlarge it instead.
- **Screen sharing can't be started from a phone app** (phone web views don't offer it). Phones can still watch others' shares.
- **Background music:** YouTube pauses its player when the app is in the background or the phone locks. The app keeps the screen awake while you're in a room.
- **Apple review:** Apple sometimes rejects apps that only wrap a website. If that happens, explain the live voice/video, sign-in and camera/mic features, or ship to testers through TestFlight.
- Google sign-in opens in the phone's browser and returns to the app. Google blocks sign-in inside embedded views, so this is required.

## Test checklist
Sign in as guest and with Google · allow mic/camera prompts · join the same room from two phones · hold-to-talk · camera on · queue a song · tap a tile to enlarge · rotate the phone.
