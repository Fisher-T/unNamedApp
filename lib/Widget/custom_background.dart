import 'package:flutter/material.dart';

// put bellow code where you want the background
// CustomPaint(
//             size: Size(
//               width,
//               (width * 2).toDouble(),
//             ),
//             painter: RPSCustomPainter(),
//           ),

class RPSCustomPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Circle

    final backgroundColor1 = Color.fromRGBO(50, 85, 109, 0.6);
    final textColor = Color.fromRGBO(42, 157, 143, 0.2);

    Paint paintStroke1 = Paint()
      ..color = backgroundColor1
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.03
      ..strokeCap = StrokeCap.butt
      ..strokeJoin = StrokeJoin.miter;

    Path path_1 = Path();
    path_1.moveTo(size.width * 0.0831500, size.height * -0.0399000);
    path_1.cubicTo(
        size.width * 0.1492167,
        size.height * -0.0399000,
        size.width * 0.2483167,
        size.height * -0.0167833,
        size.width * 0.2483167,
        size.height * 0.0426833);
    path_1.cubicTo(
        size.width * 0.2483167,
        size.height * 0.0757167,
        size.width * 0.1987667,
        size.height * 0.1252667,
        size.width * 0.0831500,
        size.height * 0.1252667);
    path_1.cubicTo(
        size.width * 0.0170833,
        size.height * 0.1252667,
        size.width * -0.0820167,
        size.height * 0.1004917,
        size.width * -0.0820167,
        size.height * 0.0426833);
    path_1.cubicTo(
        size.width * -0.0820167,
        size.height * 0.0096500,
        size.width * -0.0324667,
        size.height * -0.0399000,
        size.width * 0.0831500,
        size.height * -0.0399000);
    path_1.close();

    canvas.drawPath(path_1, paintStroke1);

    // Circle Copy

    Paint paintStroke2 = Paint()
      ..color = backgroundColor1
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.04
      ..strokeCap = StrokeCap.butt
      ..strokeJoin = StrokeJoin.miter;

    Path path_2 = Path();
    path_2.moveTo(size.width * 0.1226572, size.height * -0.0399000);
    path_2.cubicTo(
        size.width * 0.2045267,
        size.height * -0.0399000,
        size.width * 0.3273310,
        size.height * -0.0112539,
        size.width * 0.3273310,
        size.height * 0.0624369);
    path_2.cubicTo(
        size.width * 0.3273310,
        size.height * 0.1033717,
        size.width * 0.2659288,
        size.height * 0.1647738,
        size.width * 0.1226572,
        size.height * 0.1647738);
    path_2.cubicTo(
        size.width * 0.0407876,
        size.height * 0.1647738,
        size.width * -0.0820167,
        size.height * 0.1340727,
        size.width * -0.0820167,
        size.height * 0.0624369);
    path_2.cubicTo(
        size.width * -0.0820167,
        size.height * 0.0215021,
        size.width * -0.0206145,
        size.height * -0.0399000,
        size.width * 0.1226572,
        size.height * -0.0399000);
    path_2.close();

    canvas.drawPath(path_2, paintStroke2);

    // Circle Copy Copy

    Paint paintStroke3 = Paint()
      ..color = backgroundColor1
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.05
      ..strokeCap = StrokeCap.butt
      ..strokeJoin = StrokeJoin.miter;

    Path path_3 = Path();
    path_3.moveTo(size.width * 0.1671494, size.height * -0.0399000);
    path_3.cubicTo(
        size.width * 0.2668159,
        size.height * -0.0399000,
        size.width * 0.4163155,
        size.height * -0.0050268,
        size.width * 0.4163155,
        size.height * 0.0846830);
    path_3.cubicTo(
        size.width * 0.4163155,
        size.height * 0.1345163,
        size.width * 0.3415657,
        size.height * 0.2092661,
        size.width * 0.1671494,
        size.height * 0.2092661);
    path_3.cubicTo(
        size.width * 0.0674830,
        size.height * 0.2092661,
        size.width * -0.0820167,
        size.height * 0.1718912,
        size.width * -0.0820167,
        size.height * 0.0846830);
    path_3.cubicTo(
        size.width * -0.0820167,
        size.height * 0.0348498,
        size.width * -0.0072668,
        size.height * -0.0399000,
        size.width * 0.1671494,
        size.height * -0.0399000);
    path_3.close();

    canvas.drawPath(path_3, paintStroke3);

    // Circle Copy Copy Copy

    Paint paintStroke4 = Paint()
      ..color = backgroundColor1
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.06
      ..strokeCap = StrokeCap.butt
      ..strokeJoin = StrokeJoin.miter;

    Path path_4 = Path();
    path_4.moveTo(size.width * 0.2129215, size.height * -0.0399426);
    path_4.cubicTo(
        size.width * 0.3310813,
        size.height * -0.0400520,
        size.width * 0.5084740,
        size.height * 0.0011278,
        size.width * 0.5088681,
        size.height * 0.1074835);
    path_4.cubicTo(
        size.width * 0.5090870,
        size.height * 0.1665633,
        size.width * 0.4207955,
        size.height * 0.2552652,
        size.width * 0.2140159,
        size.height * 0.2554567);
    path_4.cubicTo(
        size.width * 0.0958562,
        size.height * 0.2555662,
        size.width * -0.0815476,
        size.height * 0.2114204,
        size.width * -0.0819306,
        size.height * 0.1080307);
    path_4.cubicTo(
        size.width * -0.0821495,
        size.height * 0.0489508,
        size.width * 0.0061420,
        size.height * -0.0397511,
        size.width * 0.2129215,
        size.height * -0.0399426);
    path_4.close();

    canvas.drawPath(path_4, paintStroke4);

    // Circle Copy Copy Copy Copy

    Paint paintStroke5 = Paint()
      ..color = backgroundColor1
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.07
      ..strokeCap = StrokeCap.butt
      ..strokeJoin = StrokeJoin.miter;

    Path path_5 = Path();
    path_5.moveTo(size.width * 0.2534257, size.height * -0.0399426);
    path_5.cubicTo(
        size.width * 0.3878171,
        size.height * -0.0400671,
        size.width * 0.5895785,
        size.height * 0.0067697,
        size.width * 0.5900267,
        size.height * 0.1277355);
    path_5.cubicTo(
        size.width * 0.5902756,
        size.height * 0.1949313,
        size.width * 0.4898555,
        size.height * 0.2958182,
        size.width * 0.2546704,
        size.height * 0.2960360);
    path_5.cubicTo(
        size.width * 0.1202790,
        size.height * 0.2961605,
        size.width * -0.0814949,
        size.height * 0.2459504,
        size.width * -0.0819306,
        size.height * 0.1283579);
    path_5.cubicTo(
        size.width * -0.0821795,
        size.height * 0.0611622,
        size.width * 0.0182406,
        size.height * -0.0397248,
        size.width * 0.2534257,
        size.height * -0.0399426);
    path_5.close();

    canvas.drawPath(path_5, paintStroke5);

    //--------------------------------------------------------------------------
    // App Name
    //--------------------------------------------------------------------------
    canvas.save();
    final pivot_4282508327259 = Offset(size.width * 1.00, size.height * 0.57);
    canvas.translate(pivot_4282508327259.dx, pivot_4282508327259.dy);
    canvas.rotate(1.564653637692942);
    canvas.translate(-pivot_4282508327259.dx, -pivot_4282508327259.dy);
    TextPainter tp_4282508327259 = TextPainter(
      text: TextSpan(
          text: """UnNamedApp""",
          style: TextStyle(
            fontSize: size.width * 0.15,
            fontWeight: FontWeight.bold,
            color: textColor,
            fontFamily: 'Montserrat',
            fontStyle: FontStyle.normal,
            decoration: TextDecoration.none,
          )),
      textDirection: TextDirection.rtl,
      textAlign: TextAlign.start,
    )..layout(maxWidth: size.width * 0.69, minWidth: size.width * 0.69);
    tp_4282508327259.paint(canvas, pivot_4282508327259);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}
