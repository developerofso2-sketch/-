#!/usr/bin/env python3
"""Cast of mission 5 "Last Contract" (North Mole port) -> data/npc/npcs_port.json"""
import json, os, importlib.util
spec = importlib.util.spec_from_file_location("m", os.path.join(os.path.dirname(__file__), "make_npcs.py"))
src = open(spec.origin).read().split("npcs = [")[0]
ns = {}
exec(src, ns)
look, suit, dress, st, SEC, TECH, ADMIN = [ns[k] for k in ["look", "suit", "dress", "st", "SEC", "TECH", "ADMIN"]]
DOCK = {"jacket": "#e0761c", "shirt": "#3b4652", "pants": "#2b3440", "shoes": "#2a1f16", "accent": "#e8e23a"}
CREW = {"jacket": "#1d2a3e", "shirt": "#ecebe6", "pants": "#1d2a3e", "shoes": "#121212", "accent": "#c9a227"}

npcs = [
 {"id": "welz", "name": "Эдгар Вельц", "role": "boss", "important": True, "target": True, "dialog": "lc_welz",
  "look": look("suit", suit("#14161c", None, "#1a1a1a", "#d8d4cc"), "#f1d3bd", "#d0d0d0", "short", 1.02, 0.95),
  "routine": [st("archive_spot", "observe", 40, 90), st("bridge_c", "talk", 50, 90), st("master_c", "talk", 45, 0), st("deck_c", "observe", 20, 180)]},
 {"id": "welz_guard_1", "carries": ["rifle_ar"], "name": "Ларс Хольм", "role": "bodyguard",
  "look": look("security", SEC, "#f1d3bd", "#c9b089", "short", 1.06, 1.2),
  "routine": [st("quay_c", "observe", 40, 90), st("bridge_landing", "observe", 50, 180), st("master_door", "observe", 45, 0), st("gangway_top", "observe", 20, 0)]},
 {"id": "welz_guard_2", "carries": ["shotgun"], "name": "Отто Краус", "role": "bodyguard",
  "look": look("security", SEC, "#e3b998", "#1b1512", "bald", 1.05, 1.18),
  "routine": [st("archive_n", "observe", 40, 180), st("bdeck_n", "observe", 50, 90), st("office_c", "observe", 45, 180), st("deck_e", "observe", 20, 0)]},
 {"id": "horn", "name": "Артём Хорн", "role": "guest", "important": True, "dialog": "lc_horn",
  "look": look("suit", suit("#3a3f48", "#22252b", "#2f4f6f", "#cfd6de"), "#e3b998", "#4a3424", "short", 1.0, 0.95),
  "routine": [st("master_c", "talk", 45, 180), st("office_screens", "work", 30, 0), st("quay_c", "phone", 25, 180), st("gate_in", "idle", 10, 0)]},
 {"id": "captain", "name": "Капитан Брандт", "role": "captain", "dialog": "lc_captain",
  "look": look("admin", CREW, "#f1d3bd", "#9a9a9a", "short", 1.03, 1.1),
  "routine": [st("helm", "work", 50, 90), st("bridge_c", "talk", 50, -90), st("deck_c", "observe", 20, 180)]},
 {"id": "harbour_master", "name": "Нина Ларсен", "role": "office_manager", "dialog": "lc_master",
  "look": look("dress", dress("#2a2f3a", "#c0c0c8"), "#f1d3bd", "#8a8a8a", "bun", 0.97, 1.0, True),
  "routine": [st("master_desk", "work", 50, 180), st("office_c", "talk", 15, 0), st("master_shelf", "work", 15, -90)]},
 {"id": "clerk_1", "name": "Пол Ингер", "role": "office", "look": look("suit", suit("#5a5f68", "#3c4048", "#2f4f7f", "#dfe6ee"), "#e3b998", "#2e2119"),
  "routine": [st("office_desk_1", "work", 60, 180), st("office_lockers", "idle", 10, 180)]},
 {"id": "clerk_2", "name": "Ева Даль", "role": "office", "look": look("dress", dress("#4a3a5a"), "#f1d3bd", "#c9b089", "bun", 0.95, 0.9, True),
  "routine": [st("office_desk_3", "work", 60, 0), st("office_screens", "work", 20, 0)]},
 # port security
 {"id": "gate_guard", "carries": ["staff_keycard"], "name": "Йонас Берг", "role": "port_guard", "dialog": "lc_gate",
  "look": look("security", SEC, "#f1d3bd", "#6b4c32"), "routine": [st("booth", "observe", 60, 180), st("gate_out", "observe", 20, 180)]},
 {"id": "pg_yard", "carries": ["revolver"], "name": "Тим Стоун", "role": "port_guard",
  "look": look("security", SEC, "#e3b998", "#1b1512"), "routine": [st("yard_n", "observe", 12, 180), st("yard_w", "observe", 10, 90), st("yard_c", "observe", 10, 90), st("aisle_c", "observe", 10, 0)]},
 {"id": "pg_quay", "carries": ["rifle_ar"], "name": "Эрик Ньюман", "role": "port_guard",
  "look": look("security", SEC, "#c99a73", "#1b1512"), "routine": [st("quay_w", "observe", 14, 90), st("quay_s", "observe", 10, 0), st("quay_e", "observe", 12, -90), st("quay_far_e", "observe", 10, 0)]},
 {"id": "pg_wh", "name": "Свен Ульф", "role": "port_guard",
  "look": look("security", SEC, "#f1d3bd", "#a07b52"), "routine": [st("wh_c", "observe", 20, 180), st("wh_rack_2", "observe", 8, 0), st("wh_s_door", "observe", 10, 0)]},
 {"id": "pg_east", "name": "Карл Ример", "role": "port_guard",
  "look": look("security", SEC, "#a8774f", "#1b1512"), "routine": [st("yard_e_n", "observe", 12, 90), st("yard_far_e", "observe", 12, 0), st("pier_n", "observe", 15, 180), st("yard_e", "observe", 10, -90)]},
 # dock workers
 {"id": "foreman", "carries": ["harbour_key"], "name": "Бьорн Ли", "role": "foreman", "dialog": "lc_foreman",
  "look": look("technician", DOCK, "#e3b998", "#8a8a8a", "short", 1.04, 1.15),
  "routine": [st("foreman_desk", "work", 40, 180), st("wh_c", "observe", 15, 0), st("quay_c", "observe", 20, 180), st("yard_c", "talk", 10, 0)]},
 {"id": "crane_op", "carries": ["crane_key"], "name": "Ганс Рюдер", "role": "dockworker",
  "look": look("technician", DOCK, "#f1d3bd", "#c9b089"), "routine": [st("booth_in", "work", 70, -90), st("quay_e", "idle", 10, 0), st("wh_fork", "talk", 10, 0)]},
 {"id": "forklift", "name": "Петер Ву", "role": "dockworker", "look": look("technician", DOCK, "#c99a73", "#1b1512"),
  "routine": [st("wh_fork", "work", 40, 90), st("wh_rack_1", "work", 20, 0), st("wh_rack_3", "work", 20, 0)]},
]
W = [("Ник Тамм", "#e3b998", "#4a3424"), ("Али Ферхат", "#a8774f", "#1b1512"), ("Юсси Ко", "#f1d3bd", "#c9b089"), ("Март Пыльд", "#e3b998", "#2e2119"),
     ("Лукас Энг", "#f1d3bd", "#6b4c32"), ("Олег Рус", "#c99a73", "#1b1512")]
