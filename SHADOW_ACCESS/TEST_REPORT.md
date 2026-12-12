# Отчёт о тестировании

## v0.5.0 (12.12.2026)
- `test_runner` 140/140 · `test_menu_flow` 20/20 · `test_campaign` 47/47 · `test_combat` 75/75 ·
  **`test_missions` 89/89** = 371 проверка, 0 провалов (`tools/run_tests.sh`).
- `test_combat` (+37): шесть моделей оружия разные и ориентированы стволом вперёд, анимация смены, дробовик со своим
  магазином и дробью, автоматический огонь при удержании, приближение и затемнение оптики; леска — кнопки нет
  спереди и с оружием в руках, есть за спиной; сцена блокирует управление, включает свою камеру, клипы обоих
  синхронны (игрок тянет, цель борется), цель падает, управление и камера возвращаются; охранник-свидетель срывает
  захват; монета отвлекает.
- `test_missions`: каждая из 5 миссий загружается (без бесконечной загрузки), у каждой своя карта и свой свет/туман,
  20–41 NPC, ≥ 6 ролей, все точки маршрутов связаны, NPC ходят, все сюжетные объекты на месте; «Красный лотос» —
  звонок уводит Бая в кабинет, перила → несчастный случай (не считается убийством), сейф, уход на катере, открытие
  «Монолита»; «Монолит» — жалюзи останавливают пулю, после подъёма выстрел снайперской винтовки сквозь стекло на
  ~26 м убивает цель, стекло бьётся, оценка по выстрелу; «Последний контракт» — рация, кран, предатель отпущен и
  уходит, миссия завершена; цепочка 1→2→3→4→5 и кнопка «Следующая миссия».
- Визуально (Vulkan llvmpipe, 1600×750): по 6 кадров каждой новой карты, сцена с леской, оптика; найдено и
  исправлено: дождь шёл в помещениях, непереведённые названия зон, камуфляжная текстура контейнеров, бликующий
  «мокрый» бетон, повтор сообщения «позвал охрану».
- Производительность (по кадрам выше, программный рендер): 214–620 вызовов отрисовки, 38–172 тыс. треугольников,
  ~215 МБ видеопамяти; сборка уровня 1,0–1,3 с. На телефоне не измерялось.
- APK 0.5.0 (46 МБ, arm64): подпись проверена; экспортированный пакет запущен отдельно — финальная миссия грузится.
  На реальном телефоне **не запускался**.

## v0.4.0 (11.12.2026)
- `test_runner`: 134/134 · `test_menu_flow`: 20/20 · `test_campaign`: 47/47 · **`test_combat`: 38/38** — модели
  (0 примитивов, 26 тел Kenney + 8 моделей охраны, 8 сочетаний тело/лицо, у всех библиотеки анимаций), пистолет
  (в руке, 12/36, выстрел в голову = убийство + красный маркер, в корпус = ранение + серый маркер, паника раненого,
  перезарядка, убрать), обыск тела (униформа + ключ-карта, один раз, карта даёт доступ), переодевание (сообщение
  только после смены, модель меняется, администратор: шкафчик → синий костюм → доступ на офисный этаж, HUD), реакции
  (гость, нашедший тело, паникует; охрана реагирует на оружие), камера не заходит за стены (60/60 ракурсов в каждой миссии).
- Визуальная проверка (Vulkan llvmpipe, 1600×750): NPC в холле, пистолет в руке с прицелом и маркером KILL, облик
  администратора и официанта, инвентарь. Найдено и исправлено: белый пистолет (цвета FBX не импортируются —
  материалы назначены в коде), баннер подозрения наезжал на заголовок миссии.
- Известное предупреждение движка: `Condition "p_elem->_root" is true` (self_list.h) — ~25 раз в первом физическом
  кадре после закрытия брифинга. Было и в 0.3.0; на игру не влияет. Не связано с пистолетом, моделями Kenney,
  светом, физдвижком (Jolt и GodotPhysics дают одно и то же); возникает только при одновременном наличии коллайдеров
  NPC и створок дверей. Причина внутри движка не найдена.
