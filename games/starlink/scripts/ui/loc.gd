class_name Loc
## UI language. English strings are the keys; Russian is looked up here. Unknown keys stay as they are.
## Language: settings.lang = "ru" / "en" / "" (auto from the phone's locale).

const RU := {
	"Search: name, ultimate, trait": "Поиск: имя, ульта, свойство", "No ships match the search.": "Ничего не найдено.", "TRAIT": "СВОЙСТВО",
	"Iron": "Железо", "Bronze": "Бронза", "Silver": "Серебро", "Platinum": "Платина", "Diamond": "Алмаз",
	"Ascendant": "Восходящий", "Immortal": "Бессмертный", "Radiant": "Сияющий", "Legend": "Легенда", "Champion": "Чемпион",
	"Master": "Мастер", "Grandmaster": "Грандмастер", "Supreme": "Верховный",
	"Open space. Nothing between you and them.": "Открытый космос. Между вами — ничего.",
	"Drifting pink gas clouds. Pretty, and distracting.": "Розовые газовые облака. Красиво — и отвлекает.",
	"Four rocks block shots. Use them as cover.": "Четыре скалы гасят выстрелы. Прячься за ними.",
	"A planet below the battle bends every shot toward the centre.": "Планета под полем боя притягивает выстрелы к центру.",
	"Hull panels shield part of each half.": "Броневые панели прикрывают часть каждой половины.",
	"Almost no light. Read the glow of the shots.": "Почти нет света. Следи за свечением выстрелов.",
	"Reached wave %d  ·  %d drones destroyed": "Волна %d  ·  сбито дронов: %d",
	"Best wave: %d": "Лучшая волна: %d",
	"Damage dealt %d  ·  Ultimates %d": "Урон %d  ·  Ульты %d",
	"DOWN": "СБИТ", "ALLY": "СОЮЗНИК",
	"PLAY": "ИГРАТЬ", "START GAME": "ИГРАТЬ", "LOCAL MULTIPLAYER": "ИГРА НА 2 ТЕЛЕФОНАХ", "2 PHONES": "2 ТЕЛЕФОНА",
	"TRAINING": "ТРЕНИРОВКА", "HANGAR": "АНГАР", "SHIP COLLECTION": "КОЛЛЕКЦИЯ", "ACHIEVEMENTS": "ДОСТИЖЕНИЯ",
	"SETTINGS": "НАСТРОЙКИ", "CREDITS": "АВТОРЫ", "BACK": "НАЗАД", "REMATCH": "РЕВАНШ", "LAUNCH": "В БОЙ",
	"TWO PHONES  ·  ONE BATTLEFIELD": "ДВА ТЕЛЕФОНА  ·  ОДНО ПОЛЕ БОЯ",
	"MODE": "РЕЖИМ", "DIFFICULTY": "СЛОЖНОСТЬ", "ARENA": "АРЕНА", "EASY": "ЛЕГКО", "NORMAL": "НОРМА", "HARD": "СЛОЖНО", "EXPERT": "ЭКСПЕРТ",
	"DUEL": "ДУЭЛЬ", "SURVIVAL": "ВЫЖИВАНИЕ", "CO-OP": "КООПЕРАТИВ", "CHAOS": "ХАОС",
	"Best of three against the CPU.": "До двух побед против компьютера.",
	"Endless drone waves. How far can you go?": "Бесконечные волны дронов. Как далеко ты зайдёшь?",
	"You and a CPU wingman hold the middle line.": "Ты и напарник-компьютер держите центр.",
	"Duel, but the rules change every 12 seconds.": "Дуэль, но правила меняются каждые 12 секунд.",
	"CHANGE SHIP": "СМЕНИТЬ КОРАБЛЬ", "SHIP": "КОРАБЛЬ", "SELECT SHIP": "ВЫБРАТЬ", "SELECTED": "ВЫБРАН", "COLOUR": "ЦВЕТ", "RESET": "СБРОС",
	"HULL": "КОРПУС", "SPEED": "СКОРОСТЬ", "FIREPOWER": "ОГОНЬ", "ULT GAIN": "ЗАРЯД УЛЬТЫ", "CHARGE TIME": "ВРЕМЯ ЗАРЯДА",
	"WEAPON": "ОРУЖИЕ", "ULTIMATE": "УЛЬТИМЕЙТ",
	"BALANCED": "БАЛАНС", "HEAVY": "ТЯЖЁЛЫЙ", "ENERGY": "ЭНЕРГИЯ", "SPECIALIZED": "СПЕЦ", "EXPERIMENTAL": "ЭКСПЕРИМЕНТ",
	"PILOT NAME": "ИМЯ ПИЛОТА", "NAME": "ИМЯ", "MUSIC": "МУЗЫКА", "SOUND EFFECTS": "ЗВУКИ", "MUTE ALL SOUND": "ВЫКЛЮЧИТЬ ВЕСЬ ЗВУК",
	"VIBRATION": "ВИБРАЦИЯ", "SCREEN SHAKE": "ТРЯСКА ЭКРАНА", "CONTROLS": "УПРАВЛЕНИЕ", "TILT (gyroscope)": "НАКЛОН (гироскоп)",
	"TOUCH (joystick)": "КАСАНИЕ (джойстик)", "TILT SENSITIVITY": "ЧУВСТВИТЕЛЬНОСТЬ НАКЛОНА", "CALIBRATE TILT": "КАЛИБРОВКА НАКЛОНА",
	"INVERT LEFT/RIGHT": "ИНВЕРСИЯ ВЛЕВО/ВПРАВО", "INVERT UP/DOWN": "ИНВЕРСИЯ ВВЕРХ/ВНИЗ", "GRAPHICS": "ГРАФИКА", "HIGH": "ВЫСОКАЯ", "LOW": "ЭКОНОМ",
	"LANGUAGE": "ЯЗЫК", "RESET SETTINGS": "СБРОСИТЬ НАСТРОЙКИ", "AUTO FIRE (touch mode)": "АВТОСТРЕЛЬБА (режим касания)",
	"LEFT-HANDED (touch mode)": "ДЛЯ ЛЕВШИ (режим касания)", "Settings reset": "Настройки сброшены",
	"CALIBRATION": "КАЛИБРОВКА", "Hold the phone the way you will play, then tap the button.": "Держи телефон так, как будешь играть, и нажми кнопку.",
	"SET NEUTRAL": "ЗАПОМНИТЬ ПОЛОЖЕНИЕ", "Now tilt the phone to the RIGHT and hold.": "Теперь наклони телефон ВПРАВО и держи.",
	"Now tilt the TOP of the phone AWAY from you and hold.": "Теперь наклони ВЕРХ телефона ОТ СЕБЯ и держи.",
	"Done! Try it: the ship follows your tilt.": "Готово! Проверь: корабль слушается наклона.", "DONE": "ГОТОВО", "AGAIN": "ЗАНОВО",
	"Tilt was too small — tilt further and try again.": "Слишком слабый наклон — наклони сильнее и повтори.",
	"This phone has no tilt sensor. Use TOUCH controls.": "В этом телефоне нет датчика наклона. Включи управление КАСАНИЕМ.",
	"TAP = SHOOT   ·   HOLD = ULTIMATE   ·   TILT = FLY": "ТАП = ВЫСТРЕЛ   ·   ДЕРЖИ = УЛЬТА   ·   НАКЛОН = ПОЛЁТ",
	"ULTIMATE READY": "УЛЬТИМЕЙТ ГОТОВ", "HOLD TO CHARGE": "ДЕРЖИ, ЧТОБЫ ЗАРЯДИТЬ", "CHARGING": "ЗАРЯД", "RECHARGING": "ПЕРЕЗАРЯДКА",
	"FIRE": "ОГОНЬ", "PAUSED": "ПАУЗА", "RESUME": "ПРОДОЛЖИТЬ", "RESTART": "ЗАНОВО", "MAIN MENU": "ГЛАВНОЕ МЕНЮ", "PLAY AGAIN": "ЕЩЁ РАЗ",
	"VICTORY": "ПОБЕДА", "DEFEAT": "ПОРАЖЕНИЕ", "DRAW": "НИЧЬЯ", "GAME OVER": "ИГРА ОКОНЧЕНА", "ROUND WON": "РАУНД ВЫИГРАН",
	"ROUND LOST": "РАУНД ПРОИГРАН", "GET READY": "ПРИГОТОВЬСЯ", "GO!": "ВПЕРЁД!", "ROUND": "РАУНД", "WAVE": "ВОЛНА",
	"HOST A GAME": "СОЗДАТЬ ИГРУ", "JOIN A GAME": "ПОДКЛЮЧИТЬСЯ", "CONNECT": "ПОДКЛЮЧИТЬ", "JOIN": "ВОЙТИ",
	"Create a room. The other phone will find it.": "Создай комнату — второй телефон её найдёт.",
	"Find a room on this Wi-Fi or hotspot.": "Найди комнату в этой Wi-Fi сети или точке доступа.",
	"Both phones on the same Wi-Fi — or one phone turns on its hotspot and the other connects to it. No internet needed.": "Оба телефона в одной Wi-Fi сети — или один раздаёт точку доступа, а второй к ней подключён. Интернет не нужен.",
	"OR TYPE THE HOST'S IP": "ИЛИ ВВЕДИ IP ХОСТА", "No rooms yet. Ask the other player to tap HOST A GAME.": "Комнат пока нет. Пусть второй игрок нажмёт «СОЗДАТЬ ИГРУ».",
	"searching": "поиск", "LOBBY": "ЛОББИ", "HOST": "ХОСТ", "GUEST": "ГОСТЬ", "READY": "ГОТОВ", "NOT READY": "НЕ ГОТОВ",
	"START MATCH": "НАЧАТЬ БОЙ", "Waiting for a player…": "Ждём второго игрока…", "YOUR IP": "ТВОЙ IP", "YOUR SHIP": "ТВОЙ КОРАБЛЬ",
	"Both tap READY, then the host starts.": "Оба жмут «ГОТОВ», потом хост начинает бой.", "Connected. Tap READY.": "Подключено. Жми «ГОТОВ».",
	"waiting": "ожидание", "not ready": "не готов", "PLACE THE PHONES": "ПОЛОЖИ ТЕЛЕФОНЫ",
	"LEAVE": "ВЫЙТИ", "LEAVE MATCH": "ПОКИНУТЬ БОЙ", "CONTINUE": "ПРОДОЛЖИТЬ", "RECALIBRATE": "ВЫРОВНЯТЬ ЭКРАНЫ", "BACK TO LOBBY": "В ЛОББИ",
	"CONNECTION LOST": "СВЯЗЬ ПОТЕРЯНА", "EXIT STARLINK?": "ВЫЙТИ ИЗ ИГРЫ?", "EXIT": "ВЫЙТИ", "STAY": "ОСТАТЬСЯ",
	"unlocked": "открыто", "ACHIEVEMENT": "ДОСТИЖЕНИЕ", "Wins": "Победы", "Losses": "Поражения", "Best wave": "Лучшая волна",
	"GAME DESIGN & CODE": "ДИЗАЙН И КОД", "PRODUCER": "ПРОДЮСЕР", "CONTACT": "СВЯЗЬ", "ENGINE": "ДВИЖОК", "FONTS": "ШРИФТЫ",
	"SOUND & ART": "ЗВУК И ГРАФИКА", "Generated in code, original": "Созданы кодом, оригинальные", "A two-phone space battle": "Космическая битва на двух телефонах",
	"DIAGNOSTICS": "ДИАГНОСТИКА", "COPY REPORT": "СКОПИРОВАТЬ ОТЧЁТ", "Copied": "Скопировано",
	"Lay both phones flat, screens up, TOP EDGES TOUCHING, facing each other. Shots fly across the top edge into the other phone.": "Положи телефоны экранами вверх, ВЕРХНИМИ КРАЯМИ друг к другу. Выстрелы перелетают через верхний край в другой телефон.",
	"Slide until the dashed line meets the line on the other phone:": "Двигай, пока пунктир не совпадёт с линией на другом телефоне:",
	"OPPONENT PAUSED": "СОПЕРНИК НА ПАУЗЕ", "RECONNECTED": "СВЯЗЬ ВОССТАНОВЛЕНА", "A LAN match cannot be paused.": "Сетевой бой нельзя поставить на паузу.",
	"MATCH": "БОЙ", "Reached wave": "Дошёл до волны", "drones destroyed": "дронов сбито", "Damage dealt": "Урон", "Ultimates": "Ультимейты",
	"LANGUAGE_AUTO": "АВТО", "CUSTOMIZATION": "КАСТОМИЗАЦИЯ", "HULL COLOUR": "ЦВЕТ КОРПУСА", "ENGINE COLOUR": "ЦВЕТ ДВИГАТЕЛЯ",
	"TRAIL": "СЛЕД", "HIT EFFECT": "ЭФФЕКТ ПОПАДАНИЯ", "SPAWN EFFECT": "ПОЯВЛЕНИЕ", "DESTRUCTION": "УНИЧТОЖЕНИЕ", "HULL DECAL": "РИСУНОК",
	"VICTORY ANIMATION": "АНИМАЦИЯ ПОБЕДЫ", "SPAWN": "ПОЯВЛЕНИЕ",
	"Cosmetics never change a ship's stats. Other players see them online.": "Косметика не меняет характеристики корабля. Другие игроки видят её онлайн.",
	"Ship": "Корабль", "Cyan": "Бирюза", "Pink": "Розовый", "Gold": "Золото", "Lime": "Лайм", "White": "Белый", "Violet": "Фиолет", "Crimson": "Алый",
	"None": "Нет", "Line": "Линия", "Dots": "Точки", "Sparks": "Искры", "Ribbon": "Лента", "Rings": "Кольца", "Stars": "Звёзды", "Pixels": "Пиксели",
	"Warp": "Варп", "Ring": "Кольцо", "Flash": "Вспышка", "Classic": "Классика", "Shatter": "Осколки", "Supernova": "Сверхновая",
	"Stripes": "Полосы", "Chevron": "Шеврон", "Fireworks": "Фейерверк", "Confetti": "Конфетти", "Halo": "Сияние", "RANKED DUEL": "РЕЙТИНГОВАЯ ДУЭЛЬ", "TEAM BATTLE 2v2": "КОМАНДНЫЙ БОЙ 2×2",
	"Find a random opponent with a similar rating.": "Случайный соперник с похожим рейтингом.",
	"Four real players, two teams. Teams are balanced by rating.": "Четыре живых игрока, две команды. Команды уравниваются по рейтингу.",
	"PLAY WITH A FRIEND": "ИГРА С ДРУГОМ", "SEARCHING…": "ПОИСК…", "MATCH FOUND!": "СОПЕРНИК НАЙДЕН!", "NO MATCH": "НИКОГО НЕТ",
	"SEARCH AGAIN": "ИСКАТЬ СНОВА", "CANCEL": "ОТМЕНА", "Connecting…": "Подключение…", "Players searching": "Ищут игру",
	"Looking for players with a similar rating": "Ищу игроков с похожим рейтингом",
	"Nobody with a similar rating is searching right now. Try again in a minute.": "Сейчас нет игроков с похожим рейтингом. Попробуй через минуту.",
	"This account started searching on another screen.": "Поиск начат с другого экрана.", "Lost the connection to the server.": "Связь с сервером потеряна.",
	"The other player did not connect. No rating change.": "Соперник не подключился. Рейтинг не изменён.", "FIND NEXT MATCH": "СЛЕДУЮЩИЙ МАТЧ", "ASTEROID STORM": "АСТЕРОИДНЫЙ ШТОРМ", "GRAVITY ANOMALY": "ГРАВИТАЦИОННАЯ АНОМАЛИЯ", "ENERGY RIFT": "ЭНЕРГЕТИЧЕСКИЙ РАЗЛОМ",
	"NEBULA INTERFERENCE": "ПОМЕХИ ТУМАННОСТИ", "SPACE DISTORTION": "ИСКАЖЕНИЕ ПРОСТРАНСТВА", "ONLINE": "ОНЛАЙН", "CREATE ROOM": "СОЗДАТЬ КОМНАТУ", "JOIN BY CODE": "ВОЙТИ ПО КОДУ", "COPY": "КОПИР.",
	"You get a code. Send it to your friend — they can be anywhere.": "Ты получишь код. Отправь его другу — он может быть где угодно.",
	"Online works over mobile data or any Wi-Fi. Both phones need the same game version.": "Онлайн работает через мобильный интернет или любой Wi-Fi. На обоих телефонах нужна одна версия игры.",
	"Checking the server…": "Проверяю сервер…", "Server: online": "Сервер: в сети", "Server unreachable — check the internet connection": "Сервер недоступен — проверь интернет",
	"ROOM CODE": "КОД КОМНАТЫ", "Send this code to your friend: ONLINE → JOIN BY CODE": "Отправь код другу: ОНЛАЙН → ВОЙТИ ПО КОДУ",
	"Joining room": "Вхожу в комнату", "Room codes have 5 letters, like K7F2P.": "Код комнаты — 5 символов, например K7F2P.",
	"Cannot reach the STARLINK online server. Check the internet connection.": "Не удаётся связаться с сервером STARLINK. Проверь интернет.",
	"LAN": "LAN", "Online rating is kept on the STARLINK server. A match counts only when both phones report the same result.": "Онлайн-рейтинг хранится на сервере STARLINK. Матч засчитывается, только когда оба телефона прислали одинаковый результат.", "TOP 50": "ТОП-50", "Online rating": "Онлайн-рейтинг", "Loading…": "Загрузка…", "Confirming the result with the other phone…": "Подтверждаю результат со вторым телефоном…",
	"Result not confirmed — rating unchanged": "Результат не подтверждён — рейтинг не изменён", "Unranked match": "Матч без рейтинга",
	"RANK UP!": "НОВОЕ ЗВАНИЕ!", "RANK DOWN": "ЗВАНИЕ ПОНИЖЕНО", "RANK": "РАНГ", "SELECT SHIP_BIG": "ВЫБРАТЬ КОРАБЛЬ", "CONFIRM": "ПОДТВЕРДИТЬ",
	"DETAILS": "ПОДРОБНЕЕ", "ALL": "ВСЕ", "MANEUVER": "МАНЁВР", "DAMAGE": "УРОН", "RANKED": "РЕЙТИНГОВЫЙ", "RANKED MATCH": "РЕЙТИНГОВЫЙ МАТЧ",
	"RECENT MATCHES": "ПОСЛЕДНИЕ МАТЧИ", "RATING HISTORY": "ИСТОРИЯ РЕЙТИНГА", "ALL RANKS": "ВСЕ ЗВАНИЯ", "No ranked matches yet": "Рейтинговых матчей пока нет",
	"Ranked matches: two phones, DUEL mode. Win +25, loss −15, draw 0.": "Рейтинговые матчи: два телефона, режим ДУЭЛЬ. Победа +25, поражение −15, ничья 0.",
	"Ratings are stored on each phone. Without a server they cannot be fully protected against tampering.": "Рейтинг хранится на каждом телефоне. Без сервера его нельзя полностью защитить от подделки.",
	"WIN": "ПОБЕДА", "LOSS": "ПОРАЖ.", "to": "до", "yes": "есть", "no": "нет", "Accelerometer": "Акселерометр", "Gravity": "Гравитация", "Gyroscope": "Гироскоп",
	"Checking sensors…": "Проверяю датчики…", "USE TOUCH CONTROLS": "УПРАВЛЕНИЕ КАСАНИЕМ",
	"No tilt sensor found — touch controls are on.": "Датчик наклона не найден — включено управление касанием.",
	"Tilt further — the phone barely moved.": "Наклони сильнее — телефон почти не сдвинулся.", "SENSORS": "ДАТЧИКИ",
	"Sensors work. Hold the phone the way you will play, then tap the button.": "Датчики работают. Держи телефон так, как будешь играть, и нажми кнопку.",
}

