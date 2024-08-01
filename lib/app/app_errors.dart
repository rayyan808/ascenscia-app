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

class ELNSamplesException implements Exception {
  String message = "Error loading samples";
  ELNSamplesException(this.message);
}

class MatrixMovementException implements Exception {
  String message = "No more cells in this direction";
  MatrixMovementException(this.message);
}

class SelectedTableMovementException implements Exception {
  String message = "No more selected cells in this direction";
  SelectedTableMovementException();
}

class ELNTableLoadingException implements Exception {
  String message = "Error loading tables";
  ELNTableLoadingException(this.message);
}

class ELNProtocolException implements Exception {
  String message = "Test e";
  ELNProtocolException(this.message);
}

class ELNNoteSendingFailed implements Exception {
  String message = "Failed to send Note";
  ELNNoteSendingFailed(this.message);
}

class ELNTableSendingFailed implements Exception {
  String message = "Failed to sync table";
  ELNTableSendingFailed(this.message);
}

class ELNInvalidPermissions implements Exception {
  String message = "You do not have permissions for action: ";
  String action;
  ELNInvalidPermissions(this.action, this.message);
}

class ELNUnavailable implements Exception {
  String message = "The server didn't respond.";
  String action;
  ELNUnavailable(this.action);
}
