import 'package:flutter/foundation.dart';

const String _authApiPath = '/api/v1/users';
const String _storeApiPath = '/api/v1';
const String _cloudBaseUrl =
    'http://10.0.2.2:8080'; // Change to http://localhost:8080 for web, or your PC IP for physical devices
const String _baseUrlOverride = String.fromEnvironment('API_BASE_URL');

String get apiBaseUrl {
  final baseUrl = _baseUrlOverride.isNotEmpty
      ? _baseUrlOverride
      : _cloudBaseUrl;
  return '$baseUrl$_authApiPath';
}

String get apiStoreBaseUrl {
  final baseUrl = _baseUrlOverride.isNotEmpty
      ? _baseUrlOverride
      : _cloudBaseUrl;
  return '$baseUrl$_storeApiPath';
}
