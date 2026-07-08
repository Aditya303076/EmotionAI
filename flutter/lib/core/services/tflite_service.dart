/// Purpose: Performs offline TensorFlow Lite emotion inference with conditional web compilation.
library;

export 'tflite_service_stub.dart';
export 'tflite_service_stub.dart'
    if (dart.library.io) 'tflite_service_mobile.dart'
    if (dart.library.html) 'tflite_service_web.dart';
