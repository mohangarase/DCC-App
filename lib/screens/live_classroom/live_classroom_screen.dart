import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/state_views.dart';
import '../../models/live_session_model.dart';
import '../../providers/app_providers.dart';
import '../../services/dcc_api_service.dart';

class LiveClassroomScreen extends ConsumerStatefulWidget {
  const LiveClassroomScreen({super.key});

  @override
  ConsumerState<LiveClassroomScreen> createState() => _LiveClassroomScreenState();
}

class _LiveClassroomScreenState extends ConsumerState<LiveClassroomScreen> {
  final RTCVideoRenderer _cameraRenderer = RTCVideoRenderer();
  final RTCVideoRenderer _screenRenderer = RTCVideoRenderer();

  RTCPeerConnection? _pc;
  Timer? _pollTimer;
  final List<RTCIceCandidate> _iceQueue = [];
  final Map<String, MediaStream> _streamsMap = {};

  LiveSessionModel? _joinedSession;
  String _peerId = '';
  String _cameraStreamId = '';
  String _screenStreamId = '';
  bool _webcamEnabled = true;
  bool _screenShareEnabled = false;
  bool _hasCameraVideo = false;
  bool _hasScreenVideo = false;
  bool _soundMuted = false;
  bool _joining = false;
  String _connectionLabel = 'Idle';
  late final DccApiService _apiService;

  @override
  void initState() {
    super.initState();
    _apiService = ref.read(apiServiceProvider);
    _initRenderers();
  }

  Future<void> _initRenderers() async {
    await _cameraRenderer.initialize();
    await _screenRenderer.initialize();
  }

  @override
  void dispose() {
    _cleanupConnection(notifyServer: true);
    _cameraRenderer.dispose();
    _screenRenderer.dispose();
    super.dispose();
  }

  void _syncRenderedStreams() {
    MediaStream? camStream;
    MediaStream? scrStream;

    if (_screenStreamId.isNotEmpty && _streamsMap.containsKey(_screenStreamId)) {
      scrStream = _streamsMap[_screenStreamId];
    }
    if (_cameraStreamId.isNotEmpty && _streamsMap.containsKey(_cameraStreamId)) {
      camStream = _streamsMap[_cameraStreamId];
    }

    if (camStream == null && _streamsMap.isNotEmpty) {
      for (final s in _streamsMap.values) {
        if (s != scrStream) {
          camStream = s;
          break;
        }
      }
    }
    if (scrStream == null && _screenShareEnabled && _streamsMap.length > 1) {
      for (final s in _streamsMap.values) {
        if (s != camStream) {
          scrStream = s;
          break;
        }
      }
    }

    _cameraRenderer.srcObject = camStream;
    _screenRenderer.srcObject = scrStream;

    if (camStream != null) {
      for (final track in camStream.getAudioTracks()) {
        track.enabled = !_soundMuted;
      }
    }

    if (mounted) {
      setState(() {
        _hasCameraVideo = camStream != null && camStream.getVideoTracks().isNotEmpty;
        _hasScreenVideo = scrStream != null && scrStream.getVideoTracks().isNotEmpty;
      });
    }
  }

  Future<void> _cleanupConnection({bool notifyServer = false}) async {
    _pollTimer?.cancel();
    _pollTimer = null;

    final currentSession = _joinedSession;
    final currentPeer = _peerId;

    if (_pc != null) {
      await _pc!.close();
      _pc = null;
    }

    _iceQueue.clear();
    _streamsMap.clear();
    _cameraRenderer.srcObject = null;
    _screenRenderer.srcObject = null;

    if (notifyServer && currentSession != null && currentPeer.isNotEmpty) {
      try {
        await _apiService.leaveLiveSession(currentSession.id, peerId: currentPeer);
      } catch (_) {}
    }

    if (mounted) {
      setState(() {
        _joinedSession = null;
        _peerId = '';
        _hasCameraVideo = false;
        _hasScreenVideo = false;
        _connectionLabel = 'Idle';
      });
    }
  }

