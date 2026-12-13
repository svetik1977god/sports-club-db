"""Генерация ER-диаграммы sports club базы в файл erd.png (Pillow)."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

BASE = Path(__file__).resolve().parent
W, H = 1680, 1150
BG = "#ffffff"
HDR = "#2c5f9e"
HDR_TXT = "#ffffff"
ROW_A, ROW_B = "#f4f7fb", "#ffffff"
BORDER = "#2c5f9e"
LINE = "#4a4a4a"
PK = "#c0392b"
FK = "#1e7a46"
TXT = "#222222"

FONT_DIR = Path("C:/Windows/Fonts")
def font(name, size):
    try:
        return ImageFont.truetype(str(FONT_DIR / name), size)
    except OSError:
        return ImageFont.load_default()

F_TITLE = font("segoeuib.ttf", 30)
F_HEAD = font("segoeuib.ttf", 20)
F_COL = font("consola.ttf", 17)
F_NOTE = font("segoeui.ttf", 17)
F_REL = font("segoeuib.ttf", 16)

img = Image.new("RGB", (W, H), BG)
d = ImageDraw.Draw(img)

TABLES = {
    "members": [
        ("member_id", "INTEGER", "PK"),
        ("first_name", "TEXT", "NN"),
        ("last_name", "TEXT", "NN"),
        ("email", "TEXT", "NN UQ"),
        ("phone", "TEXT", ""),
        ("birth_date", "TEXT", "NN CK1"),
        ("gender", "TEXT", "CK"),
        ("join_date", "TEXT", "NN"),
    ],
    "trainers": [
        ("trainer_id", "INTEGER", "PK"),
        ("first_name", "TEXT", "NN"),
        ("last_name", "TEXT", "NN"),
        ("email", "TEXT", "NN UQ"),
        ("phone", "TEXT", ""),
        ("specialization", "TEXT", "NN"),
        ("hire_date", "TEXT", "NN"),
    ],
    "classes": [
        ("class_id", "INTEGER", "PK"),
        ("name", "TEXT", "NN UQ"),
        ("trainer_id", "INTEGER", "FK NN"),
        ("room", "TEXT", "NN"),
        ("weekday", "INTEGER", "NN CK"),
        ("start_time", "TEXT", "NN"),
        ("duration_min", "INTEGER", "NN CK"),
        ("capacity", "INTEGER", "NN CK2"),
    ],
    "memberships": [
        ("membership_id", "INTEGER", "PK"),
        ("member_id", "INTEGER", "FK NN"),
        ("plan_name", "TEXT", "NN CK"),
        ("start_date", "TEXT", "NN"),
        ("end_date", "TEXT", "NN"),
        ("price", "REAL", "NN CK"),
    ],
    "visits": [
        ("visit_id", "INTEGER", "PK"),
        ("member_id", "INTEGER", "FK NN"),
        ("class_id", "INTEGER", "FK NN"),
        ("visit_date", "TEXT", "NN"),
        ("status", "TEXT", "NN CK"),
    ],
    "payments": [
        ("payment_id", "INTEGER", "PK"),
        ("member_id", "INTEGER", "FK NN"),
        ("membership_id", "INTEGER", "FK"),
        ("amount", "REAL", "NN CK"),
        ("pay_method", "TEXT", "NN CK"),
        ("paid_at", "TEXT", "NN"),
    ],
}

BW = 430            # ширина бокса
HH = 40             # высота шапки
RH = 26             # высота строки
PAD = 8

def box_height(name):
    return HH + RH * len(TABLES[name]) + 6

POS = {  # левый верхний угол
    "members":     (60, 105),
    "memberships": (60, 500),
    "payments":    (60, 790),
    "classes":     (620, 105),
    "visits":      (620, 500),
    "trainers":    (1230, 105),
}

def draw_box(name):
    x, y = POS[name]
    h = box_height(name)
    # шапка
    d.rounded_rectangle([x, y, x + BW, y + HH], radius=8, fill=HDR, outline=BORDER, width=2)
    d.rectangle([x, y + HH - 8, x + BW, y + HH], fill=HDR)
    tw = d.textlength(name, font=F_HEAD)
    d.text((x + (BW - tw) / 2, y + 9), name, font=F_HEAD, fill=HDR_TXT)
    # тело
    d.rectangle([x, y + HH, x + BW, y + h], fill=ROW_A, outline=BORDER, width=2)
    for i, (col, typ, mark) in enumerate(TABLES[name]):
        ry = y + HH + i * RH
        d.rectangle([x, ry, x + BW, ry + RH], fill=ROW_A if i % 2 == 0 else ROW_B)
        d.line([x, ry + RH, x + BW, ry + RH], fill="#d5deea")
        color = PK if "PK" in mark else (FK if "FK" in mark else TXT)
        d.text((x + PAD, ry + 4), col, font=F_COL, fill=color)
        cw = d.textlength(col, font=F_COL)
        d.text((x + PAD + cw + 8, ry + 4), typ, font=F_COL, fill="#7a7a7a")
        if mark:
            mw = d.textlength(mark, font=F_COL)
            d.text((x + BW - PAD - mw, ry + 4), mark, font=F_COL,
                   fill=PK if "PK" in mark else (FK if "FK" in mark else "#8a6d1f"))
    # рамка поверх строк
    d.rounded_rectangle([x, y, x + BW, y + HH], radius=8, fill=None, outline=BORDER, width=2)
    d.rectangle([x, y + HH, x + BW, y + h], fill=None, outline=BORDER, width=2)
    return x, y, x + BW, y + h

def edge(box, side, frac=0.5):
    x1, y1, x2, y2 = box
    if side == "top":    return ((x1 + x2) / 2, y1)
    if side == "bottom": return ((x1 + x2) / 2, y2)
    if side == "left":   return (x1, y1 + (y2 - y1) * frac)
    return (x2, y1 + (y2 - y1) * frac)

def crow(p, direction):
    """птичка «много»: три линии от точки p в направлении direction (dx, dy)"""
    dx, dy = direction
    L = 17
    for spread in (-0.35, 0.0, 0.35):
        ex = p[0] + dx * L - dy * spread * L
        ey = p[1] + dy * L + dx * spread * L
        d.line([p, (ex, ey)], fill=LINE, width=2)

def relation(a, side_a, b, side_b, label, route=None, label_at=None):
    pa, pb = edge(POS_BOX[a], side_a), edge(POS_BOX[b], side_b)
    pts = [pa] + (route or []) + [pb]
    for i in range(len(pts) - 1):
        d.line([pts[i], pts[i + 1]], fill=LINE, width=2, joint="curve")
    # «один» — перечёркнутая палочка на конце a
    if side_a in ("bottom", "top"):
        d.line([(pa[0] - 9, pa[1]), (pa[0] + 9, pa[1])], fill=LINE, width=3)
    else:
        d.line([(pa[0], pa[1] - 9), (pa[0], pa[1] + 9)], fill=LINE, width=3)
    # «много» — птичка у точки b (рисуется ВНЕ бокса, чтобы не закрывать текст)
    if side_b in ("bottom", "top"):
        dirv2 = (0, -1) if side_b == "top" else (0, 1)
    else:
        dirv2 = (-1, 0) if side_b == "left" else (1, 0)
    crow(pb, dirv2)
    # подпись с белым фоном, чтобы линии не перекрывали текст
    if label_at is None:
        # середина всего пути
        total = sum(((pts[i + 1][0] - pts[i][0]) ** 2 + (pts[i + 1][1] - pts[i][1]) ** 2) ** .5
                    for i in range(len(pts) - 1))
        acc, mid = 0.0, pts[0]
        for i in range(len(pts) - 1):
            seg = ((pts[i + 1][0] - pts[i][0]) ** 2 + (pts[i + 1][1] - pts[i][1]) ** 2) ** .5
            if acc + seg >= total / 2:
                t = (total / 2 - acc) / seg if seg else 0
                mid = (pts[i][0] + (pts[i + 1][0] - pts[i][0]) * t,
                       pts[i][1] + (pts[i + 1][1] - pts[i][1]) * t)
                break
            acc += seg
        label_at = (mid[0] + 12, mid[1] - 24)
    tw, th = d.textlength(label, font=F_REL), 22
    d.rectangle([label_at[0] - 5, label_at[1] - 3, label_at[0] + tw + 5, label_at[1] + th],
                fill="#ffffff")
    d.text(label_at, label, font=F_REL, fill=HDR)

POS_BOX = {name: draw_box(name) for name in TABLES}

# связи: parent → child
relation("trainers", "left", "classes", "right", "1 : N  trainer_id", label_at=(1063, 192))
relation("classes", "bottom", "visits", "top", "1 : N  class_id", label_at=(845, 410))
relation("members", "bottom", "memberships", "top", "1 : N  member_id", label_at=(285, 410))
relation("memberships", "bottom", "payments", "top", "1 : N  membership_id", label_at=(285, 728))
relation("members", "right", "visits", "left", "1 : N  member_id",
         route=[(560, 330), (560, 620)], label_at=(573, 452))
relation("members", "left", "payments", "left", "1 : N  member_id",
         route=[(25, 300), (25, 880)], label_at=(37, 735))

# заголовок и легенда
d.text((60, 30), "ER-диаграмма — база данных «Спортивный клуб» (sports.db)", font=F_TITLE, fill=HDR)
legend = ("PK — primary key   FK — foreign key   NN — NOT NULL   UQ — UNIQUE   "
          "CK — CHECK   CK1 — возраст ≥ 14   CK2 — мест > 0")
d.text((60, H - 46), legend, font=F_NOTE, fill="#555555")
d.text((60, H - 74), "Связи 1 : N (один-ко-многим): тренер → занятия, участник → абонементы / "
                     "посещения / оплаты, абонемент → оплаты, занятие → посещения.",
       font=F_NOTE, fill="#555555")

out = BASE / "erd.png"
img.save(out)
print("saved", out, img.size)
