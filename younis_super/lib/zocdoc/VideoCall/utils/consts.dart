import 'package:fuodz/constants/keys.dart';
final String PARAM_SESSION_ID = 'session_id';
final String PARAM_CALL_TYPE = 'call_type';
final String PARAM_CALLER_ID = 'caller_id';
final String PARAM_CALLER_NAME = 'caller_name';
final String PARAM_CALL_OPPONENTS = 'call_opponents';
final String PARAM_IOS_VOIP = 'ios_voip';
final String PARAM_SIGNAL_TYPE = 'signal_type';

final String SIGNAL_TYPE_START_CALL = "startCall";
final String SIGNAL_TYPE_END_CALL = "endCall";
final String SIGNAL_TYPE_REJECT_CALL = "rejectCall";

// Fill in the app ID obtained from the Agora console
const appId = agoraAppId;
// Fill in the temporary token generated from Agora Console
const token = agoraToken;
// Fill in the channel name you used to generate the token
const channel = "voicecall";
//007eJxTYNjSWN/9u2l+/8usydZ1xwPtfgo4nOf6prr3e6lcL+fT6isKDEkWqaYGhslJSUkmliaJlmmWBmmWyebJhonGJpYWpmZp23smpzcEMjJcO2jLysgAgSA+G0NJanFJagoDAwA+fiK6
