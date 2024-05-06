import 'package:ascenscia/app/services/table_service.dart';
import 'package:flutter/services.dart';

extension TableHelper on TableService {
  Future<dynamic> tableMethodCallHandler(
    MethodCall methodCall,
  ) async {
    switch (methodCall.method) {
      case "predictLUIS":
        break;
    }
  }
}