  Future<void> _joinSession(LiveSessionModel session) async {
    setState(() => _joining = true);
    try {
      final res = await ref.read(apiServiceProvider).joinLiveSession(session.id);
      _peerId = res.peerId;
      _cameraStreamId = res.session.cameraStreamId;
      _screenStreamId = res.session.screenStreamId;
      _webcamEnabled = res.session.webcamEnabled;
      _screenShareEnabled = res.session.screenShareEnabled;

      final pc = await createPeerConnection({'iceServers': res.iceServers});
      _pc = pc;

      pc.onTrack = (RTCTrackEvent event) {
        if (event.streams.isNotEmpty) {
          final stream = event.streams.first;
          _streamsMap[stream.id] = stream;
          _syncRenderedStreams();
        }
      };

      pc.onIceCandidate = (RTCIceCandidate candidate) {
        if (candidate.candidate != null) {
          ref.read(apiServiceProvider).sendLiveSignal(
            sessionId: session.id,
            fromPeerId: _peerId,
            toPeerId: 'admin',
            type: 'ice-candidate',
            payload: {
              'candidate': {
                'candidate': candidate.candidate,
                'sdpMid': candidate.sdpMid,
                'sdpMLineIndex': candidate.sdpMLineIndex,
              },
            },
          ).catchError((_) {});
        }
      };

      pc.onConnectionState = (RTCPeerConnectionState state) {
        if (mounted) {
          setState(() {
            _connectionLabel = state.name;
          });
        }
      };

      setState(() {
        _joinedSession = res.session;
        _connectionLabel = 'Connecting...';
      });

      _pollTimer = Timer.periodic(const Duration(milliseconds: 1500), (_) {
        _pollSignals(session.id);
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
      await _cleanupConnection();
    } finally {
      if (mounted) setState(() => _joining = false);
    }
  }

  Future<void> _pollSignals(String sessionId) async {
    if (_joinedSession == null || _peerId.isEmpty) return;
    try {
      final res = await ref.read(apiServiceProvider).pollLiveSignals(
            sessionId: sessionId,
            peerId: _peerId,
          );

      if (res['sessionStatus'] == 'ended') {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Instructor ended the live session')),
          );
        }
        await _cleanupConnection();
        ref.invalidate(activeLiveSessionsProvider);
        return;
      }

      final meta = res['streamMeta'] as Map<String, dynamic>?;
      if (meta != null) {
        _cameraStreamId = (meta['cameraStreamId'] ?? '').toString();
        _screenStreamId = (meta['screenStreamId'] ?? '').toString();
      }
      if (mounted) {
        setState(() {
          _webcamEnabled = res['webcamEnabled'] as bool? ?? _webcamEnabled;
          _screenShareEnabled = res['screenShareEnabled'] as bool? ?? _screenShareEnabled;
        });
      }

      final signals = (res['signals'] as List? ?? []).whereType<Map<String, dynamic>>();
      for (final sig in signals) {
        final type = (sig['type'] ?? '').toString();
        final payload = sig['payload'] as Map<String, dynamic>? ?? {};

        if (type == 'offer') {
          final offerMeta = payload['streamMeta'] as Map<String, dynamic>?;
          if (offerMeta != null) {
            _cameraStreamId = (offerMeta['cameraStreamId'] ?? '').toString();
            _screenStreamId = (offerMeta['screenStreamId'] ?? '').toString();
          }
          final sdpMap = payload['sdp'] as Map<String, dynamic>?;
          if (sdpMap != null && _pc != null) {
            await _pc!.setRemoteDescription(
              RTCSessionDescription(sdpMap['sdp']?.toString(), sdpMap['type']?.toString()),
            );
            while (_iceQueue.isNotEmpty) {
              await _pc!.addCandidate(_iceQueue.removeAt(0));
            }
            final answer = await _pc!.createAnswer();
            await _pc!.setLocalDescription(answer);
            await ref.read(apiServiceProvider).sendLiveSignal(
                  sessionId: sessionId,
                  fromPeerId: _peerId,
                  toPeerId: 'admin',
                  type: 'answer',
                  payload: {
                    'sdp': {'sdp': answer.sdp, 'type': answer.type},
                  },
                );
            _syncRenderedStreams();
          }
        } else if (type == 'ice-candidate') {
          final candMap = payload['candidate'] as Map<String, dynamic>?;
          if (candMap != null && _pc != null) {
            final cand = RTCIceCandidate(
              candMap['candidate']?.toString(),
              candMap['sdpMid']?.toString(),
              (candMap['sdpMLineIndex'] as num?)?.toInt(),
            );
            final remote = await _pc!.getRemoteDescription();
            if (remote != null) {
              await _pc!.addCandidate(cand);
            } else {
              _iceQueue.add(cand);
            }
          }
        }
      }
      _syncRenderedStreams();
    } catch (_) {}
  }

