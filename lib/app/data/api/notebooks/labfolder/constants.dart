class LabFolderAPI {
  static String defaultURL = "https://labfolder.labforward.app/api/v2/";
  static final String login = "auth/login";
  static final String me = "me";
  static final String projects = "projects"; //Every project is an Experiment
  static final String entries = "entries?limit=20&offset=%s";
  static String protocols =
      "entries?limit=50&project_ids=%s"; //Every project contains multiple entries
  static String protocol = "elements/data/%s";
  static String table = "elements/table/%s";
  static final String newEntry = "entries";
  static final String notes = "elements/text";
  static String noteImage = "elements/file?entry_id=%s&file_name=%s";
}
