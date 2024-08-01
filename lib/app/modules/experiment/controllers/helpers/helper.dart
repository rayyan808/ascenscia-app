import 'package:ascenscia/app/app_config.dart';
import 'package:ascenscia/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:flutter/foundation.dart';

extension Helper on ExperimentController {
  Map<String, dynamic> packAzureConfig() {
    var onPremiseMode = settingsService.getOnPremiseMode();

    Map<String, dynamic> azureConfig = {"onPremiseMode": onPremiseMode};
    if (onPremiseMode) {
      azureConfig["azureSTTEndpoint"] = AzureConfig.onPremiseSTTEndpoint;
      azureConfig["azureTTSEndpoint"] = AzureConfig.onPremiseTTSEndpoint;
    } else {
      azureConfig["subscriptionKey"] = AzureConfig.subscriptionKey;
      azureConfig["region"] = AzureConfig.region;
    }
    debugPrint(azureConfig.toString());
    return azureConfig;
  }
}
