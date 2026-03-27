import 'package:flutter/material.dart';

class FilmStockFilters {
  /// Get the color filter matrix for the given film stock name
  static ColorFilter getFilter(String filmStockName) {
    switch (filmStockName) {
      case 'Noir B&W':
        return ColorFilter.matrix(_grayscaleMatrix);
      case 'Vivid Pop':
        return ColorFilter.matrix(_vividMatrix);
      case 'Disposable':
        return ColorFilter.matrix(_vintageMatrix);
      case 'Vintage 90s':
      default:
        return ColorFilter.matrix(_warmVintageMatrix);
    }
  }

  /// Check if film stock has a noise effect (for future implementation)
  static bool hasNoiseEffect(String filmStockName) {
    return filmStockName == 'Disposable' || filmStockName == 'Vintage 90s';
  }

  /// Check if film stock has vignette effect (for future implementation)
  static bool hasVignetteEffect(String filmStockName) {
    return filmStockName == 'Disposable' || filmStockName == 'Vintage 90s';
  }

  // Grayscale matrix for Noir B&W
  static const List<double> _grayscaleMatrix = [
    0.2126, 0.7152, 0.0722, 0, 0, // Red
    0.2126, 0.7152, 0.0722, 0, 0, // Green
    0.2126, 0.7152, 0.0722, 0, 0, // Blue
    0, 0, 0, 1, 0, // Alpha
  ];

  // Vivid Pop matrix - High saturation, slightly increased contrast
  static const List<double> _vividMatrix = [
    1.3, -0.1, -0.1, 0, 10, // Red
    -0.1, 1.3, -0.1, 0, 10, // Green
    -0.1, -0.1, 1.4, 0, 10, // Blue
    0, 0, 0, 1, 0, // Alpha
  ];

  // Vintage/Warm matrix - Sepia tones, heavy warm push
  static const List<double> _warmVintageMatrix = [
    0.393, 0.769, 0.189, 0, 0, // Red
    0.349, 0.686, 0.168, 0, 0, // Green
    0.272, 0.534, 0.131, 0, 0, // Blue
    0, 0, 0, 1, 0, // Alpha
  ];

  // Disposable camera matrix - High contrast, slightly cool shadows, warm highlights
  static const List<double> _vintageMatrix = [
    1.1, 0.0, 0.0, 0, 20, // Red (boosted brightness)
    0.0, 1.1, 0.0, 0, 20, // Green
    0.0, 0.0, 1.0, 0, 10, // Blue
    0, 0, 0, 1, 0, // Alpha
  ];
}
