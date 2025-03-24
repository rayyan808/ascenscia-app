import 'package:ascenscia/app/data/api/notebooks/rspace/rspace.dart';
import 'package:ascenscia/app/data/models/experiment_model.dart';
import 'package:flutter/foundation.dart';
import 'package:html/dom.dart';
import 'package:html/parser.dart';

extension RSpaceHelper on RSpace {
  String getFinalContent(dynamic originalSection) {
    String generalNotesContent = "";
    debugPrint(
        "[RSPACE] INCORRECT PROTOCOL, SENDING ONLY GENERAL NOTES AT END OF HTML");

    for (var note in notes) {
      if (note.isUnsentTextNote()) {
        if (!note.isStepNote) {
          // ADD TOGETHER, SEND LATER
          generalNotesContent = generalNotesContent +
              ''' \n <p style="color: #e03e2d;"><strong> Ascenscia General Note taken at ${note.timeStamp.substring(0, 17).replaceAll("T", " ")} ${note.description} ${note.translation} </strong></p>''';
        }
      }
    }
    // Append the new content to the existing document
    var sections = originalSection.data['fields'];
    Document document = parse(sections[0]['content']);
    document.body?.append(Element.html(generalNotesContent));
    return document.outerHtml;
  }

  String getFinalContentFromExperimentModel(
      dynamic originalSection, ExperimentModel experimentModel, int protocolNumber) {
    String generalNotesContent = "";
    var sections = originalSection.data['fields'];
    int sectionNumber =
        experimentModel.protocols[protocolNumber].containerID['sectionNumber'];
    // Parse the HTML content
    Document document = parse(sections[sectionNumber - 1]['content']);
    String contentBeforeArrow = getContentBeforeFirstArrow(document);
    String contentAfterExitIcon = getContentAfterExitIcon(document);
    List<String> localSections = [];
    StringBuffer currentSection = StringBuffer();
    bool collecting = false;
    String photoIDsString = "";
    // Function to add the current section to the list if it's not empty
    void addCurrentSection() {
      if (currentSection.isNotEmpty) {
        localSections.add(currentSection.toString());
        currentSection = StringBuffer();
      }
    }

    // Create photo notes if any
    if(photoIDs.isNotEmpty){
      for(var photoID in photoIDs){
        photoIDsString = photoIDsString + ''' \n Ascenscia Image: <fileId=$photoID>''';
      }
    }

    // Traverse the document and process elements
    for (Element element in document.body!.children) {
      if (element.text.contains('⇒')) {
        if (collecting) {
          addCurrentSection(); // Start a new section
        }
        collecting = true; // Start collecting elements
      }
      if (element.text.contains('⊗')) {
        addCurrentSection(); // End the current section
        collecting = false; // Stop collecting elements
      }
      if (collecting) {
        currentSection
            .write(element.outerHtml); // Add element to the current section
      }
    }
    // GO OVER SECTIONS, COMPARE WITH STEPNOTES
    for (var note in notes) {
      if(note.protocolNumber == protocolNumber){
      if (note.isUnsentTextNote()) {
        if (note.isStepNote) {
          // CHANGE THE SECTION WITH THE CORRESPODING NUMBER
          localSections[note.stepNumber] = localSections[note.stepNumber] +
              ''' \n <p style="color: #e03e2d;"><strong> Ascenscia step note taken at ${note.timeStamp.substring(0, 17).replaceAll("T", " ")} ${note.description} ${note.translation}</strong> </p>''';
        } else {
          // ADD TOGETHER, SEND LATER
          generalNotesContent = generalNotesContent +
              ''' \n <p style="color: #e03e2d;"><strong> Ascenscia General Note taken at ${note.timeStamp.substring(0, 17).replaceAll("T", " ")} ${note.description} ${note.translation} </strong></p>''';
        }
        }
      }
    }
      // ADD LAST SECTION WITH STEP AND GENERAL NOTES
      localSections[localSections.length - 1] =
          localSections[localSections.length - 1] + generalNotesContent;
      // ADD PHOTO NOTES
      localSections[localSections.length - 1] =
          localSections[localSections.length - 1] + photoIDsString;
    // ADD EVERYTHING INCLUDING OTHER STUFF IN HTML
    return contentBeforeArrow +
        localSections.join() +
        "<p>⊗</p>" +
        contentAfterExitIcon;
  }


