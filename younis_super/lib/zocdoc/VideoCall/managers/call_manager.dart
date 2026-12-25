// import 'dart:async';
//
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:universal_io/io.dart';
//
// import 'package:connectycube_flutter_call_kit/connectycube_flutter_call_kit.dart';
// import 'package:connectycube_sdk/connectycube_sdk.dart';
//
// import 'call_kit_manager.dart';
// import '../conversation_screen.dart';
// import '../incoming_call_screen.dart';
// import '../utils/consts.dart';
//
// class CallManager with WidgetsBindingObserver {
//   static String TAG = "CallManager";
//
//   Map<String?, String> _callsMap = {};
//
//   static CallManager get instance => _getInstance();
//   static CallManager? _instance;
//
//   static CallManager _getInstance() {
//     return _instance ??= CallManager._internal();
//   }
//
//   factory CallManager() => _getInstance();
//
//   CallManager._internal();
//
//   P2PClient? _callClient;
//   P2PSession? _currentCall;
//   BuildContext? context;
//
//   init(BuildContext context) {
//     this.context = context;
//
//     _initCustomMediaConfigs();
//
//     WidgetsBinding.instance.addObserver(this);
//
//     if (CubeChatConnection.instance.isAuthenticated()) {
//       _initCalls();
//     } else {
//       _initChatConnectionStateListener();
//     }
//
//     _initCallKit();
//   }
//
//   bool _isInForeground = true;
//
//   @override
//   void didChangeAppLifecycleState(AppLifecycleState state) {
//     super.didChangeAppLifecycleState(state);
//     _isInForeground = state == AppLifecycleState.resumed;
//
//     if (_isInForeground) {
//     } else {}
//   }
//
//   destroy() {
//     P2PClient.instance.destroy();
//     _callsMap.clear();
//   }
//
//   void _initCustomMediaConfigs() {
//     RTCMediaConfig mediaConfig = RTCMediaConfig.instance;
//     mediaConfig.minHeight = 720;
//     mediaConfig.minWidth = 1280;
//     mediaConfig.minFrameRate = 30;
//   }
//
//   void _initCalls() {
//     if (_callClient == null) {
//       _callClient = P2PClient.instance;
//
//       _callClient!.init();
//     }
//
//     _callClient!.onReceiveNewSession = (callSession) async {
//       if (_currentCall != null &&
//           _currentCall!.sessionId != callSession.sessionId) {
//         callSession.reject();
//         return;
//       }
//       _currentCall = callSession;
//
//       var callState = await _getCallState(_currentCall!.sessionId);
//
//       if (callState == CallState.REJECTED) {
//         reject(_currentCall!.sessionId);
//       } else if (callState == CallState.ACCEPTED) {
//         acceptCall(_currentCall!.sessionId);
//       } else if (callState == CallState.UNKNOWN) {
//         _showIncomingCallScreen(_currentCall!);
//       }
//     };
//
//     _callClient!.onSessionClosed = (callSession) async {
//       if (_currentCall != null &&
//           _currentCall!.sessionId == callSession.sessionId) {
//         _currentCall = null;
//         CallKitManager.instance.processCallFinished(callSession.sessionId);
//         await SharedPreferences.getInstance().then((value) async {
//           await value.remove('callSessionCS');
//         });
//       }
//       if (!_isInForeground) {
//         await SharedPreferences.getInstance().then((value) async {
//           await value.remove('callSessionCS');
//         });
//         Get.back();
//       }
//     };
//   }
//
//   void startNewCall(BuildContext context, int callType, Set<int> opponents,
//       {bool startScreenSharing = false}) {
//     if (opponents.isEmpty) return;
//
//     P2PSession callSession = _callClient!.createCallSession(callType, opponents,
//         startScreenSharing: startScreenSharing);
//     _currentCall = callSession;
//
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (context) => ConversationCallScreen(callSession, false),
//       ),
//     );
//
//     _sendStartCallSignalForOffliners(_currentCall!);
//   }
//
//   Future<void> _showIncomingCallScreen(P2PSession callSession) async {
//     await SharedPreferences.getInstance().then((pref) {
//       pref.reload();
//       pref.reload();
//       var tmp = pref.getString('callSessionCS');
//       if (pref.getString('callSessionCS') != null) {
//         CallManager.instance.acceptCall(tmp!);
//       } else {
//         Get.to(() => IncomingCallScreen(callSession));
//       }
//     });
//   }
//
//
//   Future<void> acceptCall(String sessionId) async {
//     ConnectycubeFlutterCallKit.setOnLockScreenVisibility(isVisible: true);
//     if (_currentCall != null) {
//       await SharedPreferences.getInstance().then((pref) {
//         pref.reload();
//         pref.reload();
//         if (pref.getString('callSessionCS') != null) {
//           Get.back();
//           Get.to(() => ConversationCallScreen(_currentCall!, true));
//         } else {
//           Get.off(() => ConversationCallScreen(_currentCall!, true));
//         }
//       });
//     } else {
//       _callsMap[sessionId] = CallState.ACCEPTED;
//     }
//   }
//
//   void reject(String sessionId) {
//     if (_currentCall != null) {
//       CallKitManager.instance.processCallFinished(_currentCall!.sessionId);
//       _currentCall!.reject();
//     } else {
//       Get.back();
//
//       _callsMap[sessionId] = CallState.REJECTED;
//     }
//   }
//
//   void hungUp() {
//     if (_currentCall != null) {
//       CallKitManager.instance.processCallFinished(_currentCall!.sessionId);
//       _sendEndCallSignalForOffliners(_currentCall!);
//       _currentCall!.hungUp();
//     }
//   }
//
//   CreateEventParams _getCallEventParameters(P2PSession currentCall) {
//     CreateEventParams params = CreateEventParams();
//     params.parameters = {
//       'message':
//           "Incoming ${currentCall.callType == CallType.VIDEO_CALL ? "Video" : "Audio"} call",
//       PARAM_CALL_TYPE: currentCall.callType,
//       PARAM_SESSION_ID: currentCall.sessionId,
//       PARAM_CALLER_ID: currentCall.callerId,
//       PARAM_CALLER_NAME: 'User Name',
//       PARAM_CALL_OPPONENTS: currentCall.opponentsIds.join(','),
//     };
//
//     params.notificationType = NotificationType.PUSH;
//     params.environment = CubeEnvironment
//         .DEVELOPMENT;
//
//     params.usersIds = currentCall.opponentsIds.toList();
//
//     return params;
//   }
//
//   void _sendStartCallSignalForOffliners(P2PSession currentCall) {
//     CreateEventParams params = _getCallEventParameters(currentCall);
//     params.parameters[PARAM_SIGNAL_TYPE] = SIGNAL_TYPE_START_CALL;
//     params.parameters[PARAM_IOS_VOIP] = 1;
//
//     createEvent(params.getEventForRequest())
//         .then((cubeEvent) {})
//         .catchError((error) {});
//   }
//
//   void _sendEndCallSignalForOffliners(P2PSession currentCall) {
//     CubeUser? currentUser = CubeChatConnection.instance.currentUser;
//     if (currentUser == null || currentUser.id != currentCall.callerId) return;
//
//     CreateEventParams params = _getCallEventParameters(currentCall);
//     params.parameters[PARAM_SIGNAL_TYPE] = SIGNAL_TYPE_END_CALL;
//
//     createEvent(params.getEventForRequest())
//         .then((cubeEvent) {})
//         .catchError((error) {});
//   }
//
//   void _initCallKit() {
//     CallKitManager.instance.init(
//       onCallAccepted: (uuid) {
//         acceptCall(uuid);
//       },
//       onCallEnded: (uuid) {
//         hungUp();
//       },
//       onMuteCall: (mute, uuid) {
//         _currentCall?.setMicrophoneMute(mute);
//       },
//     );
//   }
//
//   void _initChatConnectionStateListener() {
//     CubeChatConnection.instance.connectionStateStream.listen((state) {
//       if (CubeChatConnectionState.Ready == state) {
//         _initCalls();
//       }
//     });
//   }
//
//   Future<String> _getCallState(String sessionId) async {
//     if (Platform.isAndroid) {
//       return ConnectycubeFlutterCallKit.getCallState(sessionId: sessionId);
//     } else if (Platform.isIOS) {
//       if (_callsMap.containsKey(sessionId)) {
//         return Future.value(_callsMap[sessionId]);
//       }
//     }
//
//     return Future.value(CallState.UNKNOWN);
//   }
// }
