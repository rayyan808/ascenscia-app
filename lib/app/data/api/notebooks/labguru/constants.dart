class LabGuruAPI {
  static final String defaultURL = "https://my.labguru.com/";
  static final String login = "api/v1/sessions";
  static final String projects = "api/v1/projects?token=%s";
  static String experiments = "api/v1/experiments?token=%s&page=%s&page_size=20";
  static String experiment = "api/v1/experiments/%s?token=%s";
  static String protocols = "api/v1/protocols/%s?token=%s";
  static String steps = "api/v1/experiments/%s/elements?token=%s&element_type=steps";
  static String search = "api/v1/searches/global_search?token=%s&size=999&term=%s&model=Experiment";
  static String comments = "api/v1/comments";
  static String elements = "api/v1/elements/%s";
  static String attachments = "api/v1/attachments";
  static String filterExperiments = "api/v1/experiments?token=%s&page=%s&meta=true&kendo=true&%s";
}
