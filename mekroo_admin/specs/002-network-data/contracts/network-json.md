# Contract: Network JSON

The format is identical to `reference/web/docs/network.example.json` and to what `page.tsx`
sends and exports.

```json
{
  "cities": [{ "id": "aleppo", "name": "حلب", "lat": 36.205, "lng": 37.138 }],
  "routes": [{
    "id": "a1", "cityId": "aleppo", "name": "دائري شمالي", "code": "A/1", "color": "#34a853",
    "status": "draft", "speed": 20,
    "nodes": [{ "id": "p0", "name": "ساحة الجامعة", "lat": 36.2087, "lng": 37.115, "stop": 0.5 }]
  }],
  "transfer": 3
}
```

## Rules

- **Key order**: exactly as above, per object.
- **Numbers**: integral values are written without a decimal part (`20`, `3`, `36`), and −0
  is written as `0`. Other values use the shortest round-trip form (`36.2087`, `0.5`), as
  `JSON.stringify` does.
- **Strings**: UTF-8, with no escaping of Arabic characters.
- **PUT body**: `{"data": <network>, "revision": <int>}`.
- **Export file**: `mekroo-network.json`, containing `{"version": 1, "cities": …, "routes": …, "transfer": …}`
  pretty-printed with 2-space indentation and no trailing newline.
