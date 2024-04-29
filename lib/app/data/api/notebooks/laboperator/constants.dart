import 'package:flutter_dotenv/flutter_dotenv.dart';

class LabOperatorAPI {
  static String defaultURL = "https://laboperator.labforward.app/api/v2/%s/";
  static final String clientID = dotenv.get("LABOPERATOR_CLIENT_ID");
  static final String clientSecret = dotenv.get("LABOPERATOR_CLIENT_SECRET");
  static final String oAuthLogin =
      "https://account.labforward.app/realms/labforward/protocol/openid-connect/auth?response_type=code&client_id=%s&redirect_uri=%s&scope=openid+profile+offline_access";
  static final String oAuthExchange =
      "https://account.labforward.app/realms/labforward/protocol/openid-connect/token";
  static final String oAuthRefresh =
      "https://account.labforward.app/realms/labforward/protocol/openid-connect/token";
  static final String login = "oauth/token";
  static final String applications = "applications";
  static final String workflows =
      "workflow_runs?page[workflow_runs][size]=9999&filter[workflow_runs][state]=active"; //Every project is an Experiment
  static String workflow = "workflow_runs/%s?template=true";
  static String workflowStatus = "workflow_runs/%s/status";
  static String workflowStep = "workflow_steps/%s";
  static String workflowStepTrigger = "workflow_steps/%s/trigger";
  static String protocol = "elements/data/%s";
  static String table = "elements/table/%s";
  static final String newEntry = "entries";
  static final String comments = "comments";
  static String noteImage = "elements/file?entry_id=%s&file_name=%s";
  static final Map<String, String> authObject = {
    "scope": "read write",
    "grant_type": "client_credentials",
    "client_id": "clientId",
    "client_secret": "clientSecret"
  };
  static Map<String, Map<String, dynamic>> statusObject = {
    "data": {
      "type": "workflow_run",
      "attributes": {"state": "%s"}
    }
  };
}
