import 'package:material_ui/material_ui.dart';

/// Google 공식 4색 "G" 브랜드 마크를 외부 에셋 없이 벡터로 렌더링합니다.
final class GoogleBrandMark extends StatelessWidget {
  /// [size] 정사각형 크기의 [GoogleBrandMark]를 생성합니다.
  const GoogleBrandMark({required this.size, super.key});

  /// 렌더링할 정사각형 너비·높이(pt).
  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(painter: _GoogleBrandMarkPainter()),
      ),
    );
  }
}

/// Google Sign-In 브랜딩 가이드라인의 공식 4색 상표 색상을 사용하는 벡터 페인터입니다.
final class _GoogleBrandMarkPainter extends CustomPainter {
  // Google Sign-In 공식 브랜드 상표 색상 (UI 테마 색상이 아닌 필수 로고 식별색)
  static const Color _googleBlue = Color(0xFF4285F4);
  static const Color _googleGreen = Color(0xFF34A853);
  static const Color _googleYellow = Color(0xFFFBBC05);
  static const Color _googleRed = Color(0xFFEA4335);

  @override
  void paint(Canvas canvas, Size size) {
    final scaleX = size.width / 24.0;
    final scaleY = size.height / 24.0;
    canvas.save();
    canvas.scale(scaleX, scaleY);

    final bluePath = Path()
      ..moveTo(23.49, 12.27)
      ..cubicTo(23.49, 11.48, 23.42, 10.73, 23.30, 10.0)
      ..lineTo(12.0, 10.0)
      ..lineTo(12.0, 14.51)
      ..lineTo(18.47, 14.51)
      ..cubicTo(18.18, 15.99, 17.34, 17.25, 16.08, 18.10)
      ..lineTo(16.08, 21.09)
      ..lineTo(19.93, 21.09)
      ..cubicTo(22.19, 19.0, 23.49, 15.92, 23.49, 12.27)
      ..close();
    canvas.drawPath(bluePath, Paint()..color = _googleBlue);

    final greenPath = Path()
      ..moveTo(12.0, 24.0)
      ..cubicTo(15.24, 24.0, 17.95, 22.92, 19.93, 21.09)
      ..lineTo(16.08, 18.10)
      ..cubicTo(15.0, 18.82, 13.62, 19.25, 12.0, 19.25)
      ..cubicTo(8.87, 19.25, 6.22, 17.14, 5.27, 14.29)
      ..lineTo(1.29, 14.29)
      ..lineTo(1.29, 17.38)
      ..cubicTo(3.26, 21.30, 7.31, 24.0, 12.0, 24.0)
      ..close();
    canvas.drawPath(greenPath, Paint()..color = _googleGreen);

    final yellowPath = Path()
      ..moveTo(5.27, 14.29)
      ..cubicTo(5.02, 13.57, 4.89, 12.80, 4.89, 12.0)
      ..cubicTo(4.89, 11.20, 5.03, 10.43, 5.27, 9.71)
      ..lineTo(5.27, 6.62)
      ..lineTo(1.29, 6.62)
      ..cubicTo(0.47, 8.24, 0.0, 10.06, 0.0, 12.0)
      ..cubicTo(0.0, 13.94, 0.47, 15.76, 1.29, 17.38)
      ..lineTo(5.27, 14.29)
      ..close();
    canvas.drawPath(yellowPath, Paint()..color = _googleYellow);

    final redPath = Path()
      ..moveTo(12.0, 4.75)
      ..cubicTo(13.77, 4.75, 15.35, 5.36, 16.60, 6.55)
      ..lineTo(20.02, 3.13)
      ..cubicTo(17.95, 1.19, 15.24, 0.0, 12.0, 0.0)
      ..cubicTo(7.31, 0.0, 3.26, 2.70, 1.29, 6.62)
      ..lineTo(5.27, 9.71)
      ..cubicTo(6.22, 6.86, 8.87, 4.75, 12.0, 4.75)
      ..close();
    canvas.drawPath(redPath, Paint()..color = _googleRed);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
