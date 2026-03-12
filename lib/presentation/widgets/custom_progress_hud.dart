import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../helper/resources/dimension_resources.dart';

class CustomProgressHUD extends StatelessWidget {
  final bool inAsyncCall;
  final double opacity;
  final Color color;
  final Widget progressIndicator;
  final bool dismissible;
  final Widget child;

  const CustomProgressHUD({
    Key? key,
    required this.inAsyncCall,
    this.opacity = 0.3,
    this.color = Colors.white,
    this.progressIndicator = const CircularProgressIndicator(
      color: Colors.deepPurple,
    ),
    this.dismissible = false,
    required this.child,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (!inAsyncCall) return child;

    return Stack(
      children: [
        child,
        Opacity(
          opacity: opacity,
          child: ModalBarrier(dismissible: dismissible, color: color),
        ),
        Center(
            child: Platform.isIOS
                ? CupertinoActivityIndicator(
                    color: Colors.deepPurple.shade600,
                    radius: Dim.D_20.h,
                  )
                : progressIndicator),
      ],
    );
  }
}
