import 'package:flutter/material.dart';

/// Fixed-order categorical palette (validated for CVD-safe adjacent contrast).
/// Always assign by entity (e.g. channel), never by rank/value, and never cycle.
const List<Color> kCategoricalPalette = [
  Color(0xFF2A78D6), // blue
  Color(0xFF1BAF7A), // aqua
  Color(0xFFEDA100), // yellow
  Color(0xFF008300), // green
  Color(0xFF4A3AA7), // violet
  Color(0xFFE34948), // red
  Color(0xFFE87BA4), // magenta
  Color(0xFFEB6834), // orange
];

/// Stable per-channel color so the same channel always gets the same hue
/// regardless of sort order or how many channels are present in a given report.
const Map<String, Color> kChannelColors = {
  'dine_in': Color(0xFF2A78D6), // blue
  'takeaway': Color(0xFF1BAF7A), // aqua
  'gofood': Color(0xFFEDA100), // yellow
  'grabfood': Color(0xFF008300), // green
  'shopeefood': Color(0xFF4A3AA7), // violet
  'whatsapp': Color(0xFFE34948), // red
};

Color channelChartColor(String channel) =>
    kChannelColors[channel] ?? kCategoricalPalette[kChannelColors.length % kCategoricalPalette.length];
