import 'package:flutter/material.dart';
import 'package:smart_ring/app/theme/app_colors.dart';

class SampleWidget extends StatelessWidget {
  const SampleWidget({
    Key? key,
    required this.label,
    required this.color,
  }) : super(key: key);

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.WHITE_IVORY,
      ),
      child: Image.asset("assets/images/ringImage.png",height: 200,width: 200,),
    );
  }
}

