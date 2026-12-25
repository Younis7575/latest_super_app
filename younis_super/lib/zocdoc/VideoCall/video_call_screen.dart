import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/zocdoc/VideoCall/utils/consts.dart';
import 'package:permission_handler/permission_handler.dart';
// import 'constants.dart';

class AgoraVideoCallScreen extends StatefulWidget {
  const AgoraVideoCallScreen({super.key});

  @override
  State<AgoraVideoCallScreen> createState() => _AgoraVideoCallScreenState();
}

class _AgoraVideoCallScreenState extends State<AgoraVideoCallScreen> {
  late RtcEngine _engine;
  int? _remoteUid;
  bool localUserJoined = false;
  bool isVideoCall = false; // Determines if the call is video
  bool isAudioCall = false; // Determines if the call is audio
  bool isVideoEnabled = false; // Video state
  bool isAudioMuted = false; // Audio state
  bool isRemoteAudioMuted = false; // Remote audio state
  String focusedVideo = "local";

  @override
  void initState() {
    super.initState();
    initAgora();
  }

  @override
  void dispose() {
    _dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!isVideoCall && !isAudioCall) {
      return Scaffold(
        body: Center(
          child: const Text(
            'Choose call type',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ),
        floatingActionButton: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FloatingActionButton(
              onPressed: _startAudioCall,
              child: const Icon(Icons.phone),
            ),
            const SizedBox(width: 20),
            FloatingActionButton(
              onPressed: _startVideoCall,
              child: const Icon(Icons.videocam),
            ),
          ],
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      );
    }

