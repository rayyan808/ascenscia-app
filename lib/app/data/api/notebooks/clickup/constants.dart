class ClickUpAPI {
  static final String defaultURL = "https://api.clickup.com/api/v2/";
  static final String team = "team";
  static final String space = "team/%s/space";
  static final String folder = "space/%s/folder";
  static final String list = "folder/%s/list";
  static final String experiments = "list/%s/task";
  static final String experiment = "task/%s?include_markdown_description=true";
  static final String attachement = "task/%s/attachment";
  static final String comment = "task/%s/comment";
  static String protocols = "api/v1/protocols/%s?token=%s";
  static String steps = "api/v1/experiments/%s/elements?token=%s&element_type=steps";
  static String search = "api/v1/searches/global_search?token=%s&size=999&term=%s&model=Experiment";
  static String comments = "api/v1/comments";
  static String elements = "api/v1/elements/%s";
  static String attachments = "api/v1/attachments";
  static String filterExperiments = "api/v1/experiments?token=%s&page=%s&meta=true&kendo=true&%s";
}
