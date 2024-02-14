class NoInternetException implements Exception {
  String message = "No Internet Connection";
  NoInternetException();
}

class ELNSessionExpired implements Exception {
  String message = "Session Expired";
  ELNSessionExpired();
}

class ErrorMsgMapping{
  static Map<String, String> errors ={
    "Exception: 500 error : failed to lazily initialize a collection of role: com.researchspace.model.inventory.Container.barcodes, could not initialize proxy - no Session" 
    : "This error occurs when you load samples in to your experiment that are on your workbench. Currently we are working together with RSpace for a solution! In the meantime, please remove the samples from this experiment in order to load it."
  };
}
