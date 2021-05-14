import 'dart:convert';

import 'package:elementa/app/data/models/protocol_model.dart';
import 'package:html/parser.dart';

class ProtcolHtmlToListConverter {
  static convert(contents) {
    var document = parse(contents);
    var steps = document.getElementsByClassName("step");
    List<ProtocolModel> protocols = [];
    steps.forEach((element) {
      var string = element.getElementsByClassName("stepTitle")[0].innerHtml;
      string +=
          " " + element.getElementsByClassName("stepContents")[0].innerHtml;
      string = string.replaceAll(RegExp("\<(.*?)\>"), "");
      string = string.replaceAll("\n", "");
      string = string.replaceAll("&nbsp;", " ");
      protocols.add(new ProtocolModel(description: string));
    });

    return protocols;
  }
}
