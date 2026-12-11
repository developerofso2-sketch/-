# CROSSFIRE

3D FPS Arena для Android, яркий low-poly. Движок: **Godot 4.7.2** (GDScript, рендер GL Compatibility).
Текущий этап: **STAGE 01 — играбельная тренировка** (v0.1.0). Всего этапов: 10.

![STAGE 01](docs/screenshots/stage01_contact_sheet.jpg)

## Что есть в игре сейчас
- **Главное меню**: PLAY (выбор стороны T/CT, число целей 1–16, движущиеся цели, старт), SELECT MODE
  (TRAINING доступен, DEATHMATCH / TEAM ARENA / RANKED показаны как заблокированные — это не готовые режимы),
  AGENTS (3D-превью двух агентов, выбор стороны), SETTINGS (громкость общая/эффекты/интерфейс,
  чувствительность обзора и прицела, инверсия Y, масштаб рендера, FPS). Настройки сохраняются в `user://settings.cfg`.
- **TRAINING** на модели полигона пользователя (`assets/models/maps/polygon.glb`): три зоны —
  A (близко, западный зал), B (средне, дальний зал за барьером), C (длинный коридор до ~135 м).
- **Игрок**: FPS-камера, ходьба, прыжок, присед (переключатель), прицел (переключатель, зум FOV), стрельба
  hitscan с темпом/разбросом/магазином, перезарядка, оригинальный low-poly «тренировочный бластер».
- **Мобильное управление** (мультитач): плавающий джойстик слева, зона обзора справа, кнопки ACTION (огонь,
  удержание = автоогонь, свайп по кнопке тоже поворачивает камеру), AIM, JUMP, CROUCH, RELOAD. Учитываются
  вырезы экрана (safe area).
- **Манекены** T/CT: здоровье, зоны попадания (голова ×2.5, корпус, конечности ×0.75), вспышка и отклонение
  при попадании, анимации idle / падение / подъём (созданы в Godot), полоска здоровья, часть целей движется.
  Выбрали T — появляются CT, выбрали CT — появляются T.
- **Маркеры**: белый крест — попадание, красный крест — устранение; в центре, с плавным появлением и затуханием.
- **HUD**: режим, сторона, таймер, попадания, цели осталось, точность, здоровье, патроны, RESTART, пауза,
  экран «TRAINING COMPLETE» со статистикой.
- **Звук**: все звуки синтезируются кодом при запуске (оригинальные, без чужих сэмплов).

## Структура
```
project.godot            настройки, автозагрузки, InputMap, слои физики
export_presets.cfg       пресет Android (arm64-v8a, debug-подпись)
data/                    TrainingConfig (.gd + .tres) — все игровые числа: урон, HP, темп, маркеры, скорость…
scenes/menu/             main_menu.tscn
scenes/training/         training.tscn (режим), training_polygon.tscn (карта + маркеры спавна, правятся в редакторе)
scenes/player/           player.tscn
scenes/targets/          target_dummy.tscn
scripts/autoload/        Settings, GameManager (режимы, стороны, переходы), AudioManager (синтез звука)
scripts/systems/         HitDetection, Hurtbox, HitInfo, Effects, AudioBuses
scripts/player/          Player, FPSCamera, BlasterView
scripts/targets/         TargetDummy, DummyVisual (заменяемая модель)
scripts/ui/              HUD, MobileControls, HitMarker, Crosshair, SettingsPanel, UITheme
scripts/menu/            MainMenu, MenuBackground, AgentPreview
scripts/training/        Training (счёт, рестарт, финиш), TrainingPolygon (импорт и дополнение карты)
tests/                   test_runner (80 функциональных проверок), qa_screens (скриншоты)
tools/                   setup_env.sh, build_android.sh, run_tests.sh, inspect_glb.gd, map_probe.gd
```

## Как запустить / собрать (делает Claude в облачном окружении)
```bash
bash tools/setup_env.sh          # Godot 4.7.2 + шаблоны + Android SDK + ключ + gamedev-skills (~5 мин)
bash tools/run_tests.sh          # 80 проверок headless; --screens DIR — скриншоты 20:9, 16:9, 4:3
bash tools/build_android.sh      # build/android/crossfire-stage01-debug.apk (подписан debug-ключом)
godot --path .                   # запуск на ПК (мышь эмулирует касания)
```
На телефоне: установить APK (разрешить установку из этого источника), горизонтальная ориентация.

## Как заменить манекен на свою модель
`TargetDummy.visual_scene` — любая сцена; если у неё есть `build(team)`, её вызовут с "T"/"CT".
Хитбоксы и здоровье не зависят от модели.

## Лицензии и авторство
- Карта: «Polygon» by frostychaos144 (Sketchfab), CC BY 4.0 — использована без изменения файла,
  исправления материалов и коллизий делаются при загрузке. Указано в SETTINGS → CREDITS.
- Шрифты Oswald, Montserrat — SIL OFL. Остальное (агенты, бластер, укрытия, звуки, UI) — оригинальное.

Статус и решения этапа: [docs/STAGE01_REPORT.md](docs/STAGE01_REPORT.md).
