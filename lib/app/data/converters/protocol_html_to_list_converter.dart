import 'package:html/parser.dart';

import 'package:flutter/foundation.dart';

class ProtcolHtmlToListConverter {
  Future<List<String>> convert(contents) async {
    debugPrint('contents: ' + contents);
    var document = parse(contents);
    var steps = document.getElementsByClassName("step");
    print(steps);
    List<String> protocols = [];
    steps.forEach((element) {
      // IF THE STEP IS AN ATTACHMENT, IT DOES NOT HAVE A STEP TITLE
      var checkIfNotAttachement =
          element.getElementsByClassName('stepTitle').length > 0;
      if (checkIfNotAttachement == true) {
        var string = element.getElementsByClassName("stepTitle")[0].innerHtml;
        print(string);
        string +=
            " " + element.getElementsByClassName("stepContents")[0].innerHtml;
        string = string.replaceAll(RegExp("\<(.*?)\>"), "");
        string = string.replaceAll("\n", "");
        string = string.replaceAll("&nbsp;", " ");
        string = string.replaceAll("&amp;", "&");
        protocols.add(string);
      }
    });
    return protocols;
  }
}
