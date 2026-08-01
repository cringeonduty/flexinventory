export 'cross_platform_image_stub.dart'
    if (dart.library.io) 'cross_platform_image_io.dart'
    if (dart.library.html) 'cross_platform_image_web.dart';
