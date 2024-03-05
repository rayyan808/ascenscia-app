import 'dart:async';
import 'dart:convert';
import 'package:ascenscia/app/app_errors.dart';
import 'package:dio/dio.dart';

import 'package:ascenscia/app/app_api_url.dart';
import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/data/api/notebooks/notebook_interface.dart';
import 'package:ascenscia/app/data/models/note_model.dart';
import 'package:ascenscia/app/services/elementa_service.dart';
import 'package:ascenscia/app/services/network_service.dart';
import 'package:ascenscia/app/data/models/experiment_collection.dart';
import 'package:ascenscia/app/services/notes_service.dart';
import 'package:ascenscia/app/services/timeline_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:sprintf/sprintf.dart';
import 'package:uni_links/uni_links.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../models/experiment_model.dart';
import '../../models/protocol_model.dart';
import '../../models/sample_model.dart';

class LabOperator implements NotebookInterface {
  /*================= INTERFACE OVERRIDES ==========*/
  @override
  ExperimentCollection? experimentCollection;
  @override
  int currentPage = 0;
  @override
  late String experimentQuery;

  @override
  late TimelineService timelineService;
  @override
  late ElementaService elementaService;
  @override
  late NetworkService networkService;
  /*======== NOTE MANAGEMENT ======*/
  @override
  late NotesService notesService;
  List<NoteModel> get notes => notesService.notes;
  StreamController<NoteModel> controller =
      StreamController<NoteModel>.broadcast();
  /*==============================*/
  /*============= ELN Specific Parameters ==========*/
  late String rootUrl;
  late String clientId;
  late String clientSecret;
  dynamic token;
  @override
  Future<bool> authenticate() async {
    try {
      Map<String, String> params = LabOperatorApi.authObject;
      params['client_secret'] = clientSecret;
      params['client_id'] = clientId;
      params['grant_type'] = "authorization_code";
      params['redirect_uri'] = NativeConfigs.callBackSchema;

      var requestUrl = sprintf(
          LabOperatorApi.oAuthLogin, [clientId, NativeConfigs.callBackSchema]);

      print(requestUrl);
      launchUrl(Uri.parse(requestUrl), mode: LaunchMode.externalApplication);
      uriLinkStream.listen((Uri? link) async {
        if (link != null) {
          print("DEEP LINK: $link");
          print(link.queryParameters.toString());
          final authCode = link.queryParameters["code"]!;
          params['code'] = authCode;
          print("Getting access token from code: $authCode");
          print(params);
          var response = await networkService.post(LabOperatorApi.oAuthExchange,
              body: params,
              headers: {"Content-Type": "application/x-www-form-urlencoded"});
          print(response.data);
          if (response.statusCode != 200) throw "Token Invalid";
          token = response.data['access_token']!;
          uriLinkStream.drain();
        }
        //Currently we only support Deep Links for LabOperator OAUTH
      }, onError: (err) {
        // Handle exception by warning the user their action did not succeed
      });
      /*final result = await FlutterWebAuth2.authenticate(
          url: requestUrl, callbackUrlScheme: "https");*/
      /* var result = {};
      print(result);
      
      ;
      //Convert Code to Token
      ;*/
      return true;
    } catch (e) {
      reportEvent("authenticaton-failure", {"Error": e.toString()});
      return false;
    }
  }

  @override
  Future<ExperimentCollection> getExperiments([String? identifier]) async {
    Response response =
        await networkService.get(sprintf(LabOperatorApi.workflows, []));
    if (response.statusCode == 401) {
      return (await authenticate()
          ? getExperiments()
          : throw ELNSessionExpired());
    }
    List<dynamic> listOfProjects = response.data['data'];
    //Obtain a list of experiments and form an Experiment collection
    experimentCollection = /*listOfProjects == null ? ExperimentCollection.fromExperimentList([]) :*/
        ExperimentCollection.fromLabOperatorJson(listOfProjects);
    return experimentCollection!;
  }

  @override
  Future<ExperimentCollection> searchExperiments([String? identifier]) async {
    Response response =
        await networkService.get(sprintf(LabOperatorApi.workflows, []));
    if (response.statusCode == 401) {
      return await authenticate()
          ? searchExperiments()
          : throw ELNSessionExpired();
    }
    //print(response.data['data']);
    List<dynamic> listOfProjects = response.data['data'];
    //Obtain a list of experiments and form an Experiment collection
    experimentCollection = /*listOfProjects == null ? ExperimentCollection.fromExperimentList([]) :*/
        ExperimentCollection.fromLabOperatorJson(listOfProjects);
    return experimentCollection!;
  }

