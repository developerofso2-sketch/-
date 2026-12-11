#!/usr/bin/env python3
"""Cast of mission 2 "North Star" -> data/npc/npcs_hotel.json"""
import json, os, importlib.util
spec = importlib.util.spec_from_file_location("m", os.path.join(os.path.dirname(__file__), "make_npcs.py"))
# reuse helpers without running the mission-1 writer twice
src = open(spec.origin).read().split("npcs = [")[0]
ns = {}
exec(src, ns)
look, suit, dress, st, SEC, WAITER, TECH, ADMIN = [ns[k] for k in ["look", "suit", "dress", "st", "SEC", "WAITER", "TECH", "ADMIN"]]
HK = {"jacket": "#6a5a7a", "shirt": "#efeae4", "pants": "#3a3340", "shoes": "#151515", "accent": "#efeae4"}

npcs = [
 {"id": "h_guard_lobby", "carries": ["staff_keycard"], "name": "Кирилл Панов", "role": "security",
  "look": look("security", SEC, "#e3b998", "#2e2119"),
  "routine": [st("lobby_c", "observe", 10, 90), st("entrance_in", "observe", 8, -90), st("lobby_e", "observe", 6, 0), st("recep_front", "talk", 5, 0)]},
 {"id": "h_guard_floor", "carries": ["staff_keycard"], "name": "Тагир Ниязов", "role": "security",
  "look": look("security", SEC, "#c99a73", "#1b1512"),
  "routine": [st("f7_w", "observe", 6, -90), st("f7_core", "observe", 4, 0), st("f7_linen", "observe", 6, 0), st("f7_e", "observe", 6, 90)]},
 {"id": "h_guard_service", "carries": ["staff_keycard"], "name": "Денис Рахимов", "role": "security",
  "look": look("security", SEC, "#a8774f", "#1b1512"),
  "routine": [st("cor_w", "observe", 4, -90), st("cor_core", "observe", 3, 90), st("sec_c", "work", 10, 90), st("cor_kit", "observe", 3, 90), st("cor_e", "observe", 5, 90)]},
 {"id": "h_guard_pool", "carries": ["staff_keycard"], "name": "Арсен Галиев", "role": "security",
  "look": look("security", SEC, "#e3b998", "#4a3424"),
  "routine": [st("pool_w", "observe", 10, 180), st("pool_s", "observe", 8, 0), st("pool_e", "observe", 8, -90), st("bar_pool_in", "observe", 5, 0)]},
 {"id": "h_security_chief", "carries": ["staff_keycard"], "name": "Глеб Орлов", "role": "security_chief", "dialog": "h_chief",
  "campaign_mods": {"m1_choice=journalists": {"vision": 1.3, "sensitivity": 1.25}},
  "look": look("security", SEC, "#f1d3bd", "#8a8a8a"),
  "routine": [st("sec_desk", "work", 20, -90), st("bar_c", "observe", 10, 90), st("lobby_c", "observe", 8, 0), st("elev_front", "observe", 6, 180)]},
 {"id": "h_bodyguard", "carries": ["suite_key"], "name": "Стас Мельник", "role": "bodyguard",
  "look": look("security", SEC, "#e3b998", "#1b1512", "bald"),
  "routine": [st("f7_suite", "observe", 25, 180), st("suite_living", "observe", 10, 90), st("f7_elev", "observe", 6, 0)]},
 {"id": "h_guard_extra_floor", "name": "Олжас Тулеев", "role": "security", "if_campaign": {"m1_no_alarm": False},
  "look": look("security", SEC, "#c99a73", "#1b1512"),
  "routine": [st("f7_702", "observe", 8, 180), st("f7_705", "observe", 8, 0)]},
 {"id": "h_guard_extra_lobby", "name": "Максим Шульц", "role": "security", "if_campaign": {"m1_no_alarm": False},
  "look": look("security", SEC, "#f1d3bd", "#6b4c32"),
  "routine": [st("elev_front", "observe", 12, 180), st("lobby_s", "observe", 8, 0)]},
 # staff
 {"id": "h_concierge", "name": "Эмиль Ахмедов", "role": "concierge", "dialog": "h_concierge",
  "look": look("receptionist", ADMIN, "#c99a73", "#1b1512"),
  "routine": [st("recep", "work", 40, 180), st("recep_front", "talk", 8, 0), st("bo_desk", "work", 15, 0)]},
 {"id": "h_receptionist", "name": "Лиана Ким", "role": "receptionist",
  "look": look("receptionist", ADMIN, "#f1d3bd", "#1b1512", "bun", 0.96, 0.92, True),
  "routine": [st("recep_b", "work", 50, 180), st("bo_c", "idle", 15)]},
 {"id": "h_bartender", "name": "Оскар Линд", "role": "bartender", "dialog": "h_bartender",
  "look": look("waiter", WAITER, "#e3b998", "#6b4c32"),
  "routine": [st("bartender", "work", 40, 90), st("bar_back", "idle", 5), st("kit_c", "work", 8, 0)]},
 {"id": "h_waiter_1", "name": "Полина Ветрова", "role": "waiter",
  "look": look("waiter", WAITER, "#f1d3bd", "#a07b52", "bun", 0.95, 0.9, True),
  "routine": [st("bar_t1", "work", 5, 180), st("bar_t2", "work", 5, 0), st("bar_kit", "work", 6, 180), st("kit_c", "work", 8, 0), st("lobby_e", "idle", 3)]},
 {"id": "h_waiter_2", "name": "Рустам Ибраев", "role": "waiter",
  "look": look("waiter", WAITER, "#c99a73", "#1b1512"),
  "routine": [st("pool_s", "work", 6, 0), st("pool_w", "work", 6, 180), st("bar_pool_in", "idle", 3), st("bar_counter", "work", 5, -90)]},
 {"id": "h_head_housekeeper", "name": "Галина Петрова", "role": "head_housekeeper",
  "look": look("waiter", HK, "#f1d3bd", "#8a8a8a", "bun", 0.97, 1.0, True),
  "routine": [st("hk_c", "work", 30, -90), st("f7_702", "observe", 5, 180), st("bo_c", "talk", 10, 0)]},
 {"id": "h_maid", "carries": ["master_key"], "name": "Надежда Ли", "role": "housekeeper", "dialog": "h_maid", "important": True,
  "look": look("waiter", HK, "#f1d3bd", "#1b1512", "bun", 0.94, 0.9, True),
  "routine": [st("hk_cart", "work", 15, -90), st("f7_711", "work", 10, 0), st("f7_e", "work", 8, 90), st("linen_c", "work", 15, 0)]},
 {"id": "h_technician", "name": "Вадим Сухов", "role": "technician",
  "look": look("technician", TECH, "#e3b998", "#4a3424"),
  "routine": [st("linen_c", "work", 20, 0), st("kit_wash", "work", 15, 0), st("sec_c", "work", 10, 90)]},
 # important
 {"id": "h_roza", "name": "Роза Каримова", "role": "courier", "dialog": "h_roza", "important": True,
  "look": look("dress", dress("#101014", "#c0c0c8"), "#e3b998", "#1b1512", "long", 1.0, 0.92, True),
  "routine": [st("suite_sofa", "sit_talk", 60, 0), st("bar_deal_a", "speech", 50, -90), st("lobby_c", "talk", 10, 180), st("suite_desk", "work", 20, 180)]},
 {"id": "h_aide", "name": "Филипп Гранин", "role": "guest", "dialog": "h_aide", "important": True,
  "look": look("suit", suit("#2b2f3a", None, "#6b1f2b"), "#f1d3bd", "#a07b52"),
  "routine": [st("bar_deal_b", "talk", 50, 90), st("bar_counter", "idle", 20, -90), st("pool_e", "idle", 20, 180)]},
 # guests
 {"id": "h_guest_1", "name": "Елизавета Мур", "role": "guest",
  "look": look("dress", dress("#5a1e2c"), "#f1d3bd", "#c9b089", "long", 0.96, 0.9, True),
  "routine": [st("lobby_sofa_a", "sit_talk", 40, 0), st("bar_seat_t1", "sit_talk", 30, [14, 13])]},
 {"id": "h_guest_2", "name": "Андрей Шпак", "role": "guest",
  "look": look("suit", suit("#3b3f46", None, "#2f4f6f"), "#e3b998", "#2e2119"), "routine": [st("lobby_sofa_b", "sit_talk", 40, 0), st("bar_counter", "idle", 15, -90)]},
 {"id": "h_guest_3", "name": "Камила Рахим", "role": "guest",
  "look": look("dress", dress("#1d4a52"), "#c99a73", "#1b1512", "long", 0.95, 0.9, True),
  "routine": [st("bar_seat_t2", "sit_talk", 40, [14, 6]), st("pool_e", "idle", 20, 180)]},
 {"id": "h_guest_4", "name": "Пол Вернер", "role": "guest",
  "look": look("suit", suit("#d9d2c2", "#3a3a3a", "#1d1d1f", "#f0ece4"), "#f1d3bd", "#c9b089"), "routine": [st("pool_w", "idle", 30, 180), st("lobby_s", "idle", 10)]},
 {"id": "h_guest_5", "name": "Сара Ито", "role": "guest",
  "look": look("dress", dress("#e8e2d6", "#c9a227"), "#f1d3bd", "#1b1512", "bun", 0.93, 0.88, True),
  "routine": [st("lobby2_sofa_a", "sit", 30, 0), st("pool_s", "idle", 20, 0)]},
 {"id": "h_guest_6", "name": "Николай Брандт", "role": "guest",
  "look": look("suit", suit("#22324a", None, "#a3832b"), "#e3b998", "#8a8a8a"),
  "routine": [st("lobby2_sofa_b", "sit_talk", 35, 0), st("bar_c", "talk", 15, 90)]},
 {"id": "h_passerby", "name": "Таксист", "role": "passerby",
  "look": look("suit", suit("#3a3a3a", "#2a2a2e", "#3a3a3a", "#c8c0b0"), "#c99a73", "#1b1512"),
  "routine": [st("taxi", "phone", 25, 90), st("plaza_c", "idle", 8), st("plaza_n", "idle", 8)]},
]
out = os.path.join(os.path.dirname(__file__), "..", "data", "npc", "npcs_hotel.json")
json.dump({"npcs": npcs}, open(out, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
print("hotel npcs:", len(npcs))
