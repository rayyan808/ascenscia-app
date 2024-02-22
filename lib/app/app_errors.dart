class NoInternetException implements Exception {
  String message = "No Internet Connection";
  NoInternetException();
}

class ELNSessionExpired implements Exception {
  String message = "Session Expired";
  ELNSessionExpired();
}

class ELNProtocolException implements Exception {
  String message = "Test e";
  ELNProtocolException(this.message);
}

