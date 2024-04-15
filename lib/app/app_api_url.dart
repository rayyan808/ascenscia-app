import 'package:ascenscia/app/app_config.dart';

class NativeConfigs {
  static final callBackSchema = "https://dev.ascenscia.app";
}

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

class BioviaApi {
  static final String standardBioviaUrl = "https://sandbox.sciencecloud.com/";
  static final String login =
      AppConfig.rootUrl + "project/api/v1/security/tokens";
  static final String me = AppConfig.rootUrl + "experiments/api/v1/me";
  static final String experiments = AppConfig.rootUrl +
      "experiments/api/v1/experiments?\$top=20\&\$skip=%s\&\$format=json";
  static final String search = AppConfig.rootUrl +
      "experiments/api/v1/experiments?\$filter=%s\&\$format=json";
  static final String protocols = AppConfig.rootUrl +
      "experiments/api/v1/experiments/%s/sections?\$format=json\&\$expand=sectiondata";
  static final String sections = AppConfig.rootUrl +
      "experiments/api/v1/experiments/%s/sections?\$format=json\&\$expand=sectiondata";
  static final Map<String, dynamic> noteObject = {
    "sectiontypeid": "32",
    "title": "Ascenscia Notes",
    "sectiondata": [
      {
        "datatypeid": "30",
        "Formats": [
          {"Mimetype": "text/html", "Content": "%s"}
        ]
      }
    ]
  };
  static final xml =
      '''<Section xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance">
        <sectiontypeid>11</sectiontypeid>
        <title>Ascenscia image: %s </title>
        <sectiondata>
          <Data>
            <datatypeid>1</datatypeid>
            <Properties xsi:type="ImageParagraphMetaData">
                <!--Put filename for image 1 here. Properties tag is optional, If omitted, default filename will be generated -->
              <FileName>image.jpg</FileName>
            </Properties>
            <Formats>
              <Format>
                <!--image/jpeg or image/png can be used, make sure it matches the Content!-->
                <Mimetype>image/jpeg</Mimetype>
                <!--Insert Base64-encoded image file data for the first page image this Content tag -->
                <Content xsi:type="xsd:base64Binary">%s
                </Content>
              </Format>
            </Formats>
          </Data>
        </sectiondata>
      </Section>
                ''';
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

class LabOperatorApi {
  static final String clientID = "fWRncrYvVJWQJ4Ck6F7k";
  static final String clientSecret = "MsXXn4OyIYuKKIfE6tbwzJs9AGfPTlNh";
  static final String oAuthLogin =
      "https://account.labforward.app/realms/labforward/protocol/openid-connect/auth?response_type=code&client_id=%s&redirect_uri=%s&scope=openid+profile+offline_access";
  static final String oAuthExchange =
      "https://account.labforward.app/realms/labforward/protocol/openid-connect/token";
  static final String oAuthRefresh =
      "https://account.labforward.app/realms/labforward/protocol/openid-connect/token";
  static final String login = AppConfig.rootUrl + "oauth/token";
  static final String me = AppConfig.rootUrl + "me";
  static final String workflows = AppConfig.rootUrl +
      "workflow_runs?page[workflow_runs][size]=9999&filter[workflow_runs][state]=active"; //Every project is an Experiment
  static final String workflow =
      AppConfig.rootUrl + "workflow_runs/%s?template=true";
  static final String workflowStatus =
      AppConfig.rootUrl + "workflow_runs/%s/status";
  static final String workflowStep = AppConfig.rootUrl + "workflow_steps/%s";
  static final String workflowStepTrigger =
      AppConfig.rootUrl + "workflow_steps/%s/trigger";
  static final String protocol = AppConfig.rootUrl + "elements/data/%s";
  static final String table = AppConfig.rootUrl + "elements/table/%s";
  static final String newEntry = AppConfig.rootUrl + "entries";
  static final String comments = AppConfig.rootUrl + "comments";
  static final String noteImage =
      AppConfig.rootUrl + "elements/file?entry_id=%s&file_name=%s";
  static final Map<String, String> authObject = {
    "scope": "read write",
    "grant_type": "client_credentials",
    "client_id": "clientId",
    "client_secret": "clientSecret"
  };
  static final Map<String, Map<String, dynamic>> statusObject = {
    "data": {
      "type": "workflow_run",
      "attributes": {"state": "%s"}
    }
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
  static final String refreshToken = "api/auth/refresh";
  static final String validate = "api/auth/validate";
  static final String verifySession = "api/verifySession";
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

class SciNoteApi {
  static final Map<String, String> authObject = {
    "grant_type": "client_credentials",
    "client_id": "clientId",
    "client_secret": "clientSecret"
  };
  static final String oAuthAuthorize = "oauth/authorize/?client_id=%s&redirect_uri=%s&response_type=code";
  static final String clientID = "2f1cf862-7a13-4899-8bbd-2b8d882d47e6";
  static final String redirectUri = "urn:ietf:wg:oauth:2.0:oob";
  static final String clientSecret = "9f603828-9a92-41a5-a677-de8b4ac963f8";
  static final String oAuthExchange = "oauth/token";
  static final String v1 = "v1/";
  static final String v2 = "v2/";
  static String teams = "teams";
  static String projects = "projects";
  static String experiments = "experiments";
  static String protocols = "protocols/%s/steps";
  static String checklists = "checklists";
  static String checklistItems = "checklist_items";
  static String images = "attachments";
  static String stepNote = "step_texts";
  static String results = "results";
  static String resultText = "texts";
}

class ElabftwApi {
  static String experiments = "experiments";
  static String experiment = "experiments/%s";
  static String protocols = "experiments/%s";
  static String status = "info";
  static String images = "experiments/%s/uploads";
  static String notes = "experiments/%s/comments";
}

class DeeplTranslateUrl {
  static final String translateUrl = "https://api-free.deepl.com/v2/translate";
}

class OpenAIUrl {
  static final String openAIUrl = "https://api.openai.com/v1/completions";
}