  void _toggleSoundMute() {
    setState(() => _soundMuted = !_soundMuted);
    _syncRenderedStreams();
  }

  @override
  Widget build(BuildContext context) {
    final sessionsAsync = ref.watch(activeLiveSessionsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Live Classroom'),
        actions: [
          if (_joinedSession == null)
            IconButton(
              onPressed: () => ref.invalidate(activeLiveSessionsProvider),
              icon: const Icon(Icons.refresh_rounded),
            ),
        ],
      ),
      body: _joinedSession != null
          ? ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  color: const Color(0xFF0F172A),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.red.shade600,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Text(
                                'LIVE',
                                style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _connectionLabel,
                              style: const TextStyle(color: Colors.white70, fontSize: 12),
                            ),
                            const Spacer(),
                            IconButton(
                              onPressed: _toggleSoundMute,
                              icon: Icon(
                                _soundMuted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                                color: Colors.white,
                              ),
                              tooltip: _soundMuted ? 'Unmute Sound' : 'Mute Sound',
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _joinedSession!.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Instructor: ${_joinedSession!.hostName} • View-only mode',
                          style: const TextStyle(color: Colors.white60, fontSize: 12),
                        ),
                        const SizedBox(height: 14),
                        if (_screenShareEnabled || _hasScreenVideo) ...[
                          AspectRatio(
                            aspectRatio: 16 / 9,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: _hasScreenVideo
                                  ? RTCVideoView(_screenRenderer)
                                  : const ColoredBox(
                                      color: Colors.black,
                                      child: Center(
                                        child: Text('Loading PC Screen...',
                                            style: TextStyle(color: Colors.white70)),
                                      ),
                                    ),
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                        AspectRatio(
                          aspectRatio: 16 / 9,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: _webcamEnabled && _hasCameraVideo
                                ? RTCVideoView(_cameraRenderer, objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover)
                                : ColoredBox(
                                    color: Colors.black,
                                    child: Center(
                                      child: Text(
                                        _webcamEnabled
                                            ? 'Connecting to Instructor Camera...'
                                            : 'Instructor turned off camera',
                                        style: const TextStyle(color: Colors.white70),
                                      ),
                                    ),
                                  ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade600),
                            onPressed: () => _cleanupConnection(notifyServer: true),
                            icon: const Icon(Icons.logout_rounded),
                            label: const Text('Leave Live Class'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            )
          : sessionsAsync.when(
              loading: () => const LoadingView(message: 'Checking for live classes...'),
              error: (e, _) => ErrorView(
                message: e.toString(),
                onRetry: () => ref.invalidate(activeLiveSessionsProvider),
              ),
              data: (sessions) {
                if (sessions.isEmpty) {
                  return const EmptyView(
                    icon: Icons.videocam_off_outlined,
                    title: 'No live classes running right now',
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: sessions.length,
                  itemBuilder: (_, idx) {
                    final s = sessions[idx];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: AppColors.error.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: const Text(
                                    'LIVE NOW',
                                    style: TextStyle(
                                      color: AppColors.error,
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                Text('${s.connectedCount} watching',
                                    style: Theme.of(context).textTheme.bodySmall),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              s.title,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            Text('Instructor: ${s.hostName}',
                                style: Theme.of(context).textTheme.bodySmall),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: _joining ? null : () => _joinSession(s),
                                icon: const Icon(Icons.videocam_rounded),
                                label: Text(_joining ? 'Joining...' : 'Join Live Class'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}
