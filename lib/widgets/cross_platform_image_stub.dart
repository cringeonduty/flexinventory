import 'package:flutter/material.dart';

Widget buildFileImage(String path, {BoxFit fit = BoxFit.cover, double? width, double? height}) {
  return SizedBox(
    width: width,
    height: height,
    child: const Icon(Icons.image_not_supported_outlined),
  );
}
