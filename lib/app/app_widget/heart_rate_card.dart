import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'dart:math' as math;

import '../theme/app_colors.dart';

class HeartRateCard extends StatelessWidget {
  final int heartRate;
  final bool isAnimating;
  final int? remainingSeconds;
  final Function onPressedMeasure;

  const HeartRateCard({
    Key? key,
    required this.heartRate,
    required this.isAnimating,
    required this.onPressedMeasure,
    this.remainingSeconds,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 5,
      clipBehavior: Clip.hardEdge,
      color: AppColors.WHITE_PEARL,
      surfaceTintColor: CupertinoColors.lightBackgroundGray,
      shadowColor: CupertinoColors.lightBackgroundGray,
      borderOnForeground: false,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(25), // Change the radius as needed
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.favorite,
                  color: Colors.red,
                  size: 24,
                ),
                SizedBox(width: 8),
                Text(
                  'Heart Rate',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Spacer(),
                Text(
                  '$heartRate',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.red,
                  ),
                ),
                Text(
                  ' BPM',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            Container(
              height: 120,
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.05),
                borderRadius: BorderRadius.circular(8),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SingleHeartRateGraph(
                  heartRate: heartRate,
                  isAnimating: isAnimating,
                ),
              ),
            ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  isAnimating?  Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      'Measuring: $remainingSeconds sec remaining',
                      style: TextStyle(
                        fontSize: 12,
                        color: isAnimating ? Colors.red : Colors.grey[600],
                        fontWeight: isAnimating ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ):SizedBox(),
                  isAnimating?SizedBox(): CupertinoButton(
                    autofocus: true,
                    focusColor: Colors.red,
                    padding: EdgeInsets.zero,
                      onPressed: () {
                        onPressedMeasure();
                  }, child: Text("Measure",style: TextStyle(
                    fontSize: 14,
                    color:  Colors.red ,
                    fontWeight:  FontWeight.bold ,
                  )))
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class SingleHeartRateGraph extends StatefulWidget {
  final int heartRate;
  final bool isAnimating;

  const SingleHeartRateGraph({
    Key? key,
    required this.heartRate,
    required this.isAnimating,
  }) : super(key: key);

  @override
  _SingleHeartRateGraphState createState() => _SingleHeartRateGraphState();
}

class _SingleHeartRateGraphState extends State<SingleHeartRateGraph> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: Duration(seconds: 2),
    );

    if (widget.isAnimating) {
      _animationController.repeat();
    } else {
      _animationController.value = 1.0; // Show full graph when not animating
    }
  }

  @override
  void didUpdateWidget(SingleHeartRateGraph oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Handle animation state changes
    if (widget.isAnimating != oldWidget.isAnimating) {
      if (widget.isAnimating) {
        _animationController.repeat();
      } else {
        _animationController.stop();
        _animationController.value = 1.0; // Show full graph when stopping
      }
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return CustomPaint(
          painter: HeartRatePainter(
            animationValue: _animationController.value,
            heartRate: widget.heartRate,
            isAnimating: widget.isAnimating,
          ),
          size: Size.infinite,
        );
      },
    );
  }
}

class HeartRatePainter extends CustomPainter {
  final double animationValue;
  final int heartRate;
  final bool isAnimating;

  HeartRatePainter({
    required this.animationValue,
    required this.heartRate,
    required this.isAnimating,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.red
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final paintFill = Paint()
      ..color = Colors.red.withOpacity(0.1)
      ..style = PaintingStyle.fill;

    // Generate the path
    final path = Path();
    final fillPath = Path();

    // Start at the bottom left
    final baselineY = size.height * 0.6;
    path.moveTo(0, baselineY);
    fillPath.moveTo(0, size.height);
    fillPath.lineTo(0, baselineY);

    final double width = size.width;
    final double height = size.height;

    // How many complete beats to draw across the width
    final int beats = 4;

    // Draw heart rate beats across the width
    for (int i = 0; i < beats; i++) {
      final double beatWidth = width / beats;
      final double startX = i * beatWidth;

      // Baseline
      path.lineTo(startX + beatWidth * 0.2, baselineY);

      // P wave (small bump)
      path.quadraticBezierTo(
          startX + beatWidth * 0.3,
          baselineY - height * 0.05,
          startX + beatWidth * 0.4,
          baselineY
      );

      // QRS complex (main spike)
      path.lineTo(startX + beatWidth * 0.5, baselineY);
      path.lineTo(startX + beatWidth * 0.55, baselineY - height * 0.45); // Up spike
      path.lineTo(startX + beatWidth * 0.6, baselineY + height * 0.25); // Down spike
      path.lineTo(startX + beatWidth * 0.65, baselineY - height * 0.05); // Small up spike
      path.lineTo(startX + beatWidth * 0.7, baselineY);

      // T wave (medium bump)
      path.quadraticBezierTo(
          startX + beatWidth * 0.8,
          baselineY - height * 0.1,
          startX + beatWidth * 0.9,
          baselineY
      );

      // Back to baseline
      path.lineTo(startX + beatWidth, baselineY);
    }

    // Calculate the visible part of the path based on animation
    final pathMetrics = path.computeMetrics().first;
    final double pathLength = pathMetrics.length;

    // Extract a portion of the path based on animation progress
    final extractPath = pathMetrics.extractPath(
      0,
      isAnimating ? pathLength * animationValue : pathLength, // Full path when not animating
    );

    // Create fill path
    fillPath.addPath(extractPath, Offset.zero);
    fillPath.lineTo(isAnimating ? pathLength * animationValue : pathLength, size.height);
    fillPath.lineTo(0, size.height);
    fillPath.close();

    // Draw fill first, then line on top
    canvas.drawPath(fillPath, paintFill);
    canvas.drawPath(extractPath, paint);
  }

  @override
  bool shouldRepaint(HeartRatePainter oldDelegate) {
    return oldDelegate.animationValue != animationValue ||
        oldDelegate.isAnimating != isAnimating;
  }
}

