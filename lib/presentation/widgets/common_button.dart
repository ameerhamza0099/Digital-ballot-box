import 'package:flutter/material.dart';

import '../../../helper/resources/dimension_resources.dart';

class CommonButton extends StatelessWidget {
  final Widget child;
  final VoidCallback onTap;
  final Color? buttonColor;

  const CommonButton({
    Key? key,
    required this.child,
    required this.onTap,
    this.buttonColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: Dim.D_50,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(Dim.D_12),
          color: buttonColor ?? Colors.lightBlue,
        ),
        child: Center(
          child: child,
        ),
      ),
    );
  }
}
