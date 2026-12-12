#!/usr/bin/env python3
"""Cast of mission 3 "Monolith" (skyscraper + construction site) -> data/npc/npcs_tower.json"""
import json, os, importlib.util
spec = importlib.util.spec_from_file_location("m", os.path.join(os.path.dirname(__file__), "make_npcs.py"))
src = open(spec.origin).read().split("npcs = [")[0]
ns = {}
exec(src, ns)
look, suit, dress, st, SEC, WAITER, TECH, ADMIN = [ns[k] for k in ["look", "suit", "dress", "st", "SEC", "WAITER", "TECH", "ADMIN"]]
OFF = {"jacket": "#5a5f68", "shirt": "#dfe6ee", "pants": "#3c4048", "shoes": "#1a1a1c", "accent": "#2f4f7f"}
DOCK = {"jacket": "#e0761c", "shirt": "#3b4652", "pants": "#2b3440", "shoes": "#2a1f16", "accent": "#e8e23a"}

npcs = [
 {"id": "rostov", "name": "Глеб Ростов", "role": "executive", "important": True, "target": True, "dialog": "mo_rostov",
  "look": look("suit", suit("#20242c", None, "#7a1020", "#f2f2f2"), "#f1d3bd", "#9a9a9a", "short", 1.04, 1.08),
  "routine": [st("board_head", "talk", 55, -90), st("rostov_desk", "work", 40, 180), st("heater_n", "idle", 6, 90),
              st("lectern", "speech", 40, -90), st("heli", "observe", 15, 180), st("lounge_1", "talk", 20, 0)]},
 {"id": "r_guard_1", "carries": ["exec_card", "smg_p90"], "name": "Антон Шевчук", "role": "bodyguard",
  "look": look("security", SEC, "#e3b998", "#1b1512", "bald", 1.06, 1.18),
  "routine": [st("board_in", "observe", 55, 90), st("rostov_in", "observe", 40, 90), st("roof_t3", "observe", 46, 90),
              st("heli", "observe", 15, 180), st("f15_lounge", "observe", 20, 0)]},
 {"id": "r_guard_2", "carries": ["revolver"], "name": "Ильяс Махмудов", "role": "bodyguard",
  "look": look("security", SEC, "#a8774f", "#1b1512", "short", 1.05, 1.15),
  "routine": [st("f15_gate", "observe", 60, 180), st("roof_door", "observe", 40, 0), st("f15_c", "observe", 20, 0)]},
 {"id": "assistant", "name": "Алиса Вербина", "role": "office", "dialog": "mo_assistant", "important": True,
  "look": look("dress", dress("#2a2f3a", "#c0c0c8"), "#f1d3bd", "#c9b089", "bun", 0.97, 0.9, True),
  "routine": [st("lounge_3", "work", 40, 0), st("board_w", "talk", 20, 90), st("meet_c", "work", 25, 0), st("roof_bar", "idle", 15, 0)]},
 {"id": "cfo_guest_1", "name": "Марк Эллис", "role": "executive",
  "look": look("suit", suit("#3b3f46", None, "#2f4f6f"), "#e3b998", "#2e2119"),
  "routine": [st("board_w", "talk", 55, 90), st("lounge_2", "sit_talk", 40, 0), st("roof_t1", "talk", 40, 0)]},
 {"id": "cfo_guest_2", "name": "Дана Рихтер", "role": "executive",
  "look": look("dress", dress("#1d4a52"), "#f1d3bd", "#1b1512", "long", 0.97, 0.9, True),
  "routine": [st("board_e", "talk", 55, -90), st("lounge_1", "talk", 30, 0), st("roof_t2", "talk", 40, 0)]},
 # lobby
 {"id": "lobby_guard_1", "carries": ["staff_keycard"], "name": "Пётр Носов", "role": "tower_guard", "dialog": "mo_guard",
  "look": look("security", SEC, "#e3b998", "#2e2119"), "routine": [st("gates_s", "observe", 50, 180), st("lobby_c", "observe", 15, 180)]},
 {"id": "lobby_guard_2", "carries": ["staff_keycard"], "name": "Ринат Сайфи", "role": "tower_guard",
  "look": look("security", SEC, "#c99a73", "#1b1512"), "routine": [st("elev_hall", "observe", 30, 180), st("elev_e", "observe", 10, 90), st("sec_c", "work", 15, 90)]},
 {"id": "sec_chief", "carries": ["staff_keycard", "revolver"], "name": "Олег Зотов", "role": "security_chief",
  "look": look("security", SEC, "#e3b998", "#8a8a8a", "short", 1.04, 1.12), "routine": [st("sec_desk", "work", 50, 90), st("lobby_e", "observe", 15, 180), st("dock_door", "observe", 15, 90)]},
 {"id": "receptionist", "name": "Ксения Ли", "role": "receptionist", "dialog": "mo_receptionist",
  "look": look("receptionist", ADMIN, "#f1d3bd", "#1b1512", "bun", 0.96, 0.9, True), "routine": [st("recep", "work", 70, 0), st("recep_w", "idle", 10, 0)]},
 {"id": "courier", "name": "Денис Фрол", "role": "passerby",
  "look": look("technician", DOCK, "#e3b998", "#4a3424"), "routine": [st("recep_front", "talk", 20, 180), st("plaza_c", "idle", 12), st("taxi", "phone", 15)]},
 {"id": "dock_worker", "name": "Савва Бойко", "role": "maintenance",
  "look": look("technician", TECH, "#e3b998", "#4a3424"), "routine": [st("dock_n", "work", 30, 90), st("dock_out", "work", 20, 180), st("sec_dock", "talk", 10, -90)]},
 {"id": "plant_tech", "carries": ["staff_keycard"], "name": "Вадим Кравец", "role": "maintenance",
  "look": look("technician", TECH, "#c99a73", "#1b1512"), "routine": [st("plant_c", "work", 40, -90), st("plant_lockers", "idle", 10, 0), st("core_c", "work", 30, 90)]},
 {"id": "core_tech", "name": "Игорь Шульга", "role": "maintenance", "dialog": "mo_tech",
  "look": look("technician", TECH, "#f1d3bd", "#6b4c32"), "routine": [st("core_c", "work", 45, 180), st("break_c", "idle", 15, 0), st("meet_w", "work", 20, 90)]},
 # office floor 14
 {"id": "office_head", "name": "Ирина Карпова", "role": "office_manager",
  "look": look("dress", dress("#3a2f4a", "#c0c0c8"), "#f1d3bd", "#6b4c32", "bun", 0.97, 0.95, True),
  "routine": [st("f14_c", "observe", 20, 180), st("meet_c", "talk", 30, 0), st("f14_row2", "observe", 15, 90), st("break_c", "talk", 15, 0)]},
]
O = [("Артём Ершов", "#e3b998", "#2e2119", False), ("Лена Сомова", "#f1d3bd", "#c9b089", True), ("Руслан Хан", "#c99a73", "#1b1512", False),
     ("Оля Ким", "#f1d3bd", "#1b1512", True), ("Никита Брат", "#e3b998", "#6b4c32", False), ("Зарина Аль", "#a8774f", "#1b1512", True),
     ("Павел Рыбин", "#f1d3bd", "#8a8a8a", False), ("Таня Ласт", "#f1d3bd", "#a07b52", True), ("Хасан Ди", "#8a5a3c", "#1b1512", False)]
