

import 'package:elementa/app/data/models/protocol_model.dart';
import 'package:html/parser.dart';

class ProtcolHtmlToListConverter {
  static convert(contents) {
    print('contents: '+ contents);
    var document = parse(contents);
    var steps = document.getElementsByClassName("step");
    print(steps);
    List<ProtocolModel> protocols = [];
    steps.forEach((element) {
       // IF THE STEP IS AN ATTACHMENT, IT DOES NOT HAVE A STEP TITLE
        var checkIfNotAttachement = element.getElementsByClassName(
            'stepTitle'
        ).length > 0;
        if(checkIfNotAttachement == true){
          var string = element.getElementsByClassName("stepTitle")[0].innerHtml;
          print(string);
          string +=
              " " + element.getElementsByClassName("stepContents")[0].innerHtml;
          string = string.replaceAll(RegExp("\<(.*?)\>"), "");
          string = string.replaceAll("\n", "");
          string = string.replaceAll("&nbsp;", " ");
          string = string.replaceAll("&amp;", "&");
          protocols.add(new ProtocolModel(description: string));
        }
      });

    return protocols;
  }
}