static func lang() -> String:
	var l: String = Game.settings.get("lang", "")
	if l == "":
		l = "ru" if OS.get_locale_language() in ["ru", "kk", "uk", "be"] else "en"
	return l

## keys that are not plain English text
const EN := {"SELECT SHIP_BIG": "SELECT SHIP", "LANGUAGE_AUTO": "AUTO"}

static func t(s: String) -> String:
	if s == "": return s
	if lang() != "ru": return EN.get(s, s)
	return RU.get(s, s)

## translated rank name, e.g. "Золото II"
static func rank_name(i: int) -> String:
	var tier: Array = Rank.TIERS[clampi(i, 0, Rank.TIERS.size() - 1)]
	return t(Rank.FAMILY_NAMES[Rank.FAMILIES.find(tier[2])]) + " " + Rank.ROMAN[int(tier[3]) - 1]

# ---- ship texts (the English text is the key in every language table)
static func ship_name(d: Dictionary) -> String:
	return t(str(d.name))

static func ship_desc(d: Dictionary) -> String:
	return t(str(d.desc))

static func ult_name(id: String) -> String:
	return t(str(ShipText.ULTS.get(id, ["", ""])[0]))

static func ult_desc(id: String) -> String:
	return t(str(ShipText.ULTS.get(id, ["", ""])[1]))

static func trait_name(id: String) -> String:
	return t(str(ShipText.TRAITS.get(id, ["", ""])[0]))

static func trait_desc(id: String) -> String:
	return t(str(ShipText.TRAITS.get(id, ["", ""])[1]))

static func weapon_name(kind: String) -> String:
	return t(str(ShipText.WEAPONS.get(kind, kind)))
