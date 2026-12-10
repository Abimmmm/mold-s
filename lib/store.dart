import 'package:flutter/foundation.dart';

import 'data.dart';

/// Prototype history: in-memory, seeded with three sample scans.
final ValueNotifier<List<ScanResult>> historyStore =
    ValueNotifier<List<ScanResult>>(List.of(historyDemo));
