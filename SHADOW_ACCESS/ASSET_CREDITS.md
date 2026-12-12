# Ресурсы и лицензии

| Ресурс | Источник | Лицензия |
|---|---|---|
| Движок | Godot Engine 4.8 — godotengine.org | MIT |
| Шрифт Golos Text (Medium, Bold) | Paratype / Google Fonts | SIL Open Font License 1.1 |
| Шрифт Montserrat ExtraBold | Julieta Ulanovsky / Google Fonts | SIL Open Font License 1.1 |
| Звуки (большинство файлов `assets/audio`, кроме перечисленных ниже) | сгенерированы локально программой **earshot 1.0.0** (Leon Lin, MIT) | MIT (программа); модели звуков обучены на записях CC0 1.0 |
| Геометрия, персонажи, анимация, текстуры | созданы процедурно кодом проекта | собственные |
| Иконка `icon.svg` (до 0.3.0) | создана для проекта | собственная |
| Тексты, диалоги, сюжет, имена | созданы для проекта, вымышлены | собственные |

## Записи CC0, на которых построены звуки earshot
Earshot не включает аудиозаписи: каждая модель — несколько килобайт параметров, проанализированных
из одной записи в общественном достоянии (CC0). Используемые семейства и их записи:
- `step/tile` — «R10-05-Footsteps on Hard Tile Floor» (craigsmith, Freesound), «Footsteps, Tile, Male Sneakers, Slow Pace» (SpliceSound, Freesound) — CC0
- `step/concrete` — «Footsteps, Shoe on Concrete», «Step, Shoe on Stone Staircase» (BigSoundBank) — CC0
- `cloth/rustle` — Kenney «RPG Audio» (kenney.nl) — CC0
- `whoosh/airy`, `cafe/busy`, `city/distant`, `room_tone/quiet`, `fridge/hum`, `dishwasher/run`, `applause/audience`,
  `elevator/ding`, `buzzer/deny`, `lock/key`, `page/turn`, `leather/grab`, `cupboard/shut`, `drawer/wood`,
  `keyboard/desktop`, `type/light` — записи CC0 (BigSoundBank, Freesound и др.); полный список авторов и ссылок —
  в установленном пакете earshot: `earshot/data/resyn/CREDITS.md`.
- Тональные сигналы (`success/*`, `error/fall`, `warning/pulse`, `tap/tone`, `open/lift`, `close/drop`) и музыка
  `bed/warm` — инструменты, обученные на нотах Versilian Studios VCSL (CC0): `earshot/data/notes/CREDITS.md`.

Материалы HITMAN или других коммерческих игр не используются.

## Добавлено в 0.2.0
| Ресурс | Источник | Лицензия |
|---|---|---|
| `assets/models/characters/security_guard.glb` (модель охранника; также тело героя с перекраской одежды) | «Security Guard – Rigged 3D Model», автор **Q.SARDOR**, https://sketchfab.com/3d-models/security-guard-rigged-3d-model-1e3307732bbf4453b30f021bfec5bcaf (файл из папки пользователя на Google Drive) | **CC BY 4.0**: указание автора обязательно (есть в титрах игры) |
| `assets/animations/ual_standard.glb` — Universal Animation Library [Standard] | Quaternius, https://opengameart.org/content/universal-animation-library | CC0 1.0 |
| `assets/audio/music_menu.ogg` — «Espionage» | HaelDB, https://opengameart.org/content/espionage | CC0 1.0 (громкость выровнена) |
| `assets/audio/music_alarm.ogg` — «Covert Operations» | artisticdude, https://opengameart.org/content/covert-operations | CC0 1.0 (громкость выровнена) |
| `ui_switch.ogg`, `ui_confirm.ogg`, `ui_notify.ogg` | earshot 1.0.0 (MIT), тональные модели по нотам VCSL (CC0) | MIT / CC0 |
| `assets/ui/menu_background.jpg` | рендер серверной ALTAIR CENTER движком проекта | собственный |

## Не использовано и почему
- `hitman_blood_money.glb` (Sketchfab, 00amza): фанатская модель персонажа HITMAN (IO Interactive). Метка CC-BY
  загрузившего не даёт прав на чужого персонажа; по правилам проекта материалы HITMAN не используются.
- `pistol__usp-s_weapon_model_cs2.glb` (Sketchfab, 6lucius): модель, извлечённая из Counter-Strike 2 (внутри пути
  `weapons/models/usp_silencer/...vmdl_c`), — ресурс Valve; права у загрузившего отсутствуют.
- Второе изображение из сообщения (промо-кадр HITMAN 3 с Агентом 47) — собственность IO Interactive; фон меню заменён
  собственным рендером в похожем настроении. Свой фон: замените `assets/ui/menu_background.jpg` (любое соотношение
  сторон, масштабируется без искажений).

