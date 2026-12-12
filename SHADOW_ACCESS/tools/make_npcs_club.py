#!/usr/bin/env python3
"""Cast of mission 2 "Red Lotus" (club-casino of the syndicate) -> data/npc/npcs_club.json"""
import json, os, importlib.util
spec = importlib.util.spec_from_file_location("m", os.path.join(os.path.dirname(__file__), "make_npcs.py"))
src = open(spec.origin).read().split("npcs = [")[0]
ns = {}
exec(src, ns)
look, suit, dress, st, SEC, WAITER = [ns[k] for k in ["look", "suit", "dress", "st", "SEC", "WAITER"]]
MOB = {"jacket": "#1c1613", "shirt": "#3a2a26", "pants": "#18181b", "shoes": "#0d0d0e", "accent": "#6b5a3a"}
DEAL = {"jacket": "#1b1b22", "shirt": "#ece8e0", "pants": "#141418", "shoes": "#0e0e10", "accent": "#8a1020"}
CHEF = {"jacket": "#f4f3ef", "shirt": "#f4f3ef", "pants": "#2b2b2b", "shoes": "#111111", "accent": "#222222"}

npcs = [
 # --- the target and his circle
 {"id": "marat", "name": "Марат «Бай» Ширин", "role": "boss", "important": True, "target": True, "dialog": "rl_marat",
  "look": look("suit", suit("#3a0d14", "#141414", "#c9a227", "#1a1a1a"), "#c99a73", "#1b1512", "short", 1.02, 1.18),
  "routine": [st("vip_1", "sit_talk", 50, [-20, 4]), st("off_desk", "work", 35, 0), st("balc_rail", "phone", 26, 0),
              st("gal_rail", "observe", 16, 90), st("vip_c", "talk", 10, -90)]},
 {"id": "m_bodyguard", "carries": ["revolver"], "name": "Тимур Ахметов", "role": "bodyguard",
  "look": look("security", SEC, "#c99a73", "#1b1512", "bald", 1.06, 1.2),
  "routine": [st("vip_c", "observe", 50, -90), st("off_e", "observe", 35, -90), st("north_band", "observe", 26, 0),
              st("gal_s", "observe", 16, 0), st("vip_n", "observe", 10, 0)]},
 {"id": "lunin", "name": "Аркадий Лунин", "role": "guest", "important": True,
  "look": look("suit", suit("#c9c2b0", "#3a3a3a", "#1d1d1f", "#f0ece4"), "#f1d3bd", "#8a8a8a"),
  "routine": [st("vip_1b", "speech", 50, [-20, 4]), st("vip_bar", "idle", 25, -90), st("vip_3", "sit_talk", 40, 0)]},
 {"id": "enforcer", "carries": ["lotus_key", "smg_p90"], "name": "Захар Волков", "role": "enforcer_chief", "dialog": "rl_enforcer",
  "look": look("suit", MOB, "#e3b998", "#2e2119", "short", 1.05, 1.15),
  "routine": [st("cash_c", "observe", 20, 90), st("cloak_c", "observe", 8, 90), st("foyer_c", "observe", 10, 0),
              st("sec_c", "talk", 12, 90), st("gal_c", "observe", 12, 90), st("store_c", "observe", 8, 0)]},
 {"id": "accountant", "name": "Инна Сойер", "role": "office",
  "look": look("dress", dress("#2a2f3a", "#c0c0c8"), "#f1d3bd", "#6b4c32", "bun", 0.96, 0.9, True),
  "routine": [st("acc_desk", "work", 60, 180), st("off_c", "talk", 10, 180), st("cash_table", "work", 30, 180)]},
 # --- syndicate soldiers
 {"id": "mob_cash", "carries": ["revolver"], "name": "Артур Беков", "role": "mobster",
  "look": look("suit", MOB, "#c99a73", "#1b1512"),
  "routine": [st("cash_safe", "observe", 25, 90), st("cash_door", "observe", 15, 90)]},
 {"id": "mob_vip", "carries": ["smg_p90"], "name": "Рашид Галиев", "role": "mobster",
  "look": look("suit", MOB, "#a8774f", "#1b1512", "short", 1.04, 1.1),
  "routine": [st("vip_n", "observe", 18, 180), st("vip_w", "observe", 10, 90), st("vip_3", "observe", 12, 0), st("gal_arch", "observe", 10, -90)]},
 {"id": "mob_gallery", "carries": ["revolver"], "name": "Ильдар Хасанов", "role": "mobster",
  "look": look("suit", MOB, "#e3b998", "#4a3424"),
  "routine": [st("gal_n", "observe", 14, 180), st("gal_rail", "observe", 12, 90), st("gal_acc", "observe", 8, -90), st("gal_store", "observe", 8, 90)]},
 {"id": "mob_store", "name": "Сергей Пак", "role": "mobster",
  "look": look("suit", MOB, "#f1d3bd", "#1b1512"),
  "routine": [st("store_c", "observe", 18, 0), st("store_s", "observe", 10, 0), st("store_lockers", "work", 12, 90)]},
 # --- club security
 {"id": "bouncer_1", "carries": ["staff_keycard"], "name": "Гоша Ручкин", "role": "bouncer", "dialog": "rl_bouncer",
  "look": look("security", SEC, "#e3b998", "#1b1512", "bald", 1.06, 1.22),
  "routine": [st("door_out", "observe", 60, 180), st("queue", "observe", 20, 90)]},
 {"id": "bouncer_2", "name": "Вадим Кот", "role": "bouncer",
  "look": look("security", SEC, "#8a5a3c", "#1b1512", "short", 1.04, 1.15),
  "routine": [st("foyer_c", "observe", 30, 0), st("foyer_s", "observe", 15, 180), st("door_in", "observe", 15, 180)]},
 {"id": "bouncer_club", "name": "Леон Грач", "role": "bouncer",
  "look": look("security", SEC, "#e3b998", "#6b4c32"),
  "routine": [st("club_c", "observe", 20, 90), st("club_arch", "observe", 10, -90), st("booth_2", "observe", 8, 0), st("sec_c", "work", 15, 90)]},
 {"id": "bouncer_back", "name": "Максим Лис", "role": "bouncer",
  "look": look("security", SEC, "#c99a73", "#2e2119"),
  "routine": [st("alley_e", "observe", 15, 0), st("back_out", "observe", 12, 0), st("kit_c", "observe", 8, 90), st("lane_s", "observe", 10, -90)]},
 # --- casino staff
 {"id": "pit_boss", "name": "Эдуард Ким", "role": "pit_boss", "dialog": "rl_pitboss",
  "look": look("suit", suit("#1b1b22", None, "#8a1020"), "#e3b998", "#1b1512"),
  "routine": [st("cas_c", "observe", 20, -90), st("aisle_n", "observe", 12, -90), st("aisle_s", "observe", 12, -90), st("cage", "talk", 10, 0), st("staff_c", "work", 10, 0)]},
] + [
 {"id": "dealer_%d" % i, "name": n, "role": "dealer",
  "look": look("waiter", DEAL, sk, hr, hs, h, b, f),
  "routine": [st("dealer_%d" % i, "work", 70, 180 if i % 2 == 0 else 0), st("staff_lockers", "idle", 12, 180)]}
 for i, (n, sk, hr, hs, h, b, f) in enumerate([
    ("Яна Ветрова", "#f1d3bd", "#a07b52", "bun", 0.95, 0.9, True), ("Глеб Сорин", "#e3b998", "#1b1512", "short", 1.0, 1.0, False),
    ("Дина Абрамова", "#c99a73", "#1b1512", "bun", 0.95, 0.9, True), ("Олег Мун", "#e3b998", "#2e2119", "short", 1.02, 1.05, False)], start=1)
] + [
 {"id": "cashier", "name": "Вера Лоза", "role": "dealer",
  "look": look("waiter", DEAL, "#f1d3bd", "#c9b089", "bun", 0.95, 0.9, True), "routine": [st("cage", "work", 80, 180), st("cas_n", "idle", 8)]},
 {"id": "bartender", "name": "Стас Бурин", "role": "bartender", "dialog": "rl_bartender",
  "look": look("waiter", WAITER, "#e3b998", "#4a3424"), "routine": [st("bar_back", "work", 50, 180), st("bar_end", "work", 10, 180), st("kit_c", "work", 8, 0)]},
 {"id": "waiter_1", "name": "Алина Ким", "role": "waiter",
  "look": look("waiter", WAITER, "#f1d3bd", "#1b1512", "bun", 0.94, 0.9, True),
  "routine": [st("cas_t1", "work", 5, 0), st("cas_t3", "work", 5, 0), st("bar_front", "work", 6, 180), st("booth_1", "work", 5, 180), st("kit_c", "work", 8, 0)]},
 {"id": "waiter_vip", "name": "Павел Седов", "role": "waiter",
  "look": look("waiter", WAITER, "#c99a73", "#1b1512"),
  "routine": [st("vip_bar", "work", 10, -90), st("vip_2", "work", 6, 0), st("vip_1b", "work", 5, 0), st("gal_s", "idle", 4), st("kit_n", "work", 8, 0)]},
 {"id": "cook", "name": "Мирон Лапин", "role": "waiter",
  "look": look("waiter", CHEF, "#e3b998", "#6b4c32"), "routine": [st("kit_stove", "work", 40, 180), st("kit_c", "work", 20, 0), st("kit_lockers", "idle", 8, 90)]},
 {"id": "dj", "name": "DJ Нико", "role": "technician", "dialog": "rl_dj",
  "look": look("suit", suit("#121212", "#121212", "#00b0ff", "#121212"), "#8a5a3c", "#1b1512"),
  "routine": [st("dj", "work", 120, 180), st("bar_front", "idle", 15, 180)]},
 {"id": "lilya", "name": "Лиля Морозова", "role": "guest", "dialog": "rl_lilya", "important": True,
  "look": look("dress", dress("#7a0e2a", "#d8c38a"), "#f1d3bd", "#1b1512", "long", 0.97, 0.9, True),
  "routine": [st("bar_w", "talk", 40, 180), st("slots_s", "idle", 20, -90), st("booth_3", "talk", 25, 0)]},
]
# gamblers and club guests
G = [("Ефим Рау", "#e3b998", "#8a8a8a", False), ("Ольга Сим", "#f1d3bd", "#c9b089", True), ("Ахмед Тураев", "#a8774f", "#1b1512", False),
     ("Света Лин", "#f1d3bd", "#1b1512", True), ("Борис Ширяев", "#e3b998", "#2e2119", False), ("Карина Ли", "#c99a73", "#1b1512", True),
     ("Нурлан Ким", "#c99a73", "#1b1512", False), ("Майя Орлова", "#f1d3bd", "#a07b52", True)]
