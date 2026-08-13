import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:permission_handler/permission_handler.dart';
import '../config/env.dart';

/// Agora voice calling service for in-app calls
class AgoraService {
  static final AgoraService _instance = AgoraService._internal();
  factory AgoraService() => _instance;
  AgoraService._internal();
  
  RtcEngine? _engine;
  bool _isInitialized = false;
  bool _isInCall = false;
  String? _currentChannel;
  
  /// Initialize Agora engine
  Future<void> initialize() async {
    if (_isInitialized) return;
    
    try {
      // Request permissions
      await [
        Permission.microphone,
        Permission.camera,
      ].request();
      
      _engine = createAgoraRtcEngine();
      
      await _engine!.initialize(const RtcEngineContext(
        appId: EnvConfig.agoraAppId,
        channelProfile: ChannelProfileType.channelProfileCommunication,
      ));
      
      // Set up event handlers
      _engine!.registerEventHandler(
        RtcEngineEventHandler(
          onError: (code) {
            print('Agora error: $code');
          },
          onJoinChannelSuccess: (connection, elapsed) {
            print('Joined channel: ${connection.channelId}');
            _isInCall = true;
            _currentChannel = connection.channelId;
          },
          onLeaveChannel: (connection, stats) {
            print('Left channel: ${connection.channelId}');
            _isInCall = false;
            _currentChannel = null;
          },
          onUserJoined: (connection, remoteUid, elapsed) {
            print('User joined: $remoteUid');
          },
          onUserLeft: (connection, remoteUid, reason) {
            print('User left: $remoteUid');
          },
        ),
      );
      
      _isInitialized = true;
    } catch (e) {
      throw Exception('Failed to initialize Agora: $e');
    }
  }
  
  /// Join a call channel
  Future<void> joinChannel({
    required String channelName,
    required int uid,
    String? token,
  }) async {
    if (!_isInitialized) await initialize();
    
    try {
      await _engine!.enableAudio();
      await _engine!.startPreview();
      
      await _engine!.joinChannel(
        token: token ?? '',
        channelId: channelName,
        uid: uid,
        options: const ChannelMediaOptions(
          channelProfile: ChannelProfileType.channelProfileCommunication,
          clientRoleType: ClientRoleType.clientRoleBroadcaster,
        ),
      );
    } catch (e) {
      throw Exception('Failed to join channel: $e');
    }
  }
  
  /// Leave current call
  Future<void> leaveChannel() async {
    if (!_isInCall) return;
    
    try {
      await _engine?.stopPreview();
      await _engine?.leaveChannel();
    } catch (e) {
      throw Exception('Failed to leave channel: $e');
    }
  }
  
  /// Mute/unmute local audio
  Future<void> muteLocalAudio(bool muted) async {
    await _engine?.muteLocalAudioStream(muted);
  }
  
  /// Enable/disable camera
  Future<void> enableCamera(bool enabled) async {
    if (enabled) {
      await _engine?.startPreview();
    } else {
      await _engine?.stopPreview();
    }
  }
  
  /// Switch between front and back camera
  Future<void> switchCamera() async {
    await _engine?.switchCamera();
  }
  
  /// Get current call state
  bool get isInCall => _isInCall;
  String? get currentChannel => _currentChannel;
  
  /// Get RtcEngine instance (for advanced usage)
  RtcEngine? get engine => _engine;
  
  /// Release resources
  Future<void> dispose() async {
    await _engine?.unregisterEventHandler();
    await _engine?.release();
    _engine = null;
    _isInitialized = false;
    _isInCall = false;
    _currentChannel = null;
  }
}
