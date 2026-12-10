# MOLD-S

**AI wall-mold detection.** A Flutter prototype that turns a phone photo of a
wall into a list of suspected mould areas, with confidence, surface share, and
a short treatment guide.

![MOLD-S cover](portfolio/cover.jpg)

**Live demo:** https://abimmmm.github.io/mold-s/  
(Sample data; no server needed.)

## Why

Mould is easy to ignore until it spreads. Inspecting a wall means judging
whether a dark patch is dirt, damp, or mould — and then remembering where it
was. MOLD-S makes that first pass repeatable: one photo, marked areas, a saved
record.

The detection model comes from a separate thesis experiment comparing
YOLOv8s and Faster R-CNN on the [AV-molds](https://universe.roboflow.com/abim-must/av-molds-mp0ns)
dataset. This repository contains the mobile interface and the small HTTP
server that connects it to the model.

## Screens

| Home | Result | Treatment |
|---|---|---|
| ![Home](screenshots/home.png) | ![Result](screenshots/result.png) | ![Treatment](screenshots/treatment.png) |

Also included: capture, analysing, history, and an about screen.

## Features

- Warm field-sheet UI: pine actions, clay findings, monospaced labels — built
  for one-handed use on site.
- Camera or gallery input (`image_picker`), with a demo sample for testing.
- Result screen with numbered boxes, per-area confidence, total surface share,
  inference time, and model name.
- Treatment checklist with a clear "tool, not a diagnosis" disclaimer.
- In-memory scan history with filters.
- Web build for quick demos, Android/iOS targets enabled.

## Run

```bash
flutter pub get
flutter run -d chrome      # or: flutter run -d <device>
```

Web demo: `flutter build web --release --no-web-resources-cdn` and serve
`build/web`.

Deep links used for screenshots:

```
/?screen=home
/?screen=result
/?screen=treatment
/?screen=history
/?screen=scan
/?screen=analyzing
```

## Detection server

```bash
cd server
pip install -r requirements.txt
python api.py
```

`POST /predict` accepts a JPEG body and returns:

```json
{
  "mode": "demo",
  "ms": 38,
  "boxes": [{"x": 0.305, "y": 0.174, "w": 0.306, "h": 0.309, "score": 0.87}]
}
```

Without a checkpoint the server runs in **demo mode** (contrast heuristic), so
the app can be tested end to end. For real inference:

```bash
pip install ultralytics
# copy the trained checkpoint to:
server/weights/best.pt
python server/api.py
```

On a phone, point the app at the laptop:

```bash
flutter run --dart-define=MOLD_API=http://192.168.1.10:8000/predict
```

## Structure

```
lib/
  main.dart            entry, deep links, desktop frame
  theme.dart           palette, type scale, Inter + Instrument Serif
  data.dart            sample scans and treatment copy
  analysis.dart        HTTP client with demo fallback
  store.dart           in-memory history
  widgets.dart         header, photo + boxes, confidence ring, nav
  screens/             home, scan, analyzing, result, treatment, history, about
server/                minimal Pillow + optional Ultralytics API
portfolio/             cover, case study, screenshots-ready copy
screenshots/           390×844 captures used in this README
```

## Data and honesty

- The sample photos are from **AV-molds** (CC BY 4.0). See
  `ATTRIBUTION.md`.
- The boxes on the sample result come from the dataset's test annotations,
  **not** from a trained model. The result screen says so.
- Nothing here is a medical or structural diagnosis.

## License

Code: MIT. Photographs: CC BY 4.0, see `ATTRIBUTION.md`.