- APK 0.4.0 — см. ниже; на реальном телефоне **не запускался**.

## v0.3.0 (11.12.2026)
- `test_runner`: 134/134 · `test_menu_flow`: 20/20 (регрессия бесконечной загрузки) · `test_campaign`: 47/47
  (радар по реальным координатам, вращение, маркеры исчезают, стрелки этажа, флаги кампании, выбор в разборе,
  геометрия и граф NPC отеля, лестница, полное прохождение миссии 2 ботом).
- APK 0.3.0: подпись и манифест проверены. На реальном телефоне **не запускался**.

# Отчёт о тестировании — v0.1.1

## Что проверено фактически
| Проверка | Как | Результат |
|---|---|---|
| Импорт проекта, компиляция всех скриптов | `godot --headless --import` | без ошибок |
| Запуск игры с автостартом миссии, 600 кадров | headless | без ошибок скриптов |
| Автотесты: данные, доступ, подозрение, сохранения, геометрия, движение, лестницы, стены, камера, двери, лифт, NPC, восприятие, 2 полных прохождения ботом, тревога и задержание, контрольная точка | `tools/run_tests.sh` (`--fixed-fps 60`) | **128 / 128 прошло** |
| Проверка, что тест-раннер ловит падения | ранние прогоны с реальными ошибками давали exit 1 | работает |
| Визуальная проверка 21 кадра (меню, площадь, холл, ресторан, конференц-зал, кухня, персонал, коридор, галерея, офис, архив, серверная, терраса, погрузка, лестница, крупный план, инвентарь, пауза, настройки, диалог, итоги) | Mobile-рендерер на Vulkan (llvmpipe, программный) под Xvfb, 1600×750 | рендерится, исправлено: пересвет холла, ширина кнопок меню, панель целей, подсказка поверх кнопки |
| Нагрузка рендера (по кадрам выше) | `RenderingServer.get_rendering_info` | 140–520 вызовов отрисовки, 42–260 тыс. треугольников на кадр (было до 1900 вызовов) |
| Экспорт PCK и запуск только из него | `--export-pack` + `--main-pack` | данные, звуки, шрифты на месте, без ошибок |
| Сборка APK | `tools/build_apk.sh` | 28 МБ, arm64-v8a, targetSdk 36, подпись `apksigner verify` — OK |

## Что НЕ проверено (честно)
- **Запуск на реальном телефоне** (POCO X6 5G или любом Android): в облачном контейнере нет
  устройства и эмулятора с GPU. Реальные FPS, нагрев, расход батареи и поведение мультитача на
  живом экране неизвестны.
- Рендер проверялся программным Vulkan (llvmpipe); у Adreno 710 возможны отличия в тенях/стекле.
- Звук не прослушивался на устройстве (в контейнере нет аудиовыхода); файлы проверены генератором.
- Ручной «живой» плейтест с пальцами — только автоматизированный (боты и скриптовые проверки).