desks = ["desk_1", "desk_2", "desk_3", "desk_4", "desk_5", "desk_6", "desk_7", "desk_8", "desk_2"]
for i, (n, sk, hr, fem) in enumerate(O):
    npcs.append({"id": "office_%d" % i, "name": n, "role": "office",
                 "look": look("dress" if fem else "suit", dress(["#2a2f3a", "#4a3a5a", "#2f4a4a"][i % 3]) if fem else OFF, sk, hr, "bun" if fem else "short", 0.95 if fem else 1.0, 0.9 if fem else 1.0 + (i % 3) * 0.07, fem),
                 "routine": [st(desks[i], "work", 50 + i * 4, 180), st(["break_c", "break_counter", "meet_c", "f14_row3"][i % 4], "talk", 15), st(desks[i], "work", 40, 180)]})
# construction site
W = [("Тимур Габдулин", "#a8774f", "#1b1512"), ("Степан Ворон", "#e3b998", "#4a3424"), ("Азат Нуриев", "#c99a73", "#1b1512"), ("Костя Сыч", "#f1d3bd", "#6b4c32")]
ws = [["site_c", "site_n"], ["site_pallet", "site_e"], ["site_s", "site_c"], ["hoist", "site_n"]]
for i, (n, sk, hr) in enumerate(W):
    npcs.append({"id": "worker_%d" % i, "name": n, "role": "dockworker",
                 "look": look("technician", DOCK, sk, hr, "short", 1.0, 1.0 + (i % 2) * 0.12),
                 "routine": [st(ws[i][0], "work", 35 + i * 5, 90), st(ws[i][1], "work", 25, 0)]})
