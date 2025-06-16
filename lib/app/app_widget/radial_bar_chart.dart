import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

class RadialBarChart extends StatelessWidget {
  int radius;
  int innerRadius;
  int gap;
  double steps;
  double calories;
  double duration;
  RadialBarChart({super.key, this.radius = 80, this.innerRadius = 40, this.gap = 5,this.steps = 65,this.calories = 55,this.duration = 75});
  @override
  Widget build(BuildContext context) {

print("steps HHH ${steps}");
print("calories HHH ${calories}");
print("duration HHH ${duration}");

    final List<_ChartData> chartData = [
      _ChartData('Progress', duration,CupertinoColors.activeBlue),
      _ChartData('Progress', calories,CupertinoColors.destructiveRed),
      _ChartData('Progress', steps,CupertinoColors.activeGreen),
    ];
    return SfCircularChart(
      series: <CircularSeries>[
        RadialBarSeries<_ChartData, String>(
          dataSource: chartData,
          xValueMapper: (_ChartData data, _) => data.x,
          yValueMapper: (_ChartData data, _) => data.y,
          pointColorMapper: (_ChartData data, _) => data.color,
          maximumValue: 100,
          radius: '$radius%',
          innerRadius: '$innerRadius%',
          gap: '$gap%',
          cornerStyle: CornerStyle.bothCurve,
          trackColor: Colors.grey.shade200,
          strokeColor: Colors.transparent,
          dataLabelSettings: DataLabelSettings(isVisible: false),
        ),
        RadialBarSeries<_ChartData, String>(
          dataSource: chartData,
          xValueMapper: (_ChartData data, _) => data.x,
          yValueMapper: (_ChartData data, _) => data.y,
          pointColorMapper: (_ChartData data, _) => data.color,
          maximumValue: 100,
          radius: '$radius%',
          innerRadius: '$innerRadius%',
          gap: '$gap%',
          cornerStyle: CornerStyle.bothCurve,
          trackColor:Colors.grey.shade200,
          strokeColor: Colors.transparent,
          dataLabelSettings: DataLabelSettings(isVisible: false),
        ),
        RadialBarSeries<_ChartData, String>(
          dataSource: chartData,
          xValueMapper: (_ChartData data, _) => data.x,
          yValueMapper: (_ChartData data, _) => data.y,
          pointColorMapper: (_ChartData data, _) => data.color,
          maximumValue: 100,
          radius: '$radius%',
          innerRadius: '$innerRadius%',
          gap: '$gap%',
          cornerStyle: CornerStyle.bothCurve,
          trackColor: Colors.grey.shade200,
          strokeColor: Colors.transparent,
          dataLabelSettings: DataLabelSettings(isVisible: false),
        ),
      ],
    );
  }
}

class _ChartData {
  final String x;
  final double y;
  final Color color;
  _ChartData(this.x, this.y, this.color);
}