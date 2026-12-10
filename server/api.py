# -*- coding: utf-8 -*-
"""MOLD-S detection API.

POST /predict  body: JPEG bytes  ->  JSON {mode, ms, boxes:[{x,y,w,h,score}]}
GET  /health                     ->  JSON {mode, model}

Put a trained YOLO checkpoint at server/weights/best.pt. Without it the server
answers in demo mode using a contrast heuristic, so the Flutter app can be
tested end to end.
"""
import io
import json
import os
import time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

from PIL import Image, ImageChops, ImageFilter

ROOT = Path(__file__).resolve().parent
MODEL_PATH = Path(os.environ.get("MOLD_MODEL", ROOT / "weights" / "best.pt"))
CONF = float(os.environ.get("MOLD_CONF", "0.25"))
PORT = int(os.environ.get("PORT", "8000"))

_model = None
_note = ""


def get_model():
    global _model, _note
    if _model is None and not _note:
        if not MODEL_PATH.exists():
            _note = f"bobot belum ada: {MODEL_PATH}"
        else:
            try:
                from ultralytics import YOLO

                _model = YOLO(str(MODEL_PATH))
                _note = "model terlatih"
            except Exception as e:
                _note = f"gagal memuat bobot: {type(e).__name__}: {e}"
    return _model


def model_boxes(img):
    import numpy as np

    res = get_model().predict(np.array(img), conf=CONF, iou=0.7, imgsz=640, verbose=False)[0]
    W, H = img.size
    out = []
    for (x1, y1, x2, y2), sc in zip(res.boxes.xyxy.cpu().numpy(), res.boxes.conf.cpu().numpy()):
        out.append({
            "x": round(float(x1) / W, 4), "y": round(float(y1) / H, 4),
            "w": round(float(x2 - x1) / W, 4), "h": round(float(y2 - y1) / H, 4),
            "score": round(float(sc), 4),
        })
    return out


def demo_boxes(img):
    """Conservative contrast blobs. Not a model — only for the UI demo."""
    W, H = img.size
    scale = 220 / max(W, H)
    sm = img.convert("L").resize((max(1, int(W * scale)), max(1, int(H * scale))), Image.LANCZOS)
    diff = ImageChops.subtract(sm.filter(ImageFilter.GaussianBlur(7)), sm)
    mask = diff.point(lambda v: 255 if v > 26 else 0)
    mask = mask.filter(ImageFilter.MaxFilter(3)).filter(ImageFilter.MinFilter(3))

    w, h = mask.size
    px = mask.load()
    seen, comps = set(), []
    for y in range(h):
        for x in range(w):
            if not px[x, y] or (x, y) in seen:
                continue
            stack, cells = [(x, y)], []
            seen.add((x, y))
            while stack:
                cx, cy = stack.pop()
                cells.append((cx, cy))
                for dx in (-1, 0, 1):
                    for dy in (-1, 0, 1):
                        nx, ny = cx + dx, cy + dy
                        if 0 <= nx < w and 0 <= ny < h and px[nx, ny] and (nx, ny) not in seen:
                            seen.add((nx, ny))
                            stack.append((nx, ny))
            if not 45 <= len(cells) <= 4000:
                continue
            xs = [c[0] for c in cells]
            ys = [c[1] for c in cells]
            bw, bh = max(xs) - min(xs) + 1, max(ys) - min(ys) + 1
            fill = len(cells) / (bw * bh)
            if fill > 0.42 and bw > 2 and bh > 2 and max(bw, bh) / max(1, min(bw, bh)) < 5:
                comps.append((len(cells) * fill, min(xs), min(ys), bw, bh))

    comps.sort(reverse=True)
    out = []
    for score, x, y, bw, bh in comps[:3]:
        pad = 0.18
        x0, y0 = x / w, y / h
        x1, y1 = (x + bw) / w, (y + bh) / h
        dx, dy = (x1 - x0) * pad, (y1 - y0) * pad
        x0, y0 = max(0.0, x0 - dx), max(0.0, y0 - dy)
        x1, y1 = min(1.0, x1 + dx), min(1.0, y1 + dy)
        out.append({
            "x": round(x0, 4), "y": round(y0, 4),
            "w": round(x1 - x0, 4), "h": round(y1 - y0, 4),
            "score": round(min(0.95, 0.55 + score / 4000), 4),
        })
    return out


class Handler(BaseHTTPRequestHandler):
    def _cors(self):
        self.send_header("Access-Control-Allow-Origin", "*")
        self.send_header("Access-Control-Allow-Headers", "Content-Type")
        self.send_header("Access-Control-Allow-Methods", "POST, GET, OPTIONS")

    def _json(self, payload, code=200):
        body = json.dumps(payload).encode("utf-8")
        self.send_response(code)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(body)))
        self.send_header("Cache-Control", "no-store")
        self._cors()
        self.end_headers()
        self.wfile.write(body)

    def do_OPTIONS(self):
        self.send_response(204)
        self._cors()
        self.end_headers()

    def do_GET(self):
        path = self.path.split("?")[0]
        if path in ("/health", "/api/status"):
            model = get_model()
            self._json({
                "mode": "model" if model else "demo",
                "model": str(MODEL_PATH),
                "note": _note,
            })
            return
        self.send_error(404)

    def do_POST(self):
        if self.path.split("?")[0] != "/predict":
            self.send_error(404)
            return
        try:
            n = int(self.headers.get("Content-Length", "0"))
            if n <= 0 or n > 12_000_000:
                self.send_error(413, "Ukuran gambar melebihi 12 MB")
                return
            img = Image.open(io.BytesIO(self.rfile.read(n)))
            img.load()
            img = img.convert("RGB")
        except Exception:
            self.send_error(400, "Gambar tidak terbaca")
            return

        t0 = time.perf_counter()
        model = get_model()
        try:
            boxes = model_boxes(img) if model else demo_boxes(img)
        except Exception:
            self.send_error(500, "Inferensi gagal")
            return
        ms = round((time.perf_counter() - t0) * 1000)

        self._json({
            "mode": "model" if model else "demo",
            "ms": ms,
            "width": img.width,
            "height": img.height,
            "n_area": len(boxes),
            "area_pct": round(min(100.0, sum(b["w"] * b["h"] for b in boxes) * 100), 1),
            "boxes": boxes,
        })

    def log_message(self, fmt, *args):
        print("  " + fmt % args)


if __name__ == "__main__":
    model = get_model()
    ThreadingHTTPServer.daemon_threads = True
    srv = ThreadingHTTPServer(("0.0.0.0", PORT), Handler)
    print("=" * 50)
    print("  MOLD-S detection API")
    print(f"  mode : {'MODEL' if model else 'DEMO'} ({_note})")
    print(f"  http : http://0.0.0.0:{PORT}/predict")
    print("=" * 50)
    try:
        srv.serve_forever()
    except KeyboardInterrupt:
        print("\nberhenti")
