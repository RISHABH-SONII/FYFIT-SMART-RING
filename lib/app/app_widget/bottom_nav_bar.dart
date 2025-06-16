import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:smart_ring/app/app_widget/size_config.dart';

import '../theme/app_colors.dart';
import 'bottom_nav_btn.dart';
import 'clipper.dart';
import 'constants.dart';

class BottomNavBar extends StatelessWidget {
  Function onPressed;
   int currentIndex;
   BottomNavBar({super.key,required this.onPressed,required this.currentIndex});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(AppSizes.blockSizeHorizontal * 4.5, 0, AppSizes.blockSizeHorizontal * 4.5, 15),
      child: Material(
        borderRadius: BorderRadius.circular(30),
        color: Colors.transparent,
        elevation: 6,
        child: Container(
            height: AppSizes.blockSizeHorizontal * 18,
            width: MediaQuery.of(context).size.width,
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(30),
            ),
            child: Stack(
              children: [
                Positioned(
                  top: 0,
                  bottom: 0,
                  left: AppSizes.blockSizeHorizontal * 3,
                  right: AppSizes.blockSizeHorizontal * 3,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      BottomNavBTN(
                        onPressed: (val) {
                          onPressed(val);
                        },
                        icon: CupertinoIcons.heart,
                        currentIndex: currentIndex,
                        index: 0,
                      ),
                      BottomNavBTN(
                        onPressed: (val) {
                          onPressed(val);
                        },
                        icon: Icons.history_rounded,
                        currentIndex: currentIndex,
                        index: 1,
                      ),
                      BottomNavBTN(
                        onPressed: (val) {
                          onPressed(val);
                        },
                        icon: Icons.storefront,
                        currentIndex: currentIndex,
                        index: 2,
                      ),
                      BottomNavBTN(
                        onPressed: (val) {
                          onPressed(val);

                        },
                        icon: CupertinoIcons.profile_circled,
                        currentIndex: currentIndex,
                        index: 3,
                      ),
                    ],
                  ),
                ),
                AnimatedPositioned(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.decelerate,
                    top: 0,
                    left: animatedPositionedLEftValue(currentIndex),
                    child: Column(
                      children: [
                        Container(
                          height: AppSizes.blockSizeHorizontal * 1.0,
                          width: AppSizes.blockSizeHorizontal * 12,
                          decoration: BoxDecoration(
                            color: dynamicColor[currentIndex],
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        ClipPath(
                          clipper: MyCustomClipper(),
                          child: Container(
                            height: AppSizes.blockSizeHorizontal * 15,
                            width: AppSizes.blockSizeHorizontal * 12,
                            decoration: BoxDecoration(
                                gradient: gradient(dynamicColor[currentIndex])),
                          ),
                        ),
                      ],
                    ))
              ],
            )),
      ),
    );
  }
}
