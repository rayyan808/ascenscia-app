class NoInternetException implements Exception {
  String message = "No Internet Connection";
  NoInternetException();
}

class ELNSessionExpired implements Exception {
  String message = "Session Expired";
  ELNSessionExpired();
}

class ELNRequestSyntax implements Exception {
  String message = "The Syntax of the request is incorrect";
  String urlRequest;
  ELNRequestSyntax(this.urlRequest);
}
