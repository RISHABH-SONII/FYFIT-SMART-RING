import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:smart_ring/app/theme/app_colors.dart';

class SleepGraphWidget extends StatelessWidget {
  final int sleepHours;
  final int sleepMinutes;

  const SleepGraphWidget({
    Key? key,
    required this.sleepHours,
    required this.sleepMinutes,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Calculate total sleep in minutes
    final totalSleepMinutes = (sleepHours * 60) + sleepMinutes;

    // Recommended sleep is around 8 hours (480 minutes)
    final recommendedSleep = 480;

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          _buildSleepBar(context, totalSleepMinutes, recommendedSleep),
          const SizedBox(height: 16),
          _buildSleepQualityIndicator(context, totalSleepMinutes, recommendedSleep),
        ],
      ),
    );
  }

  Widget _buildSleepBar(BuildContext context, int totalSleepMinutes, int recommendedSleep) {
    final percentage = totalSleepMinutes / recommendedSleep;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Sleep Duration', style: Theme.of(context).textTheme.bodyMedium),
            Text(
              '${(percentage * 100).toStringAsFixed(0)}%',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Stack(
          children: [
            Container(
              height: 12,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            Container(
              height: 12,
              width: MediaQuery.of(context).size.width * 0.9 * percentage.clamp(0.0, 1.0),
              decoration: BoxDecoration(
                color: Colors.purple,
                borderRadius: BorderRadius.circular(6),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text('8h (recommended)',style:TextStyle(color:  AppColors.GREY)),
      ],
    );
  }

  Widget _buildSleepQualityIndicator(BuildContext context, int totalSleepMinutes, int recommendedSleep) {
    String qualityText;
    IconData qualityIcon;
    Color qualityColor;

    if (totalSleepMinutes >= recommendedSleep) {
      qualityText = 'Great Sleep';
      qualityIcon = Icons.sentiment_very_satisfied;
      qualityColor = Colors.purple;
    } else if (totalSleepMinutes >= recommendedSleep * 0.75) {
      qualityText = 'Good Sleep';
      qualityIcon = Icons.sentiment_satisfied;
      qualityColor = Colors.purple;
    } else if (totalSleepMinutes >= recommendedSleep * 0.5) {
      qualityText = 'Fair Sleep';
      qualityIcon = Icons.sentiment_neutral;
      qualityColor = Colors.amber;
    } else {
      qualityText = 'Poor Sleep';
      qualityIcon = Icons.sentiment_dissatisfied;
      qualityColor = Colors.red;
    }

    return Row(
      children: [
        Icon(qualityIcon, color: qualityColor, size: 28),
        const SizedBox(width: 8),
        Text(
          qualityText,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: qualityColor,
          ),
        ),
      ],
    );
  }

  Color _getSleepColor(int totalSleepMinutes, int recommendedSleep) {
    if (totalSleepMinutes >= recommendedSleep) {
      return Colors.purple;
    } else if (totalSleepMinutes >= recommendedSleep * 0.75) {
      return Colors.purple;
    } else if (totalSleepMinutes >= recommendedSleep * 0.5) {
      return Colors.amber;
    } else {
      return Colors.red;
    }
  }
}
