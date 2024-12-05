class LabGuruAPI {
  static final String defaultURL = "https://my.labguru.com/";
  static final String login = "api/v1/sessions";
  static final String projects = "api/v1/projects?token=%s";
  static String experiments = "api/v1/experiments?token=%s&page=%s";
  static String experiment = "api/v1/experiments/%s?token=%s";
  static String protocols = "api/v1/protocols/%s?token=%s";
  static String steps = "api/v1/experiments/%s/elements?token=%s&element_type=steps";
  static String search = "api/v1/searches/global_search?token=%s&size=999&term=%s&model=Experiment";
  static String comments = "api/v1/comments";
  static String elements = "api/v1/elements/%s";
  static String attachments = "api/v1/attachments";
  static String filterExperiments = "api/v1/experiments?token=%s&page=%s&&meta=true&kendo=true&filter%5Blogic%5D=and&filter%5Bfilters%5D%5B0%5D%5Bfield%5D=project.title&filter%5Bfilters%5D%5B0%5D%5Boperator%5D=eq&filter%5Bfilters%5D%5B0%5D%5Bvalue%5D=%s";
}
