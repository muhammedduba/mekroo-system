"""Builds assets/mock/governorate_lines.json: 7 microbus lines for each governorate.

Mock data only. Station names are well-known districts and landmarks (or
generic stops near them); their positions are laid out geometrically around the
governorate seat, they are NOT the real street positions.

Layout of each city (degrees, scaled by city size):
  * lines 1-3: across the city through the central hub, 7 stops each;
  * line 4: a ring joining the middle stops of lines 1-3;
  * lines 5-7: chords between the ends of lines 1-3.
Shared stations are where riders change lines.

Run: python3 tool/generate_mock_lines.py
"""
import json
import math
import os
import random

# key, latin code prefix, center (lat, lng), size scale, 20 main stations (hub first)
GOVERNORATES = [
    ("aleppo", "AL", (36.2021, 37.1343), 1.0, [
        "ساحة سعد الله الجابري", "الجميلية", "العزيزية", "السليمانية", "الشهباء", "حلب الجديدة",
        "الحمدانية", "الفرقان", "السبيل", "الموكامبو", "الأعظمية", "صلاح الدين",
        "سيف الدولة", "باب الفرج", "القلعة", "جامعة حلب", "الأشرفية", "الشيخ مقصود",
        "الميدان", "الإذاعة"]),
    ("damascus", "DM", (33.5138, 36.2765), 1.0, [
        "ساحة المرجة", "البرامكة", "المزة", "كفرسوسة", "المالكي", "أبو رمانة",
        "الشعلان", "ساحة الأمويين", "الحميدية", "باب توما", "القصاع", "ركن الدين",
        "المهاجرين", "الميدان", "الزاهرة", "باب مصلى", "جسر الرئيس", "الشيخ سعد",
        "العباسيين", "برزة"]),
    ("rifDimashq", "RD", (33.5711, 36.4028), 1.1, [
        "دوما", "حرستا", "عربين", "زملكا", "جرمانا", "مسرابا",
        "مديرا", "سقبا", "حمورية", "كفربطنا", "عين ترما", "المليحة",
        "الشيفونية", "حزة", "جسرين", "عدرا", "النشابية", "الضمير",
        "تل كردي", "بيت سوا"]),
    ("homs", "HS", (34.7324, 36.7137), 0.85, [
        "الساعة الجديدة", "الإنشاءات", "الحمراء", "الغوطة", "الوعر", "باب السباع",
        "باب تدمر", "الخالدية", "عكرمة", "الزهراء", "النزهة", "كرم الشامي",
        "الملعب البلدي", "الدبلان", "جامع خالد بن الوليد", "جامعة البعث", "كرم اللوز", "الأرمن",
        "القصور", "المحطة"]),
    ("hama", "HM", (35.1318, 36.7578), 0.75, [
        "ساحة العاصي", "النواعير", "الحاضر", "القصور", "الشريعة", "الأربعين",
        "طريق حلب", "باب طرابلس", "المرابط", "جنوب الملعب", "البعث", "الصابونية",
        "الفيحاء", "العليليات", "المحطة", "المشفى الوطني", "الكراج الشمالي", "دوار الجب",
        "سوق الطويل", "كازو"]),
    ("latakia", "LT", (35.5317, 35.7901), 0.8, [
        "دوار الشيخ ضاهر", "الصليبة", "الزراعة", "الرمل الشمالي", "الرمل الجنوبي", "الكورنيش الغربي",
        "الأمريكان", "المشروع العاشر", "المشروع السابع", "جامعة تشرين", "دوار هارون", "الطابيات",
        "سقوبين", "دمسرخو", "الشاطئ الأزرق", "الكورنيش الجنوبي", "المرفأ", "شارع بغداد",
        "المشفى الوطني", "الكراج الشمالي"]),
    ("tartus", "TR", (34.8890, 35.8866), 0.65, [
        "ساحة المدينة", "الكورنيش البحري", "المرفأ", "المدينة القديمة", "الكاتدرائية", "حي الرمل",
        "حي الثورة", "الغمقة", "البرانية", "شارع هنانو", "المشفى الوطني", "الكراج",
        "الملعب البلدي", "المحافظة", "الجامعة", "المنطقة الصناعية", "السوق القديم", "دوار البلدية",
        "الحي الشرقي", "الحي الشمالي"]),
    ("idlib", "ID", (35.9306, 36.6339), 0.6, [
        "دوار الساعة", "السوق المسقوف", "الجامع الكبير", "حي الثورة", "حي الضبيط", "حي القصور",
        "الكراج", "المشفى الوطني", "الملعب البلدي", "دوار المتنبي", "المنطقة الصناعية", "الجامعة",
        "حي الشمالي", "حي الجنوبي", "شارع الجلاء", "دوار الزراعة", "المحافظة", "دوار الكرة",
        "مدخل المدينة", "حي الشرقي"]),
    ("daraa", "DR", (32.6189, 36.1021), 0.6, [
        "ساحة بصرى", "درعا البلد", "المحطة", "الكاشف", "السحاري", "الضاحية",
        "حي الشمالي", "الكراج", "المشفى الوطني", "الملعب البلدي", "دوار البريد", "الجامعة",
        "المنطقة الصناعية", "السوق القديم", "المحافظة", "دوار الحمامة", "شارع الشهداء", "الحي الغربي",
        "مدخل المدينة", "حي الشرقي"]),
    ("asSuwayda", "SW", (32.7090, 36.5695), 0.6, [
        "ساحة تشرين", "دوار المشنقة", "دوار العمران", "الكراج", "المشفى الوطني", "الملعب البلدي",
        "شارع المحوري", "حي الجلاء", "السوق القديم", "المحافظة", "دوار الباسل", "الجامعة",
        "المنطقة الصناعية", "حي القلعة", "شارع قنوات", "دوار الشعلة", "الحي الشمالي", "الحي الغربي",
        "مدخل المدينة", "الحي الشرقي"]),
    ("quneitra", "QN", (33.1256, 35.8243), 0.55, [
        "ساحة المدينة", "المحافظة", "الكراج", "المشفى الوطني", "السوق", "الملعب البلدي",
        "دوار البلدية", "الحي الشمالي", "الحي الجنوبي", "الحي الشرقي", "الحي الغربي", "المدرسة الكبيرة",
        "مدخل المدينة", "الجامع الكبير", "دوار الشهداء", "المنطقة الصناعية", "دوار النصر", "شارع الجلاء",
        "مركز الثقافة", "الحديقة العامة"]),
    ("deirEzZor", "DZ", (35.3359, 40.1408), 0.8, [
        "ساحة الحرية", "الجسر المعلق", "شارع التكايا", "الجورة", "القصور", "الحويقة",
        "هرابش", "الموظفين", "الكراج", "المشفى الوطني", "الملعب البلدي", "دوار المدلجي",
        "شارع الوادي", "السوق المقبي", "المحافظة", "الجامعة", "الكورنيش", "دوار البانوراما",
        "الصناعة", "حي الرصافة"]),
    ("raqqa", "RQ", (35.9594, 39.0079), 0.7, [
        "دوار النعيم", "دوار الساعة", "باب بغداد", "سوق الهال", "الكورنيش", "المشلب",
        "الرميلة", "الدرعية", "الكراج", "المشفى الوطني", "الملعب البلدي", "الفردوس",
        "شارع تل أبيض", "السوق القديم", "المحافظة", "الجامعة", "حي الثكنة", "حي البدو",
        "الجسر القديم", "حي الأندلس"]),
    ("alHasakah", "HK", (36.5024, 40.7477), 0.7, [
        "الساحة العامة", "حي الناصرة", "حي غويران", "حي المفتي", "حي الصالحية", "حي العزيزية",
        "حي النشوة", "الكراج", "المشفى الوطني", "الملعب البلدي", "دوار الباسل", "السوق المركزي",
        "المحافظة", "الجامعة", "حي الليلية", "حي تل حجر", "الجسر", "المنطقة الصناعية",
        "حي الكلاسة", "مدخل المدينة"]),
]

