import 'package:elementa/app/app_api_url.dart';
import 'package:elementa/app/data/converters/protocol_html_to_list_converter.dart';
import 'package:elementa/app/data/models/protocol_model.dart';
import 'package:elementa/app/services/network_service.dart';
import 'package:get/get.dart';
import 'package:sprintf/sprintf.dart';

class ProtocolApi extends GetxService {
  var networkService = Get.put(NetworkService());

  Future<List<ProtocolModel>> getAll(expirmentId) async {
    var response =
        await networkService.get(sprintf(AppApiUrl.sections, [expirmentId]));
    var sections = response.data["data"] as List;
    var section = sections.firstWhere(
        (element) => element["sectionType"] == "PROCEDURE",
        orElse: () => null);
    if (section == null) return [];
    var expJournalID = section["expJournalID"];
    response = await networkService
        .get(sprintf(AppApiUrl.sectionContent, [expJournalID]));
    if (response.data["contents"] != null) {
      List<ProtocolModel> protocols =
          ProtcolHtmlToListConverter.convert(response.data["contents"]);
      return protocols;
    }
    return [];
  }
}
