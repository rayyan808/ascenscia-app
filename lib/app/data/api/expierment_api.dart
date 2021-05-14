import 'package:elementa/app/app_api_url.dart';
import 'package:elementa/app/data/models/experiment_collection.dart';
import 'package:elementa/app/services/network_service.dart';
import 'package:get/get.dart';

class ExpiermentApi extends GetxService {
  var networkService = Get.put(NetworkService());

  Future<ExperimentCollection> getAll() async {
    var response = await networkService.get(AppApiUrl.experiments);
    return ExperimentCollection.fromJson(response.data);
  }
}
