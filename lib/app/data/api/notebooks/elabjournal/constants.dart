class ElabJournalAPI {
  static final String login = "auth/user";
  static String experiments = "experiments?\$records=20&\$page=%s";
  static String search = "experiments?\$page=%s&\$records=20&searchName=%s";
  static String study = "studies?studyID=%s";
  static final String studies = "studies";
  static String project = "projects?projectID=%s";
  static final String projects = "projects";
  static final String groups = "groups";
  static final String activeGroups = "groups/active";
  static final String protocols = "protocols";
  static final String notes = "notes";
  static String sections = "experiments/%s/sections";
  static String sectionContent = "experiments/sections/%s/content";
  static String images =
      "experiments/sections/%s/images?fileName=%s&description=%s";
  static String samples = "experiments/sections/%s/samples";
  static String samplesFromBarcodes =
      "samples/forBarcodes?barcodes=%s&\$expand=location";
  static String tables = "experiments/sections/%s/datatable";
  static String excelDownload = "experiments/sections/%s/excel";
  static String excelPreview = "experiments/sections/%s/excel/preview";
  static String protocolVersion = "protocols/version/%s?&\$expand=vars";
  static String excelSection = "experiments/%s/sections";
  static String getFiles = "experiments/sections/%s/files";
  static String downloadFile = "experiments/sections/%s/files/%s";
}
