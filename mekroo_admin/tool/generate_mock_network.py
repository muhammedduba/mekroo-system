"""Builds assets/mock/network_seed.json, the network the in-app mock server starts with.

Mock data only. It reuses the mobile app's lines (../mekroo/assets/mock/governorate_lines.json):
14 governorates, 7 microbus lines each, 7 stops per line. Station names are real districts and
landmarks; their positions are laid out around the governorate seat, NOT their real places.

Run: python3 tool/generate_mock_network.py
"""
import json
import os

NAMES = {
    "aleppo": "حلب", "damascus": "دمشق", "rifDimashq": "ريف دمشق", "homs": "حمص", "hama": "حماة",
    "latakia": "اللاذقية", "tartus": "طرطوس", "idlib": "إدلب", "daraa": "درعا", "asSuwayda": "السويداء",
    "quneitra": "القنيطرة", "deirEzZor": "دير الزور", "raqqa": "الرقة", "alHasakah": "الحسكة",
}

# One color per line number (lowercase #rrggbb, like the editor writes them).
COLORS = ["#34a853", "#32ade6", "#f59e0b", "#8b5cf6", "#ef4444", "#14b8a6", "#ec4899"]
SPEEDS = [20, 18, 22, 19, 21, 17, 23]
STOPS = [0.5, 0.5, 1, 0.5, 0.5, 1, 0.5]


def main():
    root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    source = os.path.join(root, "..", "mekroo", "assets", "mock", "governorate_lines.json")
    with open(source, encoding="utf-8") as file:
        lines = json.load(file)

    cities, routes = [], []
    for governorate in lines["governorates"]:
        key = governorate["key"]
        stations = {station["id"]: station for station in governorate["stations"]}
        cities.append({
            "id": key,
            "name": NAMES[key],
            "lat": governorate["center"]["lat"],
            "lng": governorate["center"]["lng"],
        })
        for index, line in enumerate(governorate["lines"]):
            nodes = []
            for order, stop_id in enumerate(line["stops"]):
                station = stations[stop_id]
                nodes.append({
                    "id": f"{line['id']}_p{order}",
                    "name": station["name"],
                    "lat": station["lat"],
                    "lng": station["lng"],
                    "stop": STOPS[(index + order) % len(STOPS)],
                })
            routes.append({
                "id": line["id"],
                "cityId": key,
                "name": line["name"],
                "code": line["code"],
                "color": COLORS[index % len(COLORS)],
                # The last line of every city is still a draft, so the readiness chart has both states.
                "status": "draft" if index == len(governorate["lines"]) - 1 else "active",
                "speed": SPEEDS[index % len(SPEEDS)],
                "nodes": nodes,
            })

    seed = {"revision": 1, "data": {"cities": cities, "routes": routes, "transfer": 3}}
    path = os.path.join(root, "assets", "mock", "network_seed.json")
    with open(path, "w", encoding="utf-8") as file:
        json.dump(seed, file, ensure_ascii=False, indent=1)
    print(f"{len(cities)} cities, {len(routes)} routes -> {path}")


if __name__ == "__main__":
    main()
