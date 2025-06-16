import 'package:flutter/cupertino.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';

extension PaddingExtensions on Widget {
  /// Padding only on top
  Widget paddingTop(double value) => Padding(padding: EdgeInsets.only(top: value), child: this);

  /// Padding only on bottom
  Widget paddingBottom(double value) => Padding(padding: EdgeInsets.only(bottom: value), child: this);

  /// Padding only on left
  Widget paddingLeft(double value) => Padding(padding: EdgeInsets.only(left: value), child: this);

  /// Padding only on right
  Widget paddingRight(double value) => Padding(padding: EdgeInsets.only(right: value), child: this);

  /// Symmetric vertical padding (top and bottom)
  Widget paddingVertical(double value) => Padding(padding: EdgeInsets.symmetric(vertical: value), child: this);

  /// Symmetric horizontal padding (left and right)
  Widget paddingHorizontal(double value) => Padding(padding: EdgeInsets.symmetric(horizontal: value), child: this);

  /// Padding on all sides
  Widget paddingAll(double value) => Padding(padding: EdgeInsets.all(value), child: this);
}
