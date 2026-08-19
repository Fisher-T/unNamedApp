import 'package:flutter/material.dart';

class CommonUtils {
  static showSnackBar(BuildContext context, String message,
      {bool error = false}) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor:
            error ? Colors.red : Theme.of(context).colorScheme.onSecondary,
      ),
    );
  }

  static void showBottomSheet(
      BuildContext context, Widget Function(BuildContext) builder) {
    showModalBottomSheet(
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(40.0),
      ),
      context: context,
      builder: builder,
    );
  }
}
