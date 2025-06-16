import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../theme/app_colors.dart';


class CommonTextFieldWidget extends StatefulWidget {
  final String? hint;
  final String? aboveText;
  final int? maxLength;
  final double? height;
  final bool obscureText;
  final Widget? suffixIcon;
  final Function onChanged;
  final bool? isEnable;
  TextInputType? keyboardType;
  final Function(String?) validator;
  final EdgeInsets? padding;
  int? maxLine;
  final TextEditingController controller;
  CommonTextFieldWidget({
    Key? key,
    this.maxLine,
    this.keyboardType,
     this.hint,
    required this.obscureText,
    this.aboveText,
    this.suffixIcon,
    required this.controller,
    required this.onChanged,
    this.maxLength,
    this.height,
    this.isEnable,
    required this.validator,
    this.padding,
  }) : super(key: key);

  @override
  State<CommonTextFieldWidget> createState() => _CommonTextFieldWidgetState();
}

class _CommonTextFieldWidgetState extends State<CommonTextFieldWidget> {
  @override
  String? errorText;
  bool hasFocus = false;

  @override
  Widget build(BuildContext context) {


    return Padding(
      padding: widget.padding ?? const EdgeInsets.symmetric(vertical: 6),
      child: Focus(
        onFocusChange: (bool focus) {
          setState(() {
            hasFocus = focus; // Update the focus state
          });
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Visibility(
                visible: widget.aboveText != null,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Text(
                    "${widget.aboveText}",
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 16),
                  ),
                )),
            Container(
              height: widget.height != null ? widget.height : 58,
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), color: AppColors.WHITE, border: Border.all(color: CupertinoColors.activeBlue, width: 1)),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: TextField(
                      controller: widget.controller,
                      obscureText: widget.obscureText,
                      keyboardType: widget.keyboardType,
                      maxLength: widget.maxLength ?? 50,
                      maxLines: widget.maxLine ?? 1,
                      scrollPadding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom + 50 * 4),
                      style: TextStyle(color:  Colors.black , fontSize: 14, fontWeight: FontWeight.w600),
                      decoration: InputDecoration(
                        hintText: widget.hint??"",
                        enabled: widget.isEnable ?? true,
                        counterText: "",
                        hintStyle: TextStyle(color:  Colors.grey.shade700 ,  fontWeight: FontWeight.normal),
                        contentPadding: const EdgeInsets.only(right: 10, left: 20),
                        errorStyle: const TextStyle(height: 0),
                        focusedBorder: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        border: InputBorder.none,
                        isDense: true,
                      ),
                      onChanged: (value) {
                        setState(() {
                          errorText = null;
                          widget.onChanged(value);
                        });
                      },
                    ),
                  ),
                  Visibility(visible: widget.suffixIcon != null, child: widget.suffixIcon ?? const SizedBox()),
                  const SizedBox(
                    width: 10,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
