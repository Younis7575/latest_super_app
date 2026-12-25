// import 'package:connectycube_sdk/connectycube_sdk.dart';
// import 'package:flutter/foundation.dart';
// import 'package:flutter/material.dart';
// import 'package:universal_io/io.dart';
//
// import 'managers/call_manager.dart';
// import 'utils/platform_utils.dart';
//
// class ConversationCallScreen extends StatefulWidget {
//   final P2PSession _callSession;
//   final bool _isIncoming;
//
//   @override
//   State<StatefulWidget> createState() {
//     return _ConversationCallScreenState(_callSession, _isIncoming);
//   }
//
//   ConversationCallScreen(this._callSession, this._isIncoming);
// }
//
// class _ConversationCallScreenState extends State<ConversationCallScreen>
//     implements RTCSessionStateCallback<P2PSession> {
//   final P2PSession _callSession;
//   final bool _isIncoming;
//   bool _isCameraEnabled = true;
//   bool _isSpeakerEnabled = true;
//   bool _isMicMute = false;
//
//   RTCVideoRenderer? localRenderer;
//   Map<int?, RTCVideoRenderer> remoteRenderers = {};
//
//   bool _enableScreenSharing;
//
//   MediaStream? _localMediaStream;
//
//   Widget? _localVideoView;
//
//   bool _needRebuildLocalVideoView = true;
//
//   _ConversationCallScreenState(this._callSession, this._isIncoming)
//       : _enableScreenSharing = !_callSession.startScreenSharing;
//
//   @override
//   void initState() {
//     super.initState();
//
//     _callSession.onLocalStreamReceived = _addLocalMediaStream;
//     _callSession.onRemoteStreamReceived = _addRemoteMediaStream;
//     _callSession.onSessionClosed = _onSessionClosed;
//
//     _callSession.setSessionCallbacksListener(this);
//
//     if (_isIncoming) {
//       _callSession.acceptCall();
//     } else {
//       _callSession.startCall();
//       print("_isIncoming : Here start call");
//     }
//   }
//
//   @override
//   Future<void> dispose() async {
//     super.dispose();
//
//     stopBackgroundExecution();
//
//     localRenderer?.srcObject = null;
//     localRenderer?.dispose();
//
//     remoteRenderers.forEach((opponentId, renderer) {
//       try {
//         renderer.srcObject = null;
//         renderer.dispose();
//       } catch (e) {}
//     });
//   }
//
//   Future<void> _addLocalMediaStream(MediaStream stream) async {
//     _localMediaStream = stream;
//
//     if (!mounted) return;
//
//     setState(() {
//       _needRebuildLocalVideoView = localRenderer == null;
//     });
//
//     /// workaround for updating localVideo in Safari browser
//
//     localRenderer?.srcObject = _localMediaStream;
//   }
//
//   void _addRemoteMediaStream(session, int userId, MediaStream stream) {
//     _onRemoteStreamAdd(userId, stream);
//   }
//
//   Future<void> _removeMediaStream(callSession, int userId) async {
//     RTCVideoRenderer? videoRenderer = remoteRenderers[userId];
//     if (videoRenderer == null) return;
//
//     videoRenderer.srcObject = null;
//     videoRenderer.dispose();
//
//     setState(() {
//       remoteRenderers.remove(userId);
//     });
//   }
//
//   void _onSessionClosed(session) {
//     _callSession.removeSessionCallbacksListener();
//
//     // Navigator.pushReplacement(
//     //   context,
//     //   MaterialPageRoute(
//     //     builder: (context) => LoginScreen(),
//     //   ),
//     // );
//     Navigator.pop(context);
//   }
//
//   void _onRemoteStreamAdd(int opponentId, MediaStream stream) async {
//     RTCVideoRenderer streamRender = RTCVideoRenderer();
//     await streamRender.initialize();
//     streamRender.srcObject = stream;
//     setState(() {
//       remoteRenderers[opponentId] = streamRender;
//     });
//   }
//
//   Future<Widget> _buildLocalVideoItem() async {
//     if (localRenderer == null) {
//       localRenderer = RTCVideoRenderer();
//       await localRenderer!.initialize();
//     }
//
//     localRenderer?.srcObject = _localMediaStream;
//
//     _localVideoView = Expanded(
//         child: RTCVideoView(
//       localRenderer!,
//       objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
//       mirror: true,
//     ));
//     _needRebuildLocalVideoView = false;
//
//     return _localVideoView!;
//   }
//
//   List<Widget> renderStreamsGrid(Orientation orientation) {
//     List<Widget> streamsExpanded = [];
//
//     if (_localMediaStream != null) {
//       streamsExpanded.add(_localVideoView == null
//           ? FutureBuilder<Widget>(
//               future: _needRebuildLocalVideoView
//                   ? _buildLocalVideoItem()
//                   : Future.value(_localVideoView),
//               builder: (context, snapshot) {
//                 if (snapshot.hasData) {
//                   return snapshot.data!;
//                 } else {
//                   return Expanded(child: Container());
//                 }
//               })
//           : _localVideoView != null
//               ? _localVideoView!
//               : Expanded(child: Container()));
//     }
//
//     streamsExpanded.addAll(remoteRenderers.entries
//         .map(
//           (entry) => Expanded(
//             child: RTCVideoView(
//               entry.value,
//               objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
//               mirror: false,
//             ),
//           ),
//         )
//         .toList());
//
//     if (streamsExpanded.length > 2) {
//       List<Widget> rows = [];
//
//       for (var i = 0; i < streamsExpanded.length; i += 2) {
//         var chunkEndIndex = i + 2;
//
//         if (streamsExpanded.length < chunkEndIndex) {
//           chunkEndIndex = streamsExpanded.length;
//         }
//
//         var chunk = streamsExpanded.sublist(i, chunkEndIndex);
//
//         rows.add(
//           Expanded(
//             child: orientation == Orientation.portrait
//                 ? Row(children: chunk)
//                 : Column(children: chunk),
//           ),
//         );
//       }
//
//       return rows;
//     }
//
//     return streamsExpanded;
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return WillPopScope(
//       onWillPop: () => _onBackPressed(context),
//       child: Scaffold(
//         body: Stack(fit: StackFit.loose, clipBehavior: Clip.none, children: [
//           _isVideoCall()
//               ? OrientationBuilder(
//                   builder: (context, orientation) {
//                     return Center(
//                       child: Container(
//                         child: orientation == Orientation.portrait
//                             ? Column(
//                                 mainAxisAlignment:
//                                     MainAxisAlignment.spaceEvenly,
//                                 children: renderStreamsGrid(orientation))
//                             : Row(
//                                 mainAxisAlignment:
//                                     MainAxisAlignment.spaceEvenly,
//                                 children: renderStreamsGrid(orientation)),
//                       ),
//                     );
//                   },
//                 )
//               : Center(
//                   child: Column(
//                     mainAxisSize: MainAxisSize.min,
//                     children: <Widget>[
//                       Padding(
//                         padding: EdgeInsets.only(bottom: 24),
//                         child: Text(
//                           "Audio call",
//                           style: TextStyle(fontSize: 28),
//                         ),
//                       ),
//                       Padding(
//                         padding: EdgeInsets.only(bottom: 12),
//                         child: Text(
//                           "Members:",
//                           style: TextStyle(
//                               fontSize: 20, fontStyle: FontStyle.italic),
//                         ),
//                       ),
//                       Text(
//                         _callSession.opponentsIds.join(", "),
//                         style: TextStyle(fontSize: 20),
//                       ),
//                     ],
//                   ),
//                 ),
//           Align(
//             alignment: Alignment.bottomCenter,
//             child: _getActionsPanel(),
//           ),
//         ]),
//       ),
//     );
//   }
//
//   Widget _getActionsPanel() {
//     return Container(
//       margin: EdgeInsets.only(bottom: 16, left: 8, right: 8),
//       child: ClipRRect(
//         borderRadius: BorderRadius.only(
//             bottomLeft: Radius.circular(32),
//             bottomRight: Radius.circular(32),
//             topLeft: Radius.circular(32),
//             topRight: Radius.circular(32)),
//         child: Container(
//           padding: EdgeInsets.all(4),
//           color: Colors.black26,
//           child: Row(
//             // mainAxisSize: MainAxisSize.min,
//             children: <Widget>[
//               Expanded(
//                 child: Padding(
//                   padding: EdgeInsets.only(right: 4),
//                   child: FloatingActionButton(
//                     elevation: 0,
//                     heroTag: "Mute",
//                     child: Icon(
//                       Icons.mic,
//                       color: _isMicMute ? Colors.grey : Colors.white,
//                     ),
//                     onPressed: () => _muteMic(),
//                     backgroundColor: Colors.black38,
//                   ),
//                 ),
//               ),
//               Expanded(
//                 child: Padding(
//                   padding: EdgeInsets.only(right: 4),
//                   child: FloatingActionButton(
//                     elevation: 0,
//                     heroTag: "Speacker",
//                     child: Icon(
//                       Icons.volume_up,
//                       color: _isSpeakerEnabled ? Colors.white : Colors.grey,
//                     ),
//                     onPressed: () => _switchSpeaker(),
//                     backgroundColor: Colors.black38,
//                   ),
//                 ),
//               ),
//               Expanded(
//                 child: Visibility(
//                   visible: kIsWeb || Platform.isIOS || Platform.isAndroid,
//                   child: Padding(
//                     padding: EdgeInsets.only(right: 4),
//                     child: FloatingActionButton(
//                       elevation: 0,
//                       heroTag: "ToggleScreenSharing",
//                       child: Icon(
//                         _enableScreenSharing
//                             ? Icons.screen_share
//                             : Icons.stop_screen_share,
//                         color: Colors.white,
//                       ),
//                       onPressed: () => _toggleScreenSharing(),
//                       backgroundColor: Colors.black38,
//                     ),
//                   ),
//                 ),
//               ),
//               Expanded(
//                 child: Visibility(
//                   visible: _enableScreenSharing,
//                   child: Padding(
//                     padding: EdgeInsets.only(right: 4),
//                     child: FloatingActionButton(
//                       elevation: 0,
//                       heroTag: "SwitchCamera",
//                       child: Icon(
//                         Icons.switch_video,
//                         color: _isVideoEnabled() ? Colors.white : Colors.grey,
//                       ),
//                       onPressed: () => _switchCamera(),
//                       backgroundColor: Colors.black38,
//                     ),
//                   ),
//                 ),
//               ),
//               Expanded(
//                 child: Visibility(
//                   visible: _enableScreenSharing,
//                   child: Padding(
//                     padding: EdgeInsets.only(right: 4),
//                     child: FloatingActionButton(
//                       elevation: 0,
//                       heroTag: "ToggleCamera",
//                       child: Icon(
//                         Icons.videocam,
//                         color: _isVideoEnabled() ? Colors.white : Colors.grey,
//                       ),
//                       onPressed: () => _toggleCamera(),
//                       backgroundColor: Colors.black38,
//                     ),
//                   ),
//                 ),
//               ),
//               SizedBox(width: 20),
//               Expanded(
//                 child: Padding(
//                   padding: EdgeInsets.only(left: 0),
//                   child: FloatingActionButton(
//                     child: Icon(
//                       Icons.call_end,
//                       color: Colors.white,
//                     ),
//                     backgroundColor: Colors.red,
//                     onPressed: () => _endCall(),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   _endCall() {
//     CallManager.instance.hungUp();
//   }
//
//   Future<bool> _onBackPressed(BuildContext context) {
//     return Future.value(false);
//   }
//
//   _muteMic() {
//     setState(() {
//       _isMicMute = !_isMicMute;
//       _callSession.setMicrophoneMute(_isMicMute);
//     });
//   }
//
//   _switchCamera() {
//     if (!_isVideoEnabled()) return;
//
//     _callSession.switchCamera();
//   }
//
//   _toggleCamera() {
//     if (!_isVideoCall()) return;
//
//     setState(() {
//       _isCameraEnabled = !_isCameraEnabled;
//       _callSession.setVideoEnabled(_isCameraEnabled);
//     });
//   }
//
//   _toggleScreenSharing() async {
//     var foregroundServiceFuture = _enableScreenSharing
//         ? startBackgroundExecution()
//         : stopBackgroundExecution();
//
//     var hasPermissions = await hasBackgroundExecutionPermissions();
//
//     if (!hasPermissions) {
//       await initForegroundService();
//     }
//
//     foregroundServiceFuture.then((_) {
//       _callSession.enableScreenSharing(_enableScreenSharing).then((voidResult) {
//         setState(() {
//           _enableScreenSharing = !_enableScreenSharing;
//         });
//       });
//     });
//   }
//
//   bool _isVideoEnabled() {
//     return _isVideoCall() && _isCameraEnabled;
//   }
//
//   bool _isVideoCall() {
//     return CallType.VIDEO_CALL == _callSession.callType;
//   }
//
//   _switchSpeaker() {
//     setState(() {
//       _isSpeakerEnabled = !_isSpeakerEnabled;
//       _callSession.enableSpeakerphone(_isSpeakerEnabled);
//     });
//   }
//
//   @override
//   void onConnectedToUser(P2PSession session, int userId) {}
//
//   @override
//   void onConnectionClosedForUser(P2PSession session, int userId) {
//     _removeMediaStream(session, userId);
//   }
//
//   @override
//   void onDisconnectedFromUser(P2PSession session, int userId) {}
//
//   @override
//   void onConnectingToUser(P2PSession session, int userId) {
//     // TODO: implement onConnectingToUser
//   }
//
//   @override
//   void onConnectionFailedWithUser(P2PSession session, int userId) {
//     // TODO: implement onConnectionFailedWithUser
//   }
// }
