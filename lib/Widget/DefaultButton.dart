// ignore_for_file: prefer_typing_uninitialized_variables

import 'package:flutter/material.dart';

class DefaultButton extends StatelessWidget {
  final content;
  final icon;
  final buttonColor;
  final height;
  final width;
  final padding;
  final borderRadius;

  const DefaultButton({
    Key? key,
    this.content = const Text('Click'),
    this.icon,
    this.buttonColor,
    this.height,
    this.width,
    this.padding = const EdgeInsets.all(16.0),
    this.borderRadius = 10.0,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: buttonColor ?? Theme.of(context).colorScheme.onSecondary,
        borderRadius: BorderRadius.all(
          Radius.circular(borderRadius),
        ),
      ),
      child: Center(
        child: icon != null
            ? Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  icon,
                  const SizedBox(width: 8.0),
                  content,
                ],
              )
            : content,
      ),
    );
  }
}
