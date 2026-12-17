import 'package:material_ui/material_ui.dart';

abstract final class AppRadius {
  static const corner = BorderRadius.all(Radius.circular(12));
  static const shape = RoundedRectangleBorder(borderRadius: corner);
}
