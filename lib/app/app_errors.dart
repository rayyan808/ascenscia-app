class NoInternetException implements Exception {
  String message = "No Internet Connection";
  NoInternetException();
}

class ELNSessionExpired implements Exception {
  String message = "Session Expired";
  ELNSessionExpired();
}