    return Scaffold(
      body: Stack(
        children: [
          if (isVideoCall) ...[
            // Remote video (fullscreen or small view)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              bottom: 0,
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    focusedVideo = "remote";
                  });
                },
                child: focusedVideo == "remote" ? _fullscreenRemoteVideo() : _smallRemoteVideo(),
              ),
            ),
            // Local video (small view)
            Positioned(
              top: 40,
              left: 40,
              child: Container(
                height: 200,
                width: 200,
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      focusedVideo = "local";
                    });
                  },
                  child: focusedVideo == "local" ? _fullscreenLocalVideo() : _smallLocalVideo(),
                ),
              ),
            ),
          ] else ...[
            // Placeholder for audio-only call
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.person, size: 100, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text(
                    'Remote User', // Replace with actual user name if available
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ],
          // Floating Action Buttons
          Positioned(
            bottom: 20,
            left: 20,
            right: 20,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                if (isVideoCall)
                  FloatingActionButton(
                    onPressed: _toggleVideo,
                    child: Icon(isVideoEnabled ? Icons.videocam : Icons.videocam_off),
                  ),
                FloatingActionButton(
                  onPressed: _toggleAudio,
                  child: Icon(isAudioMuted ? Icons.mic_off : Icons.mic),
                ),
                FloatingActionButton(
                  onPressed: _toggleRemoteAudio,
                  child: Icon(isRemoteAudioMuted ? Icons.volume_off : Icons.volume_up),
                ),
                if (isVideoCall)
                  FloatingActionButton(
                    onPressed: _flipCamera,
                    child: const Icon(Icons.flip_camera_android),
                  ),
                FloatingActionButton(
                  onPressed: _endCall,
                  backgroundColor: Colors.red,
                  child: const Icon(Icons.call_end),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> initAgora() async {
    await [Permission.microphone, Permission.camera].request();

    _engine = await createAgoraRtcEngine();
    await _engine.initialize(const RtcEngineContext(
      appId: appId,
      channelProfile: ChannelProfileType.channelProfileCommunication,
    ));

    _engine.registerEventHandler(
      RtcEngineEventHandler(
        onJoinChannelSuccess: (RtcConnection connection, int elapsed) {
          setState(() {
            localUserJoined = true;
          });
          print("Local user joined the channel.");
        },
        onUserJoined: (RtcConnection connection, int remoteUid, int elapsed) {
          setState(() {
            _remoteUid = remoteUid;
          });
          print("Remote user joined: $remoteUid");
        },
        onUserOffline: (RtcConnection connection, int remoteUid, UserOfflineReasonType reason) {
          setState(() {
            _remoteUid = null;
          });
          print("Remote user offline: $remoteUid");
        },
      ),
    );
  }

  Future<void> _startAudioCall() async {
    // Check for microphone permission
    PermissionStatus microphoneStatus = await Permission.microphone.status;
    if (!microphoneStatus.isGranted) {
      // Request the microphone permission if not granted
      await Permission.microphone.request();
      return;
    }

    setState(() {
      isAudioCall = true;
      isVideoCall = false;
    });

    await _engine.disableVideo();
    await _engine.joinChannel(
      token: token,
      channelId: channel,
      options: const ChannelMediaOptions(
        autoSubscribeVideo: false,
        autoSubscribeAudio: true,
        publishCameraTrack: false,
        publishMicrophoneTrack: true,
      ),
      uid: 0,
    );
  }

  Future<void> _startVideoCall() async {
    setState(() {
      isVideoCall = true;
      isAudioCall = false;
    });
    await _engine.enableVideo();
    await _engine.joinChannel(
      token: token,
      channelId: channel,
      options: const ChannelMediaOptions(
        autoSubscribeVideo: true,
        autoSubscribeAudio: true,
        publishCameraTrack: true,
        publishMicrophoneTrack: true,
      ),
      uid: 0,
    );
  }

  Future<void> _toggleVideo() async {
    setState(() {
      isVideoEnabled = !isVideoEnabled;
    });
    if (isVideoEnabled) {
      await _engine.enableVideo();
    } else {
      await _engine.disableVideo();
    }
  }

  Future<void> _toggleAudio() async {
    setState(() {
      isAudioMuted = !isAudioMuted;
    });
    await _engine.muteLocalAudioStream(isAudioMuted);
    print(isAudioMuted ? "Audio Muted" : "Audio Unmuted");
  }

  Future<void> _toggleRemoteAudio() async {
    if (_remoteUid != null) {
      setState(() {
        isRemoteAudioMuted = !isRemoteAudioMuted;
      });
      await _engine.muteRemoteAudioStream(uid: _remoteUid!, mute: isRemoteAudioMuted);
      print(isRemoteAudioMuted ? "Remote Audio Muted" : "Remote Audio Unmuted");
    }
  }

  Future<void> _flipCamera() async {
    await _engine.switchCamera();
  }

  Future<void> _endCall() async {
    setState(() {
      isVideoCall = false;
      isAudioCall = false;
      localUserJoined = false;
      _remoteUid = null;
    });
    await _dispose();
  }

  Future<void> _dispose() async {
    await _engine.leaveChannel();
    await _engine.release();
    // After ending the call, reinitialize the engine
    _engine = await createAgoraRtcEngine();
    await _engine.initialize(const RtcEngineContext(
      appId: appId,
      channelProfile: ChannelProfileType.channelProfileCommunication,
    ));
  }

  Widget _fullscreenLocalVideo() => localUserJoined
      ? AgoraVideoView(controller: VideoViewController(rtcEngine: _engine, canvas: const VideoCanvas(uid: 0)))
      : const Center(child: CircularProgressIndicator());

  Widget _smallLocalVideo() => Container(
    width: 120,  // Fixed width
    height: 180, // Fixed height
    child: _fullscreenLocalVideo(),
  );

  Widget _fullscreenRemoteVideo() => _remoteUid != null
      ? AgoraVideoView(
    controller: VideoViewController.remote(
      rtcEngine: _engine,
      canvas: VideoCanvas(uid: _remoteUid),
      connection: RtcConnection(channelId: channel),
    ),
  )
      : const Center(child: Text('Waiting for the remote user to join...', style: TextStyle(fontSize: 16)));

  Widget _smallRemoteVideo() => _remoteUid != null
      ? Container(
    width: 120,  // Fixed width
    height: 180, // Fixed height
    child: _fullscreenRemoteVideo(),
  )
      : const SizedBox.shrink();
}
