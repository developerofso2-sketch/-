# Сборка и установка

## Установка на телефон (POCO X6 5G)
1. Скачайте `ShadowAccess.apk` на телефон.
2. Откройте файл. Если Android спросит — разрешите установку из этого источника
   (Настройки → Приложения → Особые права → Установка неизвестных приложений → ваш браузер или файловый менеджер).
3. Нажмите «Установить». Если MIUI/HyperOS предупредит о «неизвестном приложении» — это обычное
   предупреждение для APK вне магазина: приложение подписано собственным ключом проекта.
4. Запуск — иконка SHADOW ACCESS. Игра горизонтальная, экран не гаснет во время игры.

Обновление: новая версия ставится поверх, если подписана тем же ключом. Ключ лежит вне git
(`/root/keys` в контейнере). Если контейнер пересоздан и ключ потерян, новую сборку придётся
ставить после удаления старой — сохранения при этом пропадут.

## Сборка APK (Linux, без Android Studio)
Требуется JDK 17+ (`java -version`).
```bash
cd SHADOW_ACCESS
bash tools/setup_build_env.sh   # Godot 4.8 + шаблоны Android + Android SDK 36 + ключи (~1.5 ГБ загрузки)
bash tools/run_tests.sh         # 128 автотестов, должно быть 0 failed
bash tools/build_apk.sh         # -> build/android/ShadowAccess.apk (release, arm64-v8a, подписан)
```
Параметры экспорта — `export_presets.cfg` (пакет `com.shadowaccess.game`, только arm64-v8a,
immersive mode, сенсорная ориентация landscape). Пароли ключа передаются через переменные
`GODOT_ANDROID_KEYSTORE_RELEASE_PATH/USER/PASSWORD` и в репозиторий не попадают.

## Через редактор Godot (если появится ПК)
1. Godot 4.8 → Import → `SHADOW_ACCESS/project.godot`.
2. Editor → Manage Export Templates → установить 4.8.
3. Editor Settings → Export → Android: путь к Android SDK и JDK.
4. Project → Export → Android → Export Project (release).

## Снимки экрана для проверки (разработка)
```bash
xvfb-run -a godot --path . --resolution 1600x750 -- --shots=shots.json --shots-dir=/tmp/shots
```
Формат `shots.json` описан в `scripts/core/debug_capture.gd`. Печатает число вызовов отрисовки и треугольников.
