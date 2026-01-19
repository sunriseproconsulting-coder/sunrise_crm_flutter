import 'dart:io';
import 'package:image/image.dart' as img;

void main() {
  print('Generating app icons...');

  // Create 1024x1024 icon
  final image = img.Image(width: 1024, height: 1024);

  // Orange background color (#F97316)
  final orangeColor = img.ColorRgb8(249, 115, 22);
  final whiteColor = img.ColorRgb8(255, 255, 255);

  // Fill with orange background
  img.fill(image, color: orangeColor);

  // Draw rounded corners (approximate with filled circles at corners)
  final cornerRadius = 180;
  _drawRoundedRect(image, 0, 0, 1024, 1024, cornerRadius, orangeColor);

  // Draw "CRM" text - using a simple bitmap font approach
  // Since we can't use vector fonts easily, draw each letter as shapes
  _drawCRMText(image, whiteColor);

  // Save main icon
  final iconPath = 'assets/icons/app_icon.png';
  File(iconPath).writeAsBytesSync(img.encodePng(image));
  print('Created: $iconPath');

  // Create foreground icon (transparent background with white text)
  final foreground = img.Image(width: 1024, height: 1024);
  // Transparent background
  img.fill(foreground, color: img.ColorRgba8(0, 0, 0, 0));
  _drawCRMText(foreground, whiteColor);

  final fgPath = 'assets/icons/app_icon_foreground.png';
  File(fgPath).writeAsBytesSync(img.encodePng(foreground));
  print('Created: $fgPath');

  print('Done! Now run: dart run flutter_launcher_icons');
}

void _drawRoundedRect(img.Image image, int x, int y, int width, int height, int radius, img.Color color) {
  // Fill the main rectangle
  img.fillRect(image, x1: x + radius, y1: y, x2: x + width - radius, y2: y + height, color: color);
  img.fillRect(image, x1: x, y1: y + radius, x2: x + width, y2: y + height - radius, color: color);

  // Draw corner circles
  img.fillCircle(image, x: x + radius, y: y + radius, radius: radius, color: color);
  img.fillCircle(image, x: x + width - radius, y: y + radius, radius: radius, color: color);
  img.fillCircle(image, x: x + radius, y: y + height - radius, radius: radius, color: color);
  img.fillCircle(image, x: x + width - radius, y: y + height - radius, radius: radius, color: color);
}

void _drawCRMText(img.Image image, img.Color color) {
  // Draw "CRM" text centered on the image
  // Each letter is approximately 200px wide, total ~660px for "CRM" with spacing
  // Center starting at x = (1024 - 660) / 2 = 182

  final centerY = 512;
  final letterHeight = 280;
  final letterWidth = 200;
  final spacing = 30;
  final thickness = 45;

  final startX = 182;
  final topY = centerY - letterHeight ~/ 2;
  final bottomY = centerY + letterHeight ~/ 2;

  // Draw 'C'
  _drawLetterC(image, startX, topY, letterWidth, letterHeight, thickness, color);

  // Draw 'R'
  _drawLetterR(image, startX + letterWidth + spacing, topY, letterWidth, letterHeight, thickness, color);

  // Draw 'M'
  _drawLetterM(image, startX + 2 * (letterWidth + spacing), topY, letterWidth, letterHeight, thickness, color);
}

void _drawLetterC(img.Image image, int x, int y, int width, int height, int thickness, img.Color color) {
  // Draw C as arc (simplified as lines)
  // Top horizontal
  img.fillRect(image, x1: x + thickness, y1: y, x2: x + width, y2: y + thickness, color: color);
  // Bottom horizontal
  img.fillRect(image, x1: x + thickness, y1: y + height - thickness, x2: x + width, y2: y + height, color: color);
  // Left vertical
  img.fillRect(image, x1: x, y1: y + thickness, x2: x + thickness, y2: y + height - thickness, color: color);
  // Rounded corners
  img.fillCircle(image, x: x + thickness, y: y + thickness, radius: thickness, color: color);
  img.fillCircle(image, x: x + thickness, y: y + height - thickness, radius: thickness, color: color);
}

void _drawLetterR(img.Image image, int x, int y, int width, int height, int thickness, img.Color color) {
  // Left vertical (full height)
  img.fillRect(image, x1: x, y1: y, x2: x + thickness, y2: y + height, color: color);
  // Top horizontal
  img.fillRect(image, x1: x, y1: y, x2: x + width - thickness, y2: y + thickness, color: color);
  // Middle horizontal
  img.fillRect(image, x1: x, y1: y + height ~/ 2 - thickness ~/ 2, x2: x + width - thickness, y2: y + height ~/ 2 + thickness ~/ 2, color: color);
  // Right vertical (top half)
  img.fillRect(image, x1: x + width - thickness, y1: y + thickness, x2: x + width, y2: y + height ~/ 2 - thickness ~/ 2, color: color);
  // Diagonal leg
  _drawDiagonalLine(image, x + width ~/ 2, y + height ~/ 2, x + width, y + height, thickness, color);
  // Rounded corner top-right
  img.fillCircle(image, x: x + width - thickness, y: y + thickness, radius: thickness ~/ 2, color: color);
}

void _drawLetterM(img.Image image, int x, int y, int width, int height, int thickness, img.Color color) {
  // Left vertical
  img.fillRect(image, x1: x, y1: y, x2: x + thickness, y2: y + height, color: color);
  // Right vertical
  img.fillRect(image, x1: x + width - thickness, y1: y, x2: x + width, y2: y + height, color: color);
  // Left diagonal
  _drawDiagonalLine(image, x + thickness, y, x + width ~/ 2, y + height ~/ 2, thickness, color);
  // Right diagonal
  _drawDiagonalLine(image, x + width ~/ 2, y + height ~/ 2, x + width - thickness, y, thickness, color);
}

void _drawDiagonalLine(img.Image image, int x1, int y1, int x2, int y2, int thickness, img.Color color) {
  // Draw a thick diagonal line using Bresenham-like approach
  final dx = (x2 - x1).abs();
  final dy = (y2 - y1).abs();
  final sx = x1 < x2 ? 1 : -1;
  final sy = y1 < y2 ? 1 : -1;
  var err = dx - dy;

  var x = x1;
  var y = y1;

  while (true) {
    // Draw a circle at each point for thickness
    img.fillCircle(image, x: x, y: y, radius: thickness ~/ 2, color: color);

    if (x == x2 && y == y2) break;

    final e2 = 2 * err;
    if (e2 > -dy) {
      err -= dy;
      x += sx;
    }
    if (e2 < dx) {
      err += dx;
      y += sy;
    }
  }
}
