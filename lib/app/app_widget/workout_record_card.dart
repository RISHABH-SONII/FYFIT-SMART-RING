import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../utils/strings.dart';
import 'constants.dart';

class WorkoutRecordCard extends StatelessWidget {
  String formattedDateTime;

  WorkoutRecordCard({super.key,required this.formattedDateTime});

  @override
  Widget build(BuildContext context) {
    return _buildWorkOutCard();
  }

   Widget _buildWorkOutCard() {
     return  Card(
       elevation: 5,
       clipBehavior: Clip.hardEdge,
       color: AppColors.WHITE_PEARL,
       surfaceTintColor: CupertinoColors.lightBackgroundGray,
       shadowColor: CupertinoColors.lightBackgroundGray,
       borderOnForeground: false,
       shape: RoundedRectangleBorder(
         borderRadius: BorderRadius.circular(25), // Change the radius as needed
       ),
       child: Container(
         decoration: BoxDecoration(
             color: AppColors.WHITE_PEARL,
             borderRadius: BorderRadius.circular(25),
             boxShadow: shadow),
         padding: const EdgeInsets.all(20),
         child: Column(
             mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
           Row(mainAxisAlignment: MainAxisAlignment.start, children: [
             Icon(Icons.heart_broken, color: Colors.deepOrangeAccent,size: 30),
             SizedBox(width: 10),
             Text(AppStrings.workout_records, style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 20)),
           ]),
            Text(formattedDateTime,style: TextStyle(color: Colors.grey,fontSize: 14,fontWeight: FontWeight.bold)),
           SizedBox(height: 20),
           Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
             _buildStepWidget(title:"Total Times",icon: Icon(Icons.directions_walk_rounded,color: Colors.deepOrangeAccent),iconColor: Colors.deepOrangeAccent,desc:"Time"),
             _buildStepWidget(title:"Total Calories",icon: Icon(Icons.local_fire_department,color: Colors.deepOrangeAccent),iconColor: Colors.deepOrangeAccent,desc:"kCal"),
             _buildStepWidget(title:"Total Duration",icon: Icon(CupertinoIcons.clock_fill,color: Colors.deepOrangeAccent),iconColor: Colors.deepOrangeAccent,desc:"min"),
           ])
         ]),
       ),
     );
   }
   Widget _buildStepWidget({required String title,required Icon icon,required Color iconColor,required String desc}) {
     return Column(
       mainAxisSize: MainAxisSize.min,
       crossAxisAlignment: CrossAxisAlignment.center,
       mainAxisAlignment: MainAxisAlignment.center,
       children: [
         Text(title,style: TextStyle(color: Colors.grey,fontSize: 14,fontWeight: FontWeight.bold)),
         Row(children: [icon,_buildDotText(textColor: iconColor)]),
         Text(desc,style: TextStyle(color: Colors.grey,fontSize: 12,fontWeight: FontWeight.normal)),
       ],
     );
   }
  Widget _buildDotText({required Color textColor}){
    return Text("--",style: TextStyle(color: textColor,fontSize: 20,fontWeight: FontWeight.w900,height: 0));
  }

}