# Generic stops between two stations (prefix + nearest station name).
CHORD_PREFIXES = ["دوار", "مدخل", "جسر", "موقف", "سوق"]

SPOKE = [0.036, 0.024, 0.012]  # outer -> inner radius (degrees at scale 1)


def offset(center, radius, angle, scale):
    lat, lng = center
    shrink = math.cos(math.radians(lat))
    return (round(lat + radius * scale * math.sin(angle), 6),
            round(lng + radius * scale * math.cos(angle) / shrink, 6))


def build(key, prefix, center, scale, names):
    rng = random.Random(key)
    stations = []  # dicts id, name, lat, lng

    def add(name, point):
        station = {"id": f"{key}_{len(stations):02d}", "name": name, "lat": point[0], "lng": point[1]}
        stations.append(station)
        return station

    real = iter(names)
    hub = add(next(real), center)
    base = rng.uniform(0, math.pi / 3)

    spokes = []  # for each diameter: 7 stations, hub in the middle
    for spoke in range(3):
        angle = base + spoke * math.pi / 3 + rng.uniform(-0.12, 0.12)
        one_side = [add(next(real), offset(center, r * rng.uniform(0.9, 1.1), angle, scale)) for r in SPOKE]
        other_side = [add(next(real), offset(center, r * rng.uniform(0.9, 1.1), angle + math.pi, scale))
                      for r in reversed(SPOKE)]
        spokes.append(one_side + [hub] + other_side)

    # Ring through the middle stops (index 1 and 5 of every spoke), by angle.
    ring = [spokes[s][1] for s in range(3)] + [spokes[s][5] for s in range(3)]
    ring.sort(key=lambda st: math.atan2(st["lat"] - center[0], st["lng"] - center[1]))
    extra_angle = math.atan2(ring[0]["lat"] - center[0], ring[0]["lng"] - center[1]) - 0.35
    ring_line = ring + [add(next(real), offset(center, 0.03, extra_angle, scale))]

    # Chords between ends of neighbouring spokes.
    ends = [spokes[0][0], spokes[1][0], spokes[2][0], spokes[0][6], spokes[1][6], spokes[2][6]]
    ends.sort(key=lambda st: math.atan2(st["lat"] - center[0], st["lng"] - center[1]))
    used_names = {st["name"] for st in stations}
    main = list(stations)
    chords = []
    for chord in range(3):
        a, b = ends[chord * 2], ends[(chord * 2 + 1) % 6]
        stops = [a]
        for step in range(1, 6):
            t = step / 6
            bend = math.sin(math.pi * t) * 0.18  # bow outwards
            lat = a["lat"] + (b["lat"] - a["lat"]) * t
            lng = a["lng"] + (b["lng"] - a["lng"]) * t
            lat = center[0] + (lat - center[0]) * (1 + bend)
            lng = center[1] + (lng - center[1]) * (1 + bend)
            # Named after the closest main station, e.g. "مدخل الجميلية".
            by_distance = sorted(main, key=lambda st: (st["lat"] - lat) ** 2 + (st["lng"] - lng) ** 2)
            name = None
            for near in by_distance:
                base_name = near["name"]
                if base_name.split()[0] in CHORD_PREFIXES + ["ساحة", "دوار"]:
                    continue
                for prefix_word in CHORD_PREFIXES:
                    candidate = f"{prefix_word} {base_name}"
                    if candidate not in used_names:
                        name = candidate
                        break
                if name:
                    break
            name = name or f"موقف {step} {by_distance[0]['name']}"
            used_names.add(name)
            stops.append(add(name, (round(lat, 6), round(lng, 6))))
        stops.append(b)
        chords.append(stops)

    raw_lines = spokes + [ring_line] + chords
    lines = []
    for index, stops in enumerate(raw_lines):
        lines.append({
            "id": f"{key}_line_{index + 1}",
            "code": f"{prefix}/{index + 1}",
            "name": f"{stops[0]['name']} - {stops[-1]['name']}",
            "stops": [st["id"] for st in stops],
        })
    return {"key": key, "center": {"lat": center[0], "lng": center[1]}, "stations": stations, "lines": lines}


def main():
    root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    data = {"version": 1, "governorates": [build(*g) for g in GOVERNORATES]}
    path = os.path.join(root, "assets", "mock", "governorate_lines.json")
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8") as file:
        json.dump(data, file, ensure_ascii=False, indent=1)
    total = sum(len(g["lines"]) for g in data["governorates"])
    print(f"{len(data['governorates'])} governorates, {total} lines -> {path}")


if __name__ == "__main__":
    main()
