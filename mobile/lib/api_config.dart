import 'package:flutter/foundation.dart';

const String _authApiPath = '/api/v1/users';
const String _storeApiPath = '/api/v1';
const String _cloudBaseUrl =
    'https://backendproject-195566729257.asia-east1.run.app';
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