  String getFinalContentFromExperimentModelSync(
      dynamic originalSection, ExperimentModel experimentModel, int protocolNumber) {
    RegExp inTagRegex = RegExp(r'&lt;in&gt;(.*?)&lt;\/in&gt;');
    var sections = originalSection.data['fields'];
    int sectionNumber =
        experimentModel.protocols[protocolNumber].containerID['sectionNumber'];
    
    // Parse the HTML content
    Document document = parse(sections[sectionNumber - 1]['content']);
    String contentBeforeArrow = getContentBeforeFirstArrow(document);
    String contentAfterExitIcon = getContentAfterExitIcon(document);
    List<String> localSections = [];
    StringBuffer currentSection = StringBuffer();
    bool collecting = false;
    // Function to add the current section to the list if it's not empty
    void addCurrentSection() {
      if (currentSection.isNotEmpty) {
        localSections.add(currentSection.toString());
        currentSection = StringBuffer();
      }
    }

    // Traverse the document and process elements
    for (Element element in document.body!.children) {
      if (element.text.contains('⇒')) {
        if (collecting) {
          addCurrentSection(); // Start a new section
        }
        collecting = true; // Start collecting elements
      }
      if (element.text.contains('⊗')) {
        addCurrentSection(); // End the current section
        collecting = false; // Stop collecting elements
      }
      if (collecting) {
        currentSection
            .write(element.outerHtml); // Add element to the current section
      }
    }

      // GO OVER SECTIONS, PUT IN NEW STEPS
      for (int index = 0; index < localSections.length; index++) {
        // IF IT CONTAINS THE IN /IN REGEX, UPDATE THAT PART ONLY
        localSections[index] = localSections[index].replaceFirstMapped(
          inTagRegex,
          (match) => '&lt;in&gt;${experimentModel.protocols[protocolNumber].descriptions[index].changeValue}&lt;/in&gt;',
        );
      }
   
    // ADD EVERYTHING INCLUDING OTHER STUFF IN HTML
    return contentBeforeArrow +
        localSections.join() +
        "<p>⊗</p>" +
        contentAfterExitIcon;
  }

  List<String> sectionContainsProperlyFormattedProtocol(dynamic section) {
    bool containsArrows = false;
    bool containsExit = false;
    bool properlyFormatted = false;
    // Parse the HTML content
    Document document = parse(section['content']);

    List<String> localSections = [];
    StringBuffer currentSection = StringBuffer();
    bool collecting = false;

    // Function to add the current section to the list if it's not empty
    void addCurrentSection() {
      if (currentSection.isNotEmpty) {
        localSections.add(currentSection.toString());
        currentSection = StringBuffer();
      }
    }

    // Traverse the document and process elements
    for (Element element in document.body!.children) {
      if (element.text.contains('⇒')) {
        if (collecting) {
          addCurrentSection(); // Start a new section
          containsArrows = true;
        }
        collecting = true; // Start collecting elements
      }
      if (element.text.contains('⊗')) {
        containsExit = true;
        addCurrentSection(); // End the current section
        collecting = false; // Stop collecting elements
      }
      if (collecting) {
        currentSection
            .write(element.outerHtml); // Add element to the current section
      }
    }
    if (containsExit && containsArrows) {
      debugPrint("[RSPACE] Protocol properly formatted, analyzing steps");
      properlyFormatted = true;
    } else {
      properlyFormatted = false;
      localSections = [];
    }
    return localSections;
  }

// Convert protocolsections in to steps
  List<String> convertedSteps(dynamic protocolSections) {
    List<String> steps = [];
    var listedProcs = protocolSections.toList();
    if (listedProcs.length == 0) {
      debugPrint('no protocol found');
      // notificationService
      //     .notifyClientError('This experiment is not formatted for Ascenscia');
      return [];
    }
    // Convert the protocol steps, add to list of protocol steps. Additionally, add the raw html steps to another list to use as stepnotes
    for (int i = 0; i < protocolSections.length; i++) {
      var element = listedProcs[i];
      if (element['content'] != "") {
        // Add clean step to list
        String step = element['content']
            .replaceAll("&amp;", "&")
            .replaceAll(RegExp(r'<[^>]*>|&[^;]+;'), '');
        if (step.contains("Ascenscia step")) {
          String result = step.substring(0, step.indexOf('Ascenscia'));
          step = result;
        }
        steps.add(step);
      }
    }
    return steps;
  }

  String getContentBeforeFirstArrow(Document htmlContent) {
    StringBuffer contentBeforeArrow =
        StringBuffer(); // Buffer to store the content before the arrow
    bool arrowEncountered =
        false; // Flag to mark when the first arrow is encountered
    // Traverse through all elements in the body of the document
    for (Element element in htmlContent.body!.children) {
      if (element.text.contains('⇒')) {
        arrowEncountered = true; // Mark that we've hit the first arrow
        break; // Stop collecting content once the first arrow is encountered
      }
      if (!arrowEncountered) {
        // Accumulate the content before the arrow
        contentBeforeArrow.write(element.outerHtml);
      }
    }
    return contentBeforeArrow.toString();
  }

  String getContentAfterExitIcon(Document htmlContent) {
    StringBuffer contentAfterExitIcon =
        StringBuffer(); // Buffer to store the content after the exit icon
    bool exitIconEncountered =
        false; // Flag to mark when the exit icon is encountered
    // Traverse through all elements in the body of the document
    for (Element element in htmlContent.body!.children) {
      if (element.text.contains('⊗')) {
        exitIconEncountered = true; // Mark that we've hit the exit icon
        continue; // Skip this element and start collecting content from the next element
      }
      if (exitIconEncountered) {
        // Accumulate the content after the exit icon
        contentAfterExitIcon.write(element.outerHtml);
      }
    }
    return contentAfterExitIcon.toString();
  }
}
