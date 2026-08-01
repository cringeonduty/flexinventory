import 'package:flutter/material.dart';

const double wideBreakpoint = 700;

bool isWide(BuildContext context) => MediaQuery.of(context).size.width >= wideBreakpoint;

class ResponsiveBody extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  const ResponsiveBody({super.key, required this.child, this.maxWidth = 640});

  @override
  Widget build(BuildContext context) {
    if (!isWide(context)) return child;
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(constraints: BoxConstraints(maxWidth: maxWidth), child: child),
    );
  }
}
