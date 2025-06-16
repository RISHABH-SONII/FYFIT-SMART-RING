import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';


class CommonButton extends StatelessWidget {
  final String btnText;
  final bool? isLoading;
  final Color btnColor;
   Function? onPressed;

   CommonButton({
    Key? key,
    required this.btnText,
    this.isLoading,
     this.onPressed,
    this.btnColor = AppColors.BLUE,
  }) : super(key: key);
  @override
  @override
  Widget build(BuildContext context) {
    return CupertinoButton(
      padding: EdgeInsets.zero,
      onPressed: () {
        if(onPressed != null){
          onPressed!();
        }
      },
      child: Container(
        height: 55,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        margin: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
            color: btnColor, borderRadius: BorderRadius.circular(12)),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.max,
          children: [
            isLoading == true
                ? SizedBox(
              height: 20,
              width: 20,
                  child: const CircularProgressIndicator(
                      color: Colors.white,
                    ),
                )
                : Expanded(
                  child: Text(
                      btnText,
                      maxLines: 1,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          overflow: TextOverflow.ellipsis,
                          fontWeight: FontWeight.w700),
                    ),
                ),
          ],
        ),
      ),
    );
  }
}