## Добавлено в 0.4.0
| Ресурс | Источник | Лицензия |
|---|---|---|
| `assets/models/kenney/character-*.glb`, `anim_*.glb`, скины `*.png` — тела NPC (женское, среднее, крупное, худое), 9 лиц/скинов | Kenney, «Animated Characters Protagonists 1.2» и «Animated Characters 1/3» (kenney.nl; файлы с зеркала OpenGameArt: `kenney_animated-characters-protanogists-1.2.zip`, `kenney_animated-characters-1.zip`, `kenney_animated-characters-3.zip`) | CC0 1.0 (`LICENSE_Kenney_CC0.txt`) |
| `assets/models/kenney/outfit_mask.png`, `assets/shaders/outfit_recolor.gdshader` | созданы для проекта (маска зон одежды для перекраски формы) | собственные |
| `assets/models/weapons/pistol.fbx` — пистолет (глушитель и материалы добавлены в коде) | Quaternius, «FPS Pack» (OpenGameArt, `FPS Pack_0.zip`) | CC0 1.0 |
| `weapon_shot.ogg` | «silencer.wav», автор **bart**, OpenGameArt | CC0 1.0 (громкость выровнена) |
| `weapon_reload.ogg` | «gunreload1.wav», автор **SpringySpringo**, OpenGameArt | CC0 1.0 |
| `step_tile_1..4.ogg` (заменили сгенерированные шаги) | «Footsteps», автор **GboxMikeFozzy**, OpenGameArt | CC0 1.0 |
| `door_open`, `weapon_draw`, `weapon_holster`, `weapon_empty`, `bullet_impact`, `hit_kill`, `hit_tick`, `pickup` | «100 CC0 metal and wood SFX», автор **rubberduck**, OpenGameArt (`100-CC0-wood-metal-SFX.zip`) | CC0 1.0 |
| Иконка приложения `icon_1024.png`, `icon_192.png`, `icon_fg_432.png` | создана для проекта (замочная скважина, силуэт пистолета, монограмма SA шрифтом Montserrat) | собственная (шрифт — OFL) |

### Не использовано в 0.4.0
- Изображение для иконки из сообщения — официальный ключевой арт HITMAN с Агентом 47 (IO Interactive). Персонаж и
  арт защищены авторским правом, в APK не вставлены; сделана собственная иконка в той же нуар-стилистике.
- Реалистичные модели людей с Sketchfab (CC BY: «Eric Rigged 001», «Claudia Rigged 002», «Carla Rigged 001»,
  «Business Man low poly») — скачивание с Sketchfab требует API-токена аккаунта; без него не скачивались.
- kenney.nl напрямую недоступен из среды сборки, использовано официальное зеркало на OpenGameArt.

## Добавлено в 0.5.0
| Ресурс | Источник | Лицензия |
|---|---|---|
| `assets/models/weapons/revolver.fbx`, `p90.fbx`, `rifle.fbx`, `shotgun.fbx`, `sniperrifle.fbx` (вместе с `pistol.fbx` — шесть разных моделей оружия; цвета, глушители и хват заданы в коде) | Quaternius, «FPS Pack» (OpenGameArt, `FPS Pack_0.zip`), `LICENSE_Quaternius_FPS_Pack_CC0.txt` | CC0 1.0 |
| `assets/textures/pbr/*` — бетон, асфальт, паркет, металлические плиты, плитка, мрамор, кирпич, доски, ковёр, гофрированная сталь, брусчатка, рифлёный лист (цвет, нормали, шероховатость, уменьшены до 512 px) | ambientCG (ambientcg.com): Concrete034, Asphalt025C, WoodFloor051, MetalPlates006, Tiles074, Marble012, Bricks076C, Planks023A, Carpet016, CorrugatedSteel005, PavingStones130, DiamondPlate008C; `LICENSE_ambientCG_CC0.txt` | CC0 1.0 |
| Звуки оружия и событий: `shot_revolver`, `shot_smg`, `shot_rifle`, `shot_shotgun`, `shot_sniper`, `reload_rifle`, `wire_pull`, `struggle`, `coin_throw`, `chips`, `ship_horn`, `thunder`, `metal_drop`, `crash`, `zap`, `glass_break`, `phone_ring`, `explosion` | сгенерированы локально earshot 1.0.0 (MIT; модели звуков по записям CC0) | MIT / CC0 |
| Атмосфера: `amb_rain`, `amb_rooftop`, `amb_port`, `amb_club` | earshot 1.0.0 (MIT; записи CC0) | MIT / CC0 |
| `shotgun_pump.ogg` | `weapon_reload.ogg` (SpringySpringo, CC0) с понижением высоты | CC0 1.0 |
| Карты «Красный лотос», «Монолит», «Последний контракт», сюжет, персонажи, диалоги | созданы для проекта | собственные |
