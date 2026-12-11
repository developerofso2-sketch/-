# Ресурсы и лицензии

| Ресурс | Источник | Лицензия |
|---|---|---|
| Движок | Godot Engine 4.8 — godotengine.org | MIT |
| Шрифт Golos Text (Medium, Bold) | Paratype / Google Fonts | SIL Open Font License 1.1 |
| Шрифт Montserrat ExtraBold | Julieta Ulanovsky / Google Fonts | SIL Open Font License 1.1 |
| Звуки (27 файлов в `assets/audio`) | сгенерированы локально программой **earshot 1.0.0** (Leon Lin, MIT) | MIT (программа); модели звуков обучены на записях CC0 1.0 |
| Геометрия, персонажи, анимация, текстуры | созданы процедурно кодом проекта | собственные |
| Иконка `icon.svg` | создана для проекта | собственная |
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
