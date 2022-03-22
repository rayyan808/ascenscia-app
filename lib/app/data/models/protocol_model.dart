class ProtocolModel {
  String description = "";

  ProtocolModel({
    required this.description,
  });

  ProtocolModel.fromJson(Map<String, dynamic> json) {
    description = json['description'];
  }
  ProtocolModel.fromRawtext(String text){
    description = text;
  }
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['description'] = this.description;
    return data;
  }
}