spots = ["cas_t1", "cas_t2", "cas_t3", "cas_t4", "slots_n", "slots_s", "bar_front", "cas_t2"]
for i, (n, sk, hr, fem) in enumerate(G):
    a = spots[i]
    b = spots[(i + 3) % len(spots)]
    npcs.append({"id": "gambler_%d" % i, "name": n, "role": "gambler",
                 "look": look("dress" if fem else "suit", dress(["#1d4a52", "#5a1e2c", "#2a2f3a", "#4a2a5a"][i % 4]) if fem else suit(["#2b2f3a", "#3b3f46", "#1d1d1f", "#4a3a2a"][i % 4], None, "#6b1f2b"),
                              sk, hr, "long" if fem else "short", 0.95 if fem else 1.0, 0.9 if fem else 1.0 + (i % 3) * 0.08, fem),
                 "routine": [st(a, "talk", 40 + i * 3, [-18 if "t1" in a or "t2" in a else -10, 0]), st(b, "talk", 25), st("bar_front", "idle", 10, 180)]})
D = [("Ника Белая", "#f1d3bd", "#c9b089", True), ("Тимофей Гусь", "#e3b998", "#1b1512", False), ("Лаура Ким", "#c99a73", "#1b1512", True),
     ("Арсен Бадалов", "#a8774f", "#1b1512", False), ("Юля Петрова", "#f1d3bd", "#6b4c32", True), ("Роман Сухов", "#e3b998", "#4a3424", False)]