npcs.append({"id": "foreman", "name": "Захар Лобов", "role": "foreman", "dialog": "mo_foreman",
             "look": look("technician", DOCK, "#e3b998", "#8a8a8a", "short", 1.04, 1.15),
             "routine": [st("site_c", "observe", 30, -90), st("bridge_e", "observe", 15, -90), st("site_e", "observe", 20, 90), st("hoist", "talk", 10, 0)]})
# roof party staff and guests
npcs += [
 {"id": "caterer_1", "name": "Вика Росс", "role": "waiter", "look": look("waiter", WAITER, "#f1d3bd", "#1b1512", "bun", 0.94, 0.9, True),
  "routine": [st("roof_bar", "work", 40, 180), st("roof_t1", "work", 6, 0), st("roof_t2", "work", 6, 0), st("roof_t3", "work", 6, 0)]},
 {"id": "caterer_2", "name": "Глеб Мир", "role": "waiter", "look": look("waiter", WAITER, "#e3b998", "#4a3424"),
  "routine": [st("roof_t4", "work", 8, 0), st("roof_bar", "work", 20, 180), st("lounge_bar", "work", 20, -90), st("lounge_3", "work", 8, 0)]},
 {"id": "photographer", "name": "Эрик Сон", "role": "guest", "look": look("suit", suit("#121212", None, "#121212"), "#c99a73", "#1b1512"),
  "routine": [st("roof_t3", "observe", 40, 90), st("roof_c", "observe", 20, 0), st("roof_w", "phone", 15)]},
]
GU = [("Мила Гордон", "#f1d3bd", "#c9b089", True), ("Ян Ковальчик", "#e3b998", "#2e2119", False), ("Лия Фукс", "#f1d3bd", "#1b1512", True),
      ("Борис Ланге", "#e3b998", "#9a9a9a", False), ("Нелли Тан", "#c99a73", "#1b1512", True)]
gs = ["roof_t1", "roof_t2", "roof_t4", "roof_w", "roof_t2"]
for i, (n, sk, hr, fem) in enumerate(GU):
    npcs.append({"id": "roof_guest_%d" % i, "name": n, "role": "guest",
                 "look": look("dress" if fem else "suit", dress(["#c0c0c8", "#7a0e2a", "#1d4a52"][i % 3]) if fem else suit(["#2b2f3a", "#3b3f46"][i % 2], None, "#6b1f2b"),
                              sk, hr, "long" if fem else "short", 0.95 if fem else 1.0, 0.9 if fem else 1.0, fem),
                 "routine": [st(gs[i], "talk", 50 + i * 6), st("roof_c", "talk", 20), st(["lounge_1", "lounge_2", "lounge_3"][i % 3], "talk", 30)]})
# plaza
for i, (n, sk, hr, fem) in enumerate([("Аня Зуб", "#f1d3bd", "#a07b52", True), ("Гарри Ло", "#e3b998", "#1b1512", False), ("Сеня Ву", "#c99a73", "#1b1512", False)]):
    npcs.append({"id": "plaza_%d" % i, "name": n, "role": "passerby",
                 "look": look("dress" if fem else "suit", dress("#5a1e2c") if fem else suit("#3b3f46", None, "#2f4f6f"), sk, hr, "long" if fem else "short", 0.95 if fem else 1.0, 0.9 if fem else 1.0, fem),
                 "routine": [st(["bench_w", "fountain_s", "plaza_e"][i], "phone", 30), st(["plaza_w", "plaza_c", "bench_e"][i], "idle", 20), st("lobby_c", "idle", 10)]})

out = os.path.join(os.path.dirname(__file__), "..", "data", "npc", "npcs_tower.json")
json.dump({"npcs": npcs}, open(out, "w"), ensure_ascii=False, indent=1)
print("tower npcs:", len(npcs))
