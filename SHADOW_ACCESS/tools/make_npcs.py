#!/usr/bin/env python3
"""Generates data/npc/npcs.json (kept as a script so the cast is easy to edit)."""
import json, os

SEC = {"jacket": "#121418", "shirt": "#2a2d33", "pants": "#121418", "shoes": "#0b0c0e", "accent": "#b8a46a"}
WAITER = {"jacket": "#f1efe9", "shirt": "#f1efe9", "pants": "#16171b", "shoes": "#0f1012", "accent": "#16171b"}
TECH = {"jacket": "#34495a", "shirt": "#5f7484", "pants": "#2b3a47", "shoes": "#1d1f22", "accent": "#e07a1f"}
CHEF = {"jacket": "#f4f3ef", "shirt": "#f4f3ef", "pants": "#2b2b2b", "shoes": "#111111", "accent": "#222222"}
ADMIN = {"jacket": "#1f2a44", "shirt": "#e9e6df", "pants": "#1f2a44", "shoes": "#151515", "accent": "#c9a227"}

def look(style, colors, skin, hair, hs="short", h=1.0, build=1.0, female=False):
    return {"style": style, "colors": colors, "skin": skin, "hair": hair, "hair_style": hs,
            "height": h, "build": build, "female": female}

def suit(j, p=None, tie="#5c1d28", shirt="#e6e2d8"):
    return {"jacket": j, "shirt": shirt, "pants": p or j, "shoes": "#141414", "accent": tie}

def dress(c, acc="#d8c38a"):
    return {"jacket": c, "shirt": c, "pants": c, "shoes": "#1a1414", "accent": acc}

def st(at, do="idle", wait=8, face=None):
    d = {"at": at, "do": do, "wait": wait}
    if face is not None:
        d["face"] = face
    return d

