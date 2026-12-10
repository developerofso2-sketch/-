---
name: release-and-build-engineering
description: Use when building, packaging or releasing CASE №67 - browser build, Yandex Games zip, Android debug/release APK via Capacitor 9 and Gradle, versioning, build modes, CI-style checks. Triggers - "build", "release", "APK", "Gradle", "Capacitor sync", "Yandex zip", "version bump", "deploy", "package", "signing".
---

# Release & Build Engineering (CASE №67)

## 1. Purpose
Produce correct, reproducible builds for all three targets from one codebase, with a fixed
pre-release checklist so no broken build reaches players.

## 2. When to use
- Any build for testing or publishing; changing Vite config, Capacitor config, Android project.
- Build fails, APK white-screens, Yandex upload rejected.

## 3. Tasks it solves
- Browser: `npm run build` (`tsc --noEmit && vite build`) → `dist/`.
- Yandex: `npm run build:yandex` (`vite build --mode yandex` + `scripts/zip-yandex.mjs`) → zip with
  `index.html` at root, relative asset paths (`base: './'`), SDK script `/sdk.js`.
- Android: `vite build --mode android && npx cap sync android && cd android && ./gradlew assembleDebug`
  → `android/app/build/outputs/apk/debug/app-debug.apk`.
- Versioning: `package.json` version ↔ Android `versionCode/versionName` ↔ in-game build label;
  save format version is separate.

## 4. Step-by-step method
1. Pre-flight: `npx tsc --noEmit && npm test && npm run check:content`.
2. Build target. For Android ensure env: `ANDROID_HOME=/opt/android-sdk`, JDK 21 (`java -version`),
   `capacitor.config.ts` `webDir: 'dist'`, appId set; run `npx cap sync android` after every web build.
3. Vite modes: `.env.yandex`, `.env.android` set `VITE_PLATFORM`; `base: './'` for zip/WebView.
4. Ensure fonts and all assets are bundled locally (no CDN); Yandex and WebView may be offline-ish.
5. Run `npm run e2e` against `vite preview` of the browser build.
6. Inspect artefacts: zip contents (`unzip -l`), APK size, `dist/` has no test API / source maps in
   release (or maps excluded from zip).
7. Android release: `./gradlew assembleRelease` / `bundleRelease` with signing config from
   env/keystore outside git; never commit keystores or passwords.
8. Record version, date, commit and checks in a release note (CHANGELOG entry).

## 5. Quality rules
- Same commit builds all targets; no manual edits inside `dist/` or `android/app/src/main/assets`.
- Build is reproducible from a clean checkout (`npm ci`).
- Any failing check blocks the release.
- Version numbers increase monotonically (Android `versionCode` integer +1 every upload).

## 6. Common mistakes
- Absolute `/assets/...` paths → blank screen in Yandex iframe and WebView.
- Forgetting `npx cap sync` → APK contains old web build.
- Wrong JDK (Gradle errors about class file version) — use JDK 21.
- Shipping the debug test API or dev overlay.
- Yandex `LoadingAPI.ready()` missing → moderation rejection.

## 7. Tools & tech
- Vite, TypeScript, `scripts/zip-yandex.mjs`, Capacitor 9 CLI (`npx cap sync android`),
  Gradle wrapper in `android/`, Android SDK `/opt/android-sdk`, JDK 21.
- `aapt2`/`apkanalyzer` from the SDK for APK inspection if needed.

## 8. How to verify
- All pre-flight commands exit 0; build commands exit 0.
- `unzip -l` shows `index.html` at zip root; open the built `dist/index.html` via `vite preview`
  and run e2e smoke.
- APK exists, `apkanalyzer manifest version-name` matches; if an emulator/device is available,
  install and boot to the title screen.
- `grep -r "__case67" dist/` returns nothing for release builds.

## 9. Definition of done
- Artefacts for the requested targets built from one commit, checks green, versions consistent,
  release note written, no secrets in the repo.
