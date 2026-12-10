---
name: cross-platform-single-codebase
description: Use when code must behave correctly on browser, Yandex Games and Android (Capacitor 9) from one TypeScript codebase. Triggers - "platform adapter", "Yandex SDK", "YaGames", "Capacitor", "back button", "pause on hide", "language detection", "works on web but not on Android".
---

# Cross-Platform Single Codebase (CASE №67)

## 1. Purpose
Keep one game codebase that runs on three targets — plain browser, Yandex Games and Android via
Capacitor 9 — with every platform difference isolated behind adapters in `src/platform/`.

## 2. When to use
- Adding any call that depends on the host (storage, language, pause, ads, back button, SDK ready).
- A bug reproduces on only one target.
- Adding a new build mode or a new platform event.

## 3. Tasks it solves
- Designing/extending the `Platform` interface and its `browser`, `yandex`, `android` adapters.
- Yandex lifecycle: `YaGames.init()`, `ysdk.features.LoadingAPI.ready()`,
  `GameplayAPI.start()/stop()`, `game_api_pause` / `game_api_resume` events,
  `ysdk.environment.i18n.lang`, optional `player.setData/getData` cloud saves.
- Android lifecycle: `@capacitor/app` `backButton` and `appStateChange` → autosave + pause.
- Muting audio when the page/app is hidden on every platform.

## 4. Step-by-step method
1. Define the contract in `src/platform/Platform.ts`, e.g.:
   `init(): Promise<void>`, `ready()`, `gameplayStart()`, `gameplayStop()`, `getLanguage(): 'ru'|'en'`,
   `storage: StorageAdapter`, `onPause(cb)`, `onResume(cb)`, `onBack(cb)`, `exitApp?()`.
2. Select the adapter once at boot from `import.meta.env.MODE` (`yandex`, `android`, default
   browser). Use dynamic `import()` so Capacitor/Yandex code is not in other bundles.
3. **Browser:** language from `navigator.language`, pause on `visibilitychange`, localStorage.
4. **Yandex:** load `/sdk.js` from the page, `await YaGames.init()`; call `LoadingAPI.ready()`
   only after the first frame is drawn and input is live; call `GameplayAPI.start()` when the
   player gains control and `stop()` on menus, pause, cutscene-with-menu and dialogs; subscribe
   `ysdk.on('game_api_pause')`/`('game_api_resume')` to pause game + mute; language from
   `environment.i18n.lang` (map anything not `ru`/`be`/`kk`/`uk` → `en`).
5. **Android:** `App.addListener('backButton', …)` → close topmost UI layer, else open pause
   menu, else confirm exit; `App.addListener('appStateChange', ({isActive}) => …)` → on
   inactive: autosave, pause, suspend `AudioContext`; on active: resume only after a user tap.
6. Game code calls `platform.*` only; grep must find no `YaGames`/`Capacitor` outside `src/platform/`.
7. Fallbacks: every adapter method must resolve even if the SDK fails (timeout ~3 s → browser behaviour).

## 5. Quality rules
- Zero platform `if`s in gameplay code.
- Pause is idempotent: multiple pause sources (tab hidden + SDK pause + menu) use a reason set,
  game resumes only when the set is empty.
- Audio muted whenever hidden; restored to user's volumes, not to 1.0.
- Language preference saved by the player overrides auto-detection.
- Touch and keyboard both work on every target.

## 6. Common mistakes
- Calling `LoadingAPI.ready()` before assets/fonts are ready (Yandex moderation rejects).
- Forgetting `GameplayAPI.stop()` during pause menus.
- Resuming `AudioContext` without a user gesture on Android WebView (stays suspended).
- Back button closing the app mid-dialogue.
- Importing `@capacitor/app` statically into the web bundle.

## 7. Tools & tech
- `src/platform/{Platform.ts,browser.ts,yandex.ts,android.ts,index.ts}`.
- Vite modes: `vite build`, `vite build --mode yandex`, `vite build --mode android`.
- Capacitor 9: `@capacitor/core`, `@capacitor/app`, `npx cap sync android`.
- Android SDK `/opt/android-sdk`, JDK 21, `./gradlew assembleDebug`.

## 8. How to verify
- Unit-test adapters with a fake `window.YaGames` and a mocked `@capacitor/app`.
- Playwright: dispatch `visibilitychange` → assert paused + `AudioContext` suspended/muted.
- `grep -rn "YaGames\|Capacitor" src --include=*.ts | grep -v src/platform` returns nothing.
- Build all three modes; inspect that browser bundle has no Capacitor chunk.
- Android debug APK: press back in dialogue, background the app, reopen — autosave present.

## 9. Definition of done
- All three builds succeed and boot to the title screen.
- Pause/mute/autosave behaviour verified on each target.
- No platform-specific code outside `src/platform/`.
