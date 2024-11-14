class ElabFTWAPI {
  static String experiments = "experiments?status=1&limit=20&offset=%s";
  static String experimentsSearch = "experiments?status=1&q=%s";
  static String experiment = "experiments/%s";
  static String protocols = "experiments/%s";
  static String status = "info";
  static String images = "experiments/%s/uploads?entity_type=experiments";
  static String notes = "experiments/%s/comments";
}