## Подробный список автотестов (последний прогон)
== SHADOW ACCESS tests ==
-- data
- ✅ 5 outfits loaded
- ✅ items loaded
- ✅ NPC cast loaded (28)
- ✅ mission loaded
- ✅ RU has every EN key
- ✅ EN has every RU key
- ✅ dialogue item exists: archive_code
- ✅ all data strings localised []
- ✅ NPC roles and dialogs exist
- ✅ language ru resolves
- ✅ language en resolves
-- access
- ✅ civilian not allowed in EVENT
- ✅ guest pass grants EVENT
- ✅ waiter allowed in SERVICE
- ✅ waiter not allowed in OFFICE
- ✅ technician allowed in TECH
- ✅ no outfit opens SECURE: civilian
- ✅ no outfit opens SECURE: waiter
- ✅ no outfit opens SECURE: technician
- ✅ no outfit opens SECURE: security
- ✅ no outfit opens SECURE: administrator
- ✅ technician opens tech doors
- ✅ tech key opens tech doors
- ✅ waiter cannot open tech doors
- ✅ staff card calls elevator
- ✅ manager card opens archive
- ✅ security cannot open archive
-- suspicion
- ✅ guard reacts to trespass
- ✅ allowed + calm = no suspicion
- ✅ guests ignore trespass
- ✅ running is noticed
- ✅ closer = faster
- ✅ chef sees through a waiter disguise up close
- ✅ compromised outfit recognised by guards
- ✅ state NORMAL
- ✅ state NOTICED
- ✅ state SUSPICIOUS
- ✅ guard INVESTIGATING
- ✅ civilian stays SUSPICIOUS
- ✅ guard ALERT
- ✅ in cone ahead
- ✅ not seen behind
- ✅ not seen beyond range
-- saves
- ✅ no save -> empty
- ✅ save written
- ✅ save round-trip
- ✅ save version stamped
- ✅ corrupted save falls back to backup
- ✅ v1 save migrated
- ✅ future version refused
- ✅ save without mission refused
-- world
- ✅ game world created
- ✅ all NPCs spawned
- ✅ level has collision (247 shapes)
- ✅ merged level meshes: 269 draw groups
- ✅ floor under every waypoint []
- ✅ NPC paths clear of walls/furniture []
- ✅ waypoint graph connected []
- ✅ routine stops exist []
- ✅ interactables near the walkable graph []
- ✅ zone lookup: lobby
- ✅ zone lookup: archive (upper)
- ✅ zone lookup separates floors
- ✅ player stands on the plaza
- ✅ player at ground height (y=0.00)
- ✅ joystick forward walks toward camera forward
- ✅ legs animate while walking
- ✅ running is faster (4.3 m/s)
- ✅ crouch lowers the body
- ✅ grand stair climbable (y=4.22)
- ✅ service stair climbable (y=4.21)
- ✅ walls block the player (z=4.42)
- ✅ camera kept inside the room (z=4.33)
- ✅ main door opens when approached
- ✅ main door closes when nobody is near
- ✅ tech door locked for a visitor
- ✅ tech key unlocks the tech door
- ✅ elevator refuses without access
- ✅ elevator rides to the office floor
- ✅ NPCs follow their routines (24 moved in 25 s)
- ✅ NPCs show varied states ["WALKING", "OBSERVING", "WORKING", "TALKING", "IDLE"]
- ✅ NPC heights valid []
- ✅ chef notices a trespasser (1.51)
- ✅ reason given: reason_trespass
- ✅ suspicion decays out of sight (0.00)
-- bot playthrough (waiter -> technician route)
- ✅ focus invitation
- ✅ took the invitation
- ✅ objective: entered the reception
- ✅ focus waiter locker
- ✅ changed into the waiter uniform
- ✅ focus tech key
- ✅ took the technician's key
- ✅ focus technician locker
- ✅ changed into the technician uniform
- ✅ objective: reached the office floor
- ✅ focus email terminal
- ✅ learned the archive code
- ✅ archive locked before the code
- ✅ focus keypad
- ✅ keypad unlocked the archive
- ✅ focus report
- ✅ took the Meridian report
- ✅ confirm objective unlocked
- ✅ focus server terminal
- ✅ information confirmed
- ✅ escape objective unlocked
- ✅ mission completed via the loading dock
- ✅ exit recorded
- ✅ 5 optional tasks tracked
- ✅ end screen shown
-- bot playthrough B (pass -> elevator -> manager card -> speech -> plaza)
- ✅ focus schedule board
- ✅ read the schedule
- ✅ focus staff keycard
- ✅ took the staff keycard
- ✅ focus elevator panel
- ✅ rode the elevator as a visitor with a staff card
- ✅ focus manager keycard
- ✅ took the manager's keycard
- ✅ manager card opens the archive
- ✅ focus report (route B)
- ✅ confirmed by listening to the speech
- ✅ mission completed via the plaza
-- caught / checkpoint
- ✅ checkpoint saved
- ✅ checkpoint stores player position
- ✅ alert raises the alarm
- ✅ 'no alarms' fails on alarm
- ✅ guard catches the player (26 frames)
- ✅ caught screen shown
== Results: 128 passed, 0 failed ==
