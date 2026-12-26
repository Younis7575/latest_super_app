import 'package:fuodz/utils/safe.dart';
import 'package:flutter_callkit_incoming/entities/call_event.dart'
    as call_event;
import 'package:flutter_callkit_incoming/entities/call_kit_params.dart';
import 'package:flutter_callkit_incoming/entities/ios_params.dart';
import 'package:flutter_callkit_incoming/flutter_callkit_incoming.dart'
    as callkit;
import 'package:fuodz/social/helper/imports/common_import.dart';
import 'package:fuodz/social/model/call_model.dart';
import 'agora_call_controller.dart';

class CallData {
  String uuid;
  int id;
  String callerName;
  int callerId;
  String callerImage;
  String channelName;
  String token;
  int type;

  CallData({
    required this.uuid,
    required this.id,
    required this.callerName,
    required this.callerId,
    required this.callerImage,
    required this.channelName,
    required this.token,
    required this.type,
  });

  factory CallData.fromJson(Map<String, dynamic> json) => CallData(
        uuid: Safe.str(json["id"]),
        callerName: Safe.str(json["nameCaller"]),
        type: Safe.integer(json["type"]),
        id: Safe.integer(json["extra"]?["id"]),
        callerId: Safe.integer(json["extra"]?["callerId"]),
        callerImage: Safe.str(json["extra"]?["callerImage"]),
        channelName: Safe.str(json["extra"]?["channelName"]),
        token: Safe.str(json["extra"]?["token"]),
      );
}

class VoipController {
  final AgoraCallController agoraCallController = Get.find();

  endCall(Call call) {
    callkit.FlutterCallkitIncoming.endCall(call.uuid);
  }

  listenerSetup() {
    callkit.FlutterCallkitIncoming.onEvent.listen((event) {
      switch (event!.event) {
        case call_event.Event.actionCallIncoming:
          break;
        case call_event.Event.actionCallStart:
          break;
        case call_event.Event.actionCallAccept:
          Future.delayed(const Duration(seconds: 1), () {
            CallData callData = CallData.fromJson(event.body);

            User opponent = AuthServices.currentUser!;
            opponent.id = callData.callerId;
            opponent.name = callData.callerName;
            opponent.photo = callData.callerImage;

            Call call = Call(
                uuid: callData.uuid,
                callId: callData.id,
                channelName: callData.channelName,
                isOutGoing: false,
                token: callData.token,
                callType: callData.type == 0 ? 1 : 2,
                opponent: opponent);
            agoraCallController.initiateAcceptCall(call: call);
          });

          break;
        case call_event.Event.actionCallDecline:
          Call call = Call(
              uuid: event.body['id'],
              channelName: '',
              isOutGoing: false,
              opponent: AuthServices.currentUser!,
              token: '',
              callType: 0,
              callId: 0);
          //endCall(call);
          agoraCallController.declineCall(call: call);
          break;
        case call_event.Event.actionCallEnded:
          Call call = Call(
              uuid: event.body['id'],
              channelName: '',
              isOutGoing: false,
              opponent: AuthServices.currentUser!,
              token: '',
              callType: 0,
              callId: 0);
          // var params = <String, dynamic>{'id': event.body['id']};
          callkit.FlutterCallkitIncoming.endCall(event.body['id']);
          agoraCallController.receivedEndCallNotification(call);
          break;
        case call_event.Event.actionCallTimeout:
          Call call = Call(
              uuid: event.body['id'],
              channelName: '',
              isOutGoing: false,
              opponent: AuthServices.currentUser!,
              token: '',
              callType: 0,
              callId: 0);
          callkit.FlutterCallkitIncoming.endCall(event.body['id']);
          agoraCallController.declineCall(call: call);
          // }

          break;
        case call_event.Event.actionCallCallback:
          break;
        case call_event.Event.actionCallToggleHold:
          break;
        case call_event.Event.actionCallToggleMute:
          break;
        case call_event.Event.actionCallToggleDmtf:
          break;
        case call_event.Event.actionCallToggleGroup:
          break;
        case call_event.Event.actionCallToggleAudioSession:
          break;
        default:
          break;
      }
    });
  }

  outGoingCall(Call call) async {
    CallKitParams params = CallKitParams(
        id: call.uuid,
        nameCaller: call.opponent.name,
        handle: call.channelName,
        type: call.callType == 1 ? 0 : 1,
        extra: <String, dynamic>{
          'id': call.callId,
          'callerId': AuthServices.currentUser!.id,
          'callerImage': AuthServices.currentUser!.photo,
          'channelName': call.channelName,
          'token': call.token
        },
        ios: const IOSParams(handleType: 'generic'));

    await callkit.FlutterCallkitIncoming.startCall(params);
  }

  missCall(Call call) async {
    CallKitParams params = CallKitParams(
        id: call.uuid,
        nameCaller: call.opponent.name,
        handle: call.channelName,
        type: call.callType == 1 ? 0 : 1,
        extra: <String, dynamic>{
          'id': call.callId,
          'callerId': AuthServices.currentUser!.id,
          'callerImage': AuthServices.currentUser!.photo,
          'channelName': call.channelName,
          'token': call.token
        },
        ios: const IOSParams(handleType: 'generic'));

    await callkit.FlutterCallkitIncoming.showMissCallNotification(params);
  }

  endAllCalls() async {
    await callkit.FlutterCallkitIncoming.endAllCalls();
  }
}
