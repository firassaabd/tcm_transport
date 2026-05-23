// ignore_for_file: avoid_print

import 'dart:async';

import 'package:cookie_jar/cookie_jar.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;
import 'package:tcm_transport/core/network/dio_client.dart';

class TrackingService {
  io.Socket? _socket;
  Timer? _locationTimer;
  Timer? _heartbeatTimer;
  StreamSubscription<Position>? _positionSub;
  Position? _lastPosition;
  TrackingService(this._cookieJar);

  final PersistCookieJar _cookieJar;

  final _onlineController = StreamController<bool>.broadcast();
  Stream<bool> get onlineStream => _onlineController.stream;

  bool _isOnline = false;
  bool get isOnline => _isOnline;

  // ── Public API ────────────────────────────────────────────────────────────

  void goOnline() async {
    if (_socket != null) return;

    final baseUrl = dotenv.env['API_BASE_URL'] ?? '';

    // 🔥 DEBUG COOKIES
    final cookies = await _cookieJar.loadForRequest(Uri.parse(baseUrl));
    String? jwt;

    for (var c in cookies) {
      if (c.name == 'accessToken') {
        jwt = c.value;
      }
    }

    if (jwt == null || jwt.isEmpty) {
      print('❌ No JWT found in cookies');
      return;
    }

    print('🔐 USING JWT: $jwt');

    _socket = io.io(
      '$baseUrl/carrier-tracking',
      io.OptionBuilder()
          .setTransports(['websocket'])
          .disableAutoConnect()
          .setAuth({'token': jwt})
          .build(),
    );

    _socket!.onConnect((_) {
      print('✅ SOCKET CONNECTED');
      _isOnline = true;
      _onlineController.add(true);
      startTracking();
    });

    _socket!.onDisconnect((reason) {
      print('❌ SOCKET DISCONNECTED: $reason');
      _isOnline = false;
      _onlineController.add(false);
      stopTracking();
    });

    _socket!.onConnectError((err) {
      print('🚨 CONNECT ERROR: $err');
      _isOnline = false;
      _onlineController.add(false);
    });

    _socket!.on('carrier-tracking.presence-update', (_) {});
    _socket!.on('carrier-tracking.location-update', (_) {});

    _socket!.connect();
  }

  void goOffline() {
    stopTracking();
    _socket?.disconnect();
    _socket?.dispose();
    _socket = null;
    _isOnline = false;
    _onlineController.add(false);
  }

  // ── Internal tracking ─────────────────────────────────────────────────────

  Future<void> startTracking() async {
    final hasPermission = await _ensureLocationPermission();
    if (!hasPermission) {
      print('❌ Location permission denied');
      return;
    }

    const settings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 15,
    );
    _positionSub = Geolocator.getPositionStream(
      locationSettings: settings,
    ).listen((pos) => _lastPosition = pos);

    _locationTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      final pos = _lastPosition;
      if (pos == null) return;
      print('📍 Sending location: ${pos.latitude}, ${pos.longitude}');
      _socket?.emit('carrier-tracking.location-update', {
        'lat': pos.latitude,
        'lng': pos.longitude,
      });
    });

    _heartbeatTimer = Timer.periodic(const Duration(seconds: 25), (_) {
      print('💓 Sending heartbeat');
      _socket?.emit('carrier-tracking.heartbeat');
    });
  }

  void stopTracking() {
    _locationTimer?.cancel();
    _locationTimer = null;
    _heartbeatTimer?.cancel();
    _heartbeatTimer = null;
    _positionSub?.cancel();
    _positionSub = null;
    _lastPosition = null;
  }

  // ── Location permission ───────────────────────────────────────────────────

  Future<bool> _ensureLocationPermission() async {
    if (!await Geolocator.isLocationServiceEnabled()) return false;

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    return permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse;
  }

  // ── Cleanup ───────────────────────────────────────────────────────────────

  void dispose() {
    goOffline();
    _onlineController.close();
  }
}

final trackingServiceProvider = Provider<TrackingService>((ref) {
  final cookieJar = ref.read(cookieJarProvider);
  final service = TrackingService(cookieJar);
  ref.onDispose(service.dispose);
  return service;
});
