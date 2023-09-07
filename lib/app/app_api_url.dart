import 'package:ascenscia/app/app_config.dart';

//@TODO: Abstract constants to allow switching between APIs
class AppApiUrl {
  static final String login = AppConfig.rootUrl + "auth/user";
  static final String experiments =
      AppConfig.rootUrl + "experiments?\$records=20&\$page=%s";
  static final String search =
      AppConfig.rootUrl + "experiments?\$page=%s&\$records=20&searchName=%s";
  static final String study = AppConfig.rootUrl + "studies?studyID=%s";
  static final String studies = AppConfig.rootUrl + "studies";
  static final String project = AppConfig.rootUrl + "projects?projectID=%s";
  static final String projects = AppConfig.rootUrl + "projects";
  static final String groups = AppConfig.rootUrl + "groups";
  static final String activeGroups = AppConfig.rootUrl + "groups/active";
  static final String protocols = AppConfig.rootUrl + "protocols";
  static final String notes = AppConfig.rootUrl + "notes";
  static final String sections = AppConfig.rootUrl + "experiments/%s/sections";
  static final String sectionContent =
      AppConfig.rootUrl + "experiments/sections/%s/content";
  static final String images = AppConfig.rootUrl +
      "experiments/sections/%s/images?fileName=%s&description=%s";
  static final String samples =
      AppConfig.rootUrl + "experiments/sections/%s/samples";
  static final String samplesFromBarcodes =
      AppConfig.rootUrl + "samples/forBarcodes?barcodes=%s&\$expand=location";
  static final String tables =
      AppConfig.rootUrl + "experiments/sections/%s/datatable";
  static final String excelPreview =
      AppConfig.rootUrl + "experiments/sections/%s/excel/preview";
  static final String protocolVersion =
      AppConfig.rootUrl + "protocols/version/%s?&\$expand=vars";
}

class LabFolderApi {
  static final String login = AppConfig.rootUrl + "auth/login";
  static final String me = AppConfig.rootUrl + "me";
  static final String projects =
      AppConfig.rootUrl + "projects"; //Every project is an Experiment
  static final String protocols = AppConfig.rootUrl +
      "entries?limit=50&project_ids=%s"; //Every project contains multiple entries
  static final String protocol = AppConfig.rootUrl + "elements/data/%s";
  static final String table = AppConfig.rootUrl + "elements/table/%s";
  static final String newEntry = AppConfig.rootUrl + "entries";
  static final String notes = AppConfig.rootUrl + "elements/text";
  static final String noteImage =
      AppConfig.rootUrl + "elements/file?entry_id=%s&file_name=%s";
}

class BioviaApi {
  static final String login = "https://sandbox.sciencecloud.com/project/api/v1/security/tokens";
  static final String me = AppConfig.rootUrl + "me";
  static final String experiments =
      AppConfig.rootUrl + "experiments?\$format=json"; //Every project is an Experiment
  static final String protocol = AppConfig.rootUrl + "elements/data/%s";
  static final String notes = AppConfig.rootUrl + "experiments/%s/sections";
  static final String noteImage =
      AppConfig.rootUrl + "elements/file?entry_id=%s&file_name=%s";
}

class LabOperatorApi {
  static final String login = AppConfig.rootUrl + "oauth/token";
  static final String me = AppConfig.rootUrl + "me";
  static final String workflows = AppConfig.rootUrl +
      "workflow_runs?page[workflow_runs][size]=9999&filter[workflow_runs][state]=active"; //Every project is an Experiment
  static final String workflow =
      AppConfig.rootUrl + "workflow_runs/%s?template=true";
  static final String workflowStep = AppConfig.rootUrl + "workflow_steps/%s";
  static final String workflowStepTrigger =
      AppConfig.rootUrl + "workflow_steps/%s/trigger";
  static final String protocol = AppConfig.rootUrl + "elements/data/%s";
  static final String table = AppConfig.rootUrl + "elements/table/%s";
  static final String newEntry = AppConfig.rootUrl + "entries";
  static final String notes = AppConfig.rootUrl + "elements/text";
  static final String noteImage =
      AppConfig.rootUrl + "elements/file?entry_id=%s&file_name=%s";
  static final Map<String, String> authObject = {
    "scope": "read write",
    "grant_type": "client_credentials",
    "client_id": "clientId",
    "client_secret": "clientSecret"
  };
}

class GoogleApi {
  static final String rootUrl = "https://www.googleapis.com/auth/drive/";
  static final String experiments = rootUrl + "experiments";
  static final String protocols = AppConfig.rootUrl + "protocols";
  static final String notes = AppConfig.rootUrl + "notes";
  static final String sections = AppConfig.rootUrl + "experiments/%s/sections";
  static final String sectionContent =
      AppConfig.rootUrl + "experiments/sections/%s/content";
}

class ElementaApi {
  static final String login = "api/auth/login";
  static final String validate = "api/auth/validate";
  static final String validateToken = "api/auth/validateToken";
  static final String requestPassword = "api/auth/requestReset";
  static final String audioSocket = "audio/";
  static final String uploadActivity = "api/activities/upload";
  static final String getUserByUsername =
      "api/users/%s/username/%s"; //organization//username
}

class RSpaceApi {
  static String experiments = "documents?pageNumber=%s&pageSize=20";
  static String search = "documents?query=%s";
  static String protocols = "documents/%s";
  static String whoAmI = "userDetails/whoami";
  static String images = "files";
  // INVENTORY FOR SAMPLES
  static String samples = "inventory/v1/listOfMaterials/forDocument/%s";
}

class DeeplTranslateUrl {
  static final String translateUrl = "https://api-free.deepl.com/v2/translate";
}

class OpenAIUrl {
  static final String openAIUrl = "https://api.openai.com/v1/completions";
}