npcs = [
 # --- security
 {"id": "guard_chief", "carries": ["staff_keycard"], "name": "Ринат Сафин", "role": "security_chief", "dialog": "guard_chief",
  "look": look("security", SEC, "#c99a73", "#1b1512", "short", 1.05, 1.12),
  "routine": [st("lobby_c", "observe", 10, 180), st("entrance_in", "observe", 8, 0), st("lobby_e", "observe", 6, 90),
              st("reception_front", "talk", 6, 0), st("lobby_w", "observe", 6, -90)]},
 {"id": "guard_event", "carries": ["staff_keycard"], "name": "Олег Громов", "role": "security",
  "look": look("security", SEC, "#e3b998", "#2e2119", "short", 1.03, 1.1),
  "routine": [st("rest_c", "observe", 12, 90), st("rest_t3", "observe", 5, -90), st("rest_terrace_in", "observe", 6, 0),
              st("rest_arch_e", "observe", 8, -90), st("rest_t4", "observe", 5, 180)]},
 {"id": "guard_service", "carries": ["staff_keycard"], "name": "Денис Ким", "role": "security",
  "look": look("security", SEC, "#e3b998", "#1b1512", "short", 1.0, 1.05),
  "routine": [st("cor_w", "observe", 4, -90), st("sec_c", "work", 12, 90), st("cor_staff", "observe", 3, -90),
              st("cor_tech", "observe", 3, -90), st("cor_core", "observe", 3, -90), st("cor_e", "observe", 6, 90),
              st("cor_tech", "observe", 3, 90)]},
 {"id": "guard_office", "carries": ["staff_keycard"], "name": "Артём Белов", "role": "security",
  "look": look("security", SEC, "#f1d3bd", "#4a3424", "short", 1.04, 1.08),
  "routine": [st("gal_c", "observe", 8, 180), st("cor_u_pass", "observe", 4, -90), st("cor_u_w", "observe", 4, -90),
              st("cor_u_45", "observe", 5, 90), st("lounge_c", "observe", 6, 0), st("gal_w", "observe", 5, 180)]},
 {"id": "guard_dock", "carries": ["staff_keycard"], "name": "Павел Исаев", "role": "security",
  "look": look("security", SEC, "#a8774f", "#1b1512", "bald", 1.06, 1.15),
  "routine": [st("dock", "observe", 14, 0), st("alley_n", "observe", 6, 180), st("dock_door_out", "observe", 8, -90),
              st("alley_m", "observe", 5, 180)]},
 {"id": "guard_gallery", "carries": ["staff_keycard"], "name": "Илья Жуков", "role": "security",
  "look": look("security", SEC, "#e3b998", "#2e2119", "short", 1.02, 1.05),
  "routine": [st("elevator_u", "observe", 10, 180), st("gal_e", "observe", 6, 90), st("lounge_w", "observe", 6, -90), st("lounge_c", "observe", 8, 0)]},
 {"id": "guard_terrace", "carries": ["staff_keycard"], "name": "Марк Ерохин", "role": "security",
  "look": look("security", SEC, "#c99a73", "#1b1512", "short", 1.04, 1.1),
  "routine": [st("terrace_c", "observe", 12, 180), st("terrace_w", "observe", 8, 90), st("terrace_e", "observe", 6, -90), st("plaza_e", "observe", 6, 180)]},
 {"id": "guard_conf", "carries": ["staff_keycard"], "name": "Санжар Абенов", "role": "security",
  "look": look("security", SEC, "#c99a73", "#1b1512", "short", 1.03, 1.08),
  "routine": [st("conf_side", "observe", 14, 90), st("conf_c", "observe", 8, 90), st("conf_arch_e", "observe", 6, -90), st("lobby_w", "observe", 5, 0)]},
 # --- staff
 {"id": "receptionist", "carries": ["staff_keycard"], "name": "Алина Мусина", "role": "receptionist", "dialog": "receptionist",
  "look": look("receptionist", ADMIN, "#e3b998", "#2e2119", "bun", 0.96, 0.95, True),
  "routine": [st("reception", "work", 45, 180), st("staff_c", "idle", 15), st("reception", "work", 40, 180), st("board", "talk", 6, 0)]},
 {"id": "head_waiter", "name": "Марат Ахмедов", "role": "head_waiter", "dialog": "head_waiter",
  "look": look("waiter", WAITER, "#c99a73", "#1b1512", "short", 1.02, 1.0),
  "routine": [st("rest_arch_e", "observe", 18, 90), st("rest_t1", "talk", 6, 180), st("rest_t3", "talk", 6, 180),
              st("rest_bar", "talk", 8, -90), st("kit_c", "talk", 8, 90)]},
 {"id": "waiter_ksenia", "name": "Ксения Ли", "role": "waiter",
  "look": look("waiter", WAITER, "#f1d3bd", "#1b1512", "bun", 0.95, 0.92, True),
  "routine": [st("rest_bar", "work", 6, -90), st("rest_t1", "work", 5, 180), st("rest_t2", "work", 5, 180),
              st("rest_t3", "work", 5, 180), st("kit_c", "work", 8, 90), st("rest_t4", "work", 5, 0), st("rest_t5", "work", 5, 0)]},
 {"id": "waiter_daniyar", "name": "Даниял Сейтов", "role": "waiter",
  "look": look("waiter", WAITER, "#c99a73", "#2e2119", "short", 1.0, 0.98),
  "routine": [st("kit_c", "work", 6, 90), st("conf_seats", "work", 6, 90), st("conf_seats2", "work", 6, 90),
              st("lobby_c", "idle", 3), st("rest_t2", "work", 5, 180), st("terrace_c", "work", 6, 180)]},
 {"id": "chef", "name": "Бауыржан Омаров", "role": "chef",
  "look": look("chef", CHEF, "#c99a73", "#1b1512", "short", 1.02, 1.2),
  "routine": [st("kit_stove", "work", 25, 0), st("kit_c", "work", 10, 90), st("kit_keys", "work", 5, -90)]},
 {"id": "chief_engineer", "carries": ["tech_key"], "name": "Сергей Литвинов", "role": "chief_engineer",
  "look": look("technician", TECH, "#f1d3bd", "#8a8a8a", "short", 1.02, 1.1),
  "routine": [st("tech_c", "work", 25, 90), st("tech_bench", "work", 15, 180), st("srv_c", "work", 25, 0),
              st("srv_term", "work", 10, 180), st("cor_core", "observe", 4, 90)]},
 {"id": "technician_igor", "name": "Игорь Зайцев", "role": "technician",
  "look": look("technician", TECH, "#e3b998", "#6b4c32", "short", 0.98, 1.0),
  "routine": [st("tech_bench", "work", 20, 180), st("cor_e", "work", 8, 0), st("kit_c", "work", 8, 0),
              st("core_n", "work", 10, 0), st("lobby_nw", "work", 12, 90)]},
 {"id": "manager", "important": True, "carries": ["manager_keycard"], "name": "Ирина Волкова", "role": "manager", "dialog": "manager",
  "look": look("admin", {"jacket": "#3a2730", "shirt": "#efe9e1", "pants": "#2a2a2e", "shoes": "#151515", "accent": "#c9a227"},
               "#f1d3bd", "#a07b52", "long", 0.98, 0.95, True),
  "routine": [st("mgr_desk", "work", 40, 0), st("meet_c", "talk", 30, 0), st("arch_c", "work", 10, -90),
              st("gal_c", "observe", 10, 180), st("terrace_c", "talk", 25, 180), st("lounge_c", "talk", 15, 0)]},
 {"id": "intern", "important": True, "name": "Тимур Нуртаев", "role": "intern", "dialog": "intern",
  "look": look("suit", suit("#6b7077", None, "#2f4f6f"), "#c99a73", "#2e2119", "short", 0.99, 0.92),
  "routine": [st("terrace_e", "phone", 40, 180), st("rest_bar", "idle", 10, -90), st("terrace_e", "phone", 30, 180),
              st("open_c", "work", 30, 0)]},
 {"id": "organizer", "name": "Дана Исмаилова", "role": "organizer",
  "look": look("admin", ADMIN, "#e3b998", "#1b1512", "long", 0.97, 0.94, True),
  "routine": [st("conf_front", "work", 15, 90), st("conf_c", "talk", 8, 90), st("lobby_c", "talk", 6, 180),
              st("reception_front", "talk", 8, 0), st("conf_side", "observe", 6, 90)]},
 {"id": "speaker", "important": True, "name": "Виктор Ланской", "role": "speaker", "dialog": "speaker",
  "look": look("suit", suit("#1a1d24", None, "#7a1f2b"), "#f1d3bd", "#d9d5cf", "short", 1.04, 1.08),
  "routine": [st("lounge_sofa_a", "sit_talk", 110, 90), st("conf_stage", "speech", 60, -90), st("rest_c", "talk", 40, 180),
              st("rest_t2", "talk", 20, 180)]},
 {"id": "office_leyla", "name": "Лейла Касымова", "role": "office",
  "look": look("suit", suit("#5a5f6b", None, "#9b2f45", "#f0ece4"), "#e3b998", "#2e2119", "long", 0.95, 0.92, True),
  "routine": [st("open_c", "work", 30, 0), st("rec_c", "work", 20, 90), st("open_w", "work", 25, 0), st("meet_c", "talk", 15, 0)]},
 {"id": "office_arman", "name": "Арман Жумабаев", "role": "office",
  "look": look("suit", suit("#2f3a4a", None, "#3c5a7a"), "#c99a73", "#1b1512", "short", 1.01, 1.0),
  "routine": [st("open_w", "work", 25, 0), st("meet_e", "talk", 20, 90), st("open_e", "work", 25, 0), st("gal_c", "talk", 10, 180)]},
 {"id": "office_olga", "name": "Ольга Ким", "role": "office",
  "look": look("suit", suit("#2b2b30", None, "#b39360", "#f0ece4"), "#f1d3bd", "#1b1512", "bun", 0.96, 0.92, True),
  "routine": [st("open_e", "work", 30, 0), st("mgr_in", "talk", 6, 0), st("passage", "idle", 5), st("open_c", "work", 20, 0)]},
 # --- guests
 {"id": "guest_nurlan", "name": "Нурлан Ахметов", "role": "guest",
  "look": look("suit", suit("#22324a", None, "#a3832b"), "#c99a73", "#1b1512", "short", 1.02, 1.05),
  "routine": [st("rest_seat_t1", "sit_talk", 30, [15, 17.2]), st("rest_bar", "idle", 15, -90), st("terrace_c", "talk", 20, 180)]},
 {"id": "guest_elena", "name": "Елена Орлова", "role": "guest",
  "look": look("dress", dress("#6e1423"), "#f1d3bd", "#c9b089", "long", 0.97, 0.92, True),
  "routine": [st("rest_t1", "talk", 30, 180), st("rest_t2", "talk", 15, 180), st("lobby_e", "talk", 12, 90)]},
 {"id": "guest_maria", "name": "Мария Сон", "role": "guest",
  "look": look("dress", dress("#14324a", "#e8e8e8"), "#f1d3bd", "#1b1512", "bun", 0.94, 0.9, True),
  "routine": [st("conf_chair_c", "sit", 30, 90), st("lobby_w", "talk", 15, -90), st("rest_seat_t4", "sit_talk", 25, [15, 8])]},
 {"id": "guest_akhmet", "name": "Ахмет Беков", "role": "guest",
  "look": look("suit", suit("#3b3b3d", None, "#1d1d1f"), "#a8774f", "#1b1512", "short", 1.0, 1.15),
  "routine": [st("terrace_w", "idle", 30, 180), st("rest_t3", "talk", 20, 180), st("rest_c", "talk", 10, 90)]},
 {"id": "guest_sofia", "name": "Софья Белая", "role": "guest",
  "look": look("dress", dress("#1c1c1f", "#c9a227"), "#f1d3bd", "#6b4c32", "long", 0.96, 0.9, True),
  "routine": [st("lobby_w", "talk", 20, 90), st("board", "observe", 8, 0), st("rest_t4", "talk", 20, 0), st("conf_seats2", "observe", 20, 90)]},
 {"id": "guest_karina", "name": "Карина Ли", "role": "guest",
  "look": look("dress", dress("#2f5d4a"), "#e3b998", "#1b1512", "long", 0.95, 0.9, True),
  "routine": [st("rest_seat_t5", "sit_talk", 30, [21, 8.5]), st("conf_seats2", "observe", 20, 90), st("terrace_c", "talk", 15, 180)]},
 {"id": "guest_ruslan", "name": "Руслан Тен", "role": "guest",
  "look": look("suit", suit("#4a3b2f", None, "#d8c38a"), "#e3b998", "#2e2119", "short", 1.03, 1.0),
  "routine": [st("rest_t2", "talk", 25, 180), st("lobby_e", "talk", 10, 90), st("rest_piano", "idle", 15, 180)]},
 {"id": "guest_aliya", "name": "Алия Серикова", "role": "guest",
  "look": look("dress", dress("#3d2a52", "#e8d9a8"), "#e3b998", "#1b1512", "long", 0.95, 0.9, True),
  "routine": [st("sofa_se_a", "sit_talk", 40, 0), st("lobby_e", "talk", 10, 90), st("rest_seat_t2", "sit_talk", 30, [20, 18])]},
 {"id": "guest_boris", "name": "Борис Ким", "role": "guest",
  "look": look("suit", suit("#2a2d35", None, "#6b1f2b"), "#f1d3bd", "#8a8a8a", "short", 1.01, 1.08),
  "routine": [st("sofa_se_b", "sit_talk", 40, 0), st("rest_bar", "idle", 12, -90), st("conf_chair_a", "sit", 30, 90)]},
 {"id": "guest_vera", "name": "Вера Лебедева", "role": "guest",
  "look": look("dress", dress("#5a4632", "#d8c38a"), "#f1d3bd", "#a07b52", "bun", 0.96, 0.9, True),
  "routine": [st("lounge_sofa_b", "sit_talk", 35, 90), st("gal_c", "observe", 10, 180), st("conf_chair_b", "sit", 30, 90)]},
 {"id": "passerby_1", "name": "Прохожий", "role": "passerby",
  "look": look("suit", suit("#5b4b3a", "#2a2a2e", "#5b4b3a", "#c8c0b0"), "#c99a73", "#4a3424", "short", 1.0, 1.05),
  "routine": [st("plaza_s", "idle", 12), st("plaza_c", "idle", 4), st("alley_s", "idle", 3), st("alley_m", "idle", 4), st("plaza_e", "idle", 6)]},
 {"id": "passerby_2", "name": "Прохожая", "role": "passerby",
  "look": look("suit", suit("#8a6f55", "#2a2a2e", "#8a6f55", "#e0d8c8"), "#f1d3bd", "#a07b52", "long", 0.95, 0.9, True),
  "routine": [st("plaza_c", "phone", 20, 180), st("plaza_s", "idle", 8), st("plaza_e", "idle", 10)]},
]
out = os.path.join(os.path.dirname(__file__), "..", "data", "npc", "npcs.json")
with open(out, "w", encoding="utf-8") as f:
    json.dump({"npcs": npcs}, f, ensure_ascii=False, indent=1)
print("wrote", len(npcs), "npcs")