dspots = ["dance_1", "dance_2", "dance_3", "dance_4", "dance_2", "dance_1"]
for i, (n, sk, hr, fem) in enumerate(D):
    npcs.append({"id": "dancer_%d" % i, "name": n, "role": "guest",
                 "look": look("dress" if fem else "suit", dress(["#c0c0c8", "#7a0e2a", "#1d4a52"][i % 3]) if fem else suit(["#121212", "#2b2f3a", "#3a2a26"][i % 3], None, "#c9a227"),
                              sk, hr, "long" if fem else "short", 0.95 if fem else 1.0, 0.9 if fem else 1.0, fem),
                 "routine": [st(dspots[i], "dance", 60 + i * 5), st(["booth_1", "booth_2", "booth_3"][i % 3], "talk", 20, 180), st("bar_front", "idle", 10, 180)]})
# people outside in the rain
npcs.append({"id": "smoker_1", "name": "Глеб Фомин", "role": "passerby",
             "look": look("suit", suit("#2b2f3a", None, "#6b1f2b"), "#e3b998", "#2e2119"),
             "routine": [st("queue", "idle", 30, 180), st("street_c", "phone", 20, 0), st("taxi", "idle", 15)]})
npcs.append({"id": "smoker_2", "name": "Дарья Ли", "role": "passerby",
             "look": look("dress", dress("#1d4a52"), "#f1d3bd", "#1b1512", "long", 0.95, 0.9, True),
             "routine": [st("street_c", "talk", 25, 0), st("queue", "idle", 20, 180), st("street_e", "idle", 15)]})

out = os.path.join(os.path.dirname(__file__), "..", "data", "npc", "npcs_club.json")
json.dump({"npcs": npcs}, open(out, "w"), ensure_ascii=False, indent=1)
print("club npcs:", len(npcs))
