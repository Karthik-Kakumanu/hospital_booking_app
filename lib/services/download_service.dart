// Conditional export: web implementation when running on the web, mobile otherwise.
export 'download_service_mobile.dart'
    if (dart.library.html) 'download_service_web.dart';
