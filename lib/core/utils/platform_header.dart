import 'package:flutter/foundation.dart';

/// Value for the backend's `x-client-platform` header.
String get clientPlatformHeader {
  return defaultTargetPlatform == TargetPlatform.iOS ? 'IOS' : 'ANDROID';
}
