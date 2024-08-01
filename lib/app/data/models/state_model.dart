import 'package:ascenscia/app/data/models/note_model.dart';
import 'package:ascenscia/app/data/models/protocol_model.dart';
import 'package:ascenscia/app/data/models/sample_model.dart';
import 'package:flutter/foundation.dart';

class StateModel {
  int selectedStep = -1;
  bool didModifyExperiment = false;
  /* The user makes notes that will be sent to the back-end once UI reconnects*/
  List<NoteModel> pendingNotes = [];
  late ProtocolModel protocol;
  List<SampleModel> samples = [];
  int protocolCount = 0;
  /* State strictly requires index location and modification state.  */
  StateModel(
      {required this.selectedStep,
      required this.didModifyExperiment,
      required this.protocol,
      required this.samples,
      required this.protocolCount});
  /*
    {"didModifyExperiment":true,"experimentStarted":false,
    "pendingNotes":[
      {"audioFile":"/storage/emulated/0/Android/data/com.ascenscia.ascenscia/files/recording_1638490941.wav","confidence":0.8,"description":"Just a normal note, nothing special.","id":-1,"isStep":false},
    {"audioFile":"/storage/emulated/0/Android/data/com.ascenscia.ascenscia/files/recording_1638491320.wav","confidence":0.8,"description":"It\u0027s just a normal note. Nothing to be impressed about.","id":-1,"isStep":false}],
    "protocolCount":1,
    "protocols":["1) Add 2ul 50uM EDTA to Xenopus egg extract 2)add ting 3) Add other stuff","1) Add 2ul 50uM EDTA to Xenopus egg extract 2)add ting 3) Add other stuff","1) Add 2ul 50uM EDTA to Xenopus egg extract 2)add ting 3) Add other stuff"],"selectedStep":0}
*/
  /* Constructs a State Model from a RAW MAPPING provided by NATIVE IFF note added */
  StateModel.fromJSON(Map<String, dynamic> settings) {
    protocol = new ProtocolModel(descriptions: settings['protocols']);
    selectedStep = settings['selectedIStep'];
    didModifyExperiment = settings['didModifyExperiment'];
    pendingNotes = [];
    protocolCount = 0;
    if (settings['pendingNotes'] != null) {
      debugPrint("[STATE MODEL] Native state contains unsaved notes");
      settings['pendingNotes'].forEach((noteEntry) => {
            debugPrint("[STATE MODEL] Formulating Note Model.."),
            pendingNotes.add(new NoteModel.fromNativeJson(noteEntry))
          });
    }
    //  pendingNotes = settings['pendingNotes']; //List<NoteModel> ==> <String (filePath), >, <String(transcript), Int(confidence)>>
  }
  /* Converts model into JSON for sending to NATIVE */
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['selectedStep'] = this.selectedStep;
    data['didModifyExperiment'] = this.didModifyExperiment;
    data['pendingNotes'] =
        this.pendingNotes.map((v) => v.toNativeJson()).toList();
    data['protocolSteps'] = protocol.descriptions.map((step) => step.textContent).toList();
    data['protocolCount'] = this.protocolCount;
    data['samples'] = this.samples.map((v) => v.toJson()).toList();

    return data;
  }
}
