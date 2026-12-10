import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui';

import 'package:http/http.dart' as http;

import 'data.dart';

class Analyzer {
  /// Jalankan `python api.py` di app/ untuk memakai model sungguhan.
  /// Bila server tidak aktif, aplikasi memakai contoh keluaran.
  static const endpoint = String.fromEnvironment(
    'MOLD_API',
    defaultValue: 'http://127.0.0.1:8000/predict',
  );

  static Future<ScanResult> analyze(Uint8List bytes) async {
    try {
      final res = await http
          .post(
            Uri.parse(endpoint),
            headers: const {'Content-Type': 'image/jpeg'},
            body: bytes,
          )
          .timeout(const Duration(seconds: 25));
      if (res.statusCode == 200) {
        final json = jsonDecode(res.body) as Map<String, dynamic>;
        final raw = (json['boxes'] as List?) ?? const [];
        final areas = raw.map((e) {
          final m = e as Map<String, dynamic>;
          return Area(
            Rect.fromLTWH(
              (m['x'] as num).toDouble(),
              (m['y'] as num).toDouble(),
              (m['w'] as num).toDouble(),
              (m['h'] as num).toDouble(),
            ),
            (m['score'] as num).toDouble(),
          );
        }).toList();
        return ScanResult(
          bytes: bytes,
          date: DateTime.now(),
          areas: areas,
          ms: (json['ms'] as num?)?.toInt() ?? 0,
          model: json['mode'] == 'model' ? 'YOLOv8s' : 'demo',
          sample: json['mode'] != 'model',
        );
      }
    } catch (_) {
      // server belum aktif — jatuh ke contoh
    }
    return ScanResult(
      asset: demoMain.asset,
      date: DateTime.now(),
      areas: demoMain.areas,
      ms: demoMain.ms,
      sample: true,
    );
  }
}