  Future<List<ProtocolModel>> getProtocols(
      ExperimentModel experimentModel) async {
    List<ProtocolModel> protocolList = [];
    ProtocolModel protocolModel;
    List<String> stepsList = [];
    //Query all entries with studyID and add all protocols inside the project
    debugPrint("Getting protocols inside project ${experimentModel.projectID}");
    Response rawResponse = await networkService.get(
        sprintf(LabOperatorApi.workflow, ["${experimentModel.projectID}"]));
    if (rawResponse.statusCode == 401) {
      return await authenticate()
          ? getProtocols(experimentModel)
          : throw "Session Expired and Re-Authentication failed";
    }
    // POPULATE THE PROTOCOL (TEXT)
    //print(rawResponse.data['data']['attributes']['template']['steps']);
    // FOR EACH STEP, GET THE SUBSTEPS (THESE ARE CALLED PRIMARY)

    var steps = 0;
    String title = '';
    var substeps;
    rawResponse.data['data']['attributes']['template']['steps']
        .forEach((k, v) => {
              title = v['info']['title'],
              steps = steps + 1,
              substeps = 0,
              v['substeps'].forEach((substepKey) => {
                    if (substepKey.containsKey('primary'))
                      {
                        substeps = substeps + 1,
                        //debugPrint('$steps $substeps') (leaving for later debugging)
                        stepsList.add('$title: $steps.$substeps')
                      }
                  }),
            });
    protocolModel = new ProtocolModel(descriptions: stepsList);
    protocolModel.expJournalID = 'test';
    protocolModel.containerID = 'test';
    protocolModel.name = 'test';
    protocolList.add(protocolModel);
    return protocolList;
  }

  @override
  Future<List<SampleModel>> getSamples(ExperimentModel model) async {
    return [];
  }

  @override
  Future<String> getOriginalProtocol(ExperimentModel model) async {
    return "";
  }

  @override
  Future<List<List>> getTables(ExperimentModel model) async {
    return [];
  }

  @override
  Future<List<String>> getCustomSections(ExperimentModel model) async {
    return [];
  }

  Future<bool> sendNotesToServer(ExperimentModel experimentModel) async {
    try {
      for (var note in notes) {
        if (note.serverState == NoteModelServerState.sent) {
          debugPrint('note that was sent found!');
        } else {
          await createNote(note).then((value) {
            note.serverState = NoteModelServerState.sent;
            controller.add(note);
          }); /*.catchError((onError) {
          
          note.serverState = NoteModelServerState.failed;
          controller.add(note);
          throw new Exception("Error during note upload to ELN");
        });*/
        }
        timelineService.noteSent(note.audioLength);
      }
      elementaService.createEvent('send_to_eln', {});
      return true;
    } on PlatformException catch (ex) {
      print(ex.message);
      return false;
    }
  }

  Future<bool> createNote(NoteModel note) async {
    // IN LABOPERATOR, WE CAN SEND ONLY COMMENTS
    try {
      var params = {
        "data": {
          "type": "comment",
          "attributes": {
            "content":
                "{\"blocks\":[{\"key\":\"e2rrn\",\"text\":\"${note.description}\",\"type\":\"unstyled\",\"depth\":0,\"inlineStyleRanges\":[],\"entityRanges\":[],\"data\":{}}],\"entityMap\":{}}",
            "owner_id": "1"
          },
          "relationships": {
            "commentable": {
              "data": {
                "id": note.labOperatorStepID.toString(),
                "type": "WorkflowStep"
              }
            }
          }
        }
      };
      print(params);
      var response;
      response = await networkService.post(
          sprintf(LabOperatorApi.comments, []), //elements/text
          body: params);
      if (response.statusCode != 201) {
        return false;
      }
    } catch (e) {
      debugPrint("Error during sending note" + e.toString());
      return false;
    }
    return true;
  }

  @override
  void initialize(TimelineService t, NetworkService x, ElementaService y,
      NotesService z, String root,
      [args]) {
    timelineService = t;
    networkService = x;
    elementaService = y;
    notesService = z;
    rootUrl = root;
    if (args['clientId'] != null || args['clientSecret'] != null) {
      clientId = args['clientId'];
      clientSecret = args['clientSecret'];
    }
  }

  @override
  void reportEvent(String eventName, Map<String, dynamic> params) {
    params.addAll({'api': 'LabOperator'});
    elementaService.createEvent(eventName, params);
  }

  @override
  Future<void> setQueryParameters(Map<dynamic, String> params) async {
    // throw ("UNIMPLEMENTED");
    await Future.value("UNIMPLEMENTED");
  }

  @override
  void resetPageData() {
    currentPage = 0;
    experimentCollection?.data = [];
  }
}
