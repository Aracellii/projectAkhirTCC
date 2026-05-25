import 'package:flutter/foundation.dart';

const String _authApiPath = '/api/v1/users';
const String _storeApiPath = '/api/v1';
const String _lanIp = '10.109.152.184';
const int _apiPort = 5000;

String get apiBaseUrl {
  if (kIsWeb) {
    return 'http://localhost:5000$_authApiPath';
  }

  switch (defaultTargetPlatform) {
    case TargetPlatform.android:
      // Use 10.0.2.2 for Android emulator, LAN IP for physical device.
      return 'http://$_lanIp:$_apiPort$_authApiPath';
    case TargetPlatform.iOS:
      return 'http://$_lanIp:$_apiPort$_authApiPath';
    default:
      return 'http://localhost:$_apiPort$_authApiPath';
  }
}

String get apiStoreBaseUrl {
  if (kIsWeb) {
    return 'http://localhost:5000$_storeApiPath';
  }

  switch (defaultTargetPlatform) {
    case TargetPlatform.android:
      // Use 10.0.2.2 for Android emulator, LAN IP for physical device.
      return 'http://$_lanIp:$_apiPort$_storeApiPath';
    case TargetPlatform.iOS:
      return 'http://$_lanIp:$_apiPort$_storeApiPath';
    default:
      return 'http://localhost:$_apiPort$_storeApiPath';
  }
}
