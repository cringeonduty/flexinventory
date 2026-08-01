import 'package:flutter/material.dart';

Widget buildFileImage(String path, {BoxFit fit = BoxFit.cover, double? width, double? height}) {
  return Image.network(path, fit: fit, width: width, height: height);
}