spots = [["archive_n", "aisle_c_s"], ["stacker", "yard_far_e"], ["yard_s", "quay_w"], ["wh_rack_2", "wh_aisle"], ["quay_s", "quay_c"], ["yard_e_s", "quay_far_e"]]
for i, (n, sk, hr) in enumerate(W):
    npcs.append({"id": "docker_%d" % i, "name": n, "role": "dockworker",
                 "look": look("technician", DOCK, sk, hr, "short", 1.0, 1.0 + (i % 3) * 0.08),
                 "routine": [st(spots[i][0], "work", 35 + i * 4, 90), st(spots[i][1], "work", 25, 0), st("office_door_out", "idle", 8, 90)]})
C = [("Мика Сало", "#f1d3bd", "#c9b089"), ("Тео Ланг", "#e3b998", "#1b1512"), ("Рико Барт", "#c99a73", "#1b1512"), ("Ян Ворт", "#f1d3bd", "#4a3424")]
cs = [["deck_w", "hatch_view"], ["bow", "deck_ne"], ["deck_aft_w", "deck_s"], ["gangway_top", "deck_cont"]]
for i, (n, sk, hr) in enumerate(C):
    npcs.append({"id": "crew_%d" % i, "name": n, "role": "crew",
                 "look": look("admin", CREW, sk, hr, "short", 1.0, 1.0 + (i % 2) * 0.1),
                 "routine": [st(cs[i][0], "work", 40 + i * 5, 0), st(cs[i][1], "observe", 25, 180)]})
npcs.append({"id": "trucker", "name": "Влад Сёмин", "role": "passerby", "look": look("technician", TECH, "#e3b998", "#2e2119"),
             "routine": [st("road_c", "phone", 30, 0), st("gate_out", "talk", 15, 90), st("road_e", "idle", 20)]})

out = os.path.join(os.path.dirname(__file__), "..", "data", "npc", "npcs_port.json")
json.dump({"npcs": npcs}, open(out, "w"), ensure_ascii=False, indent=1)
print("port npcs:", len(npcs))
