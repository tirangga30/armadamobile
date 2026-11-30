import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:socket_io_client/socket_io_client.dart' as socket_io;
import '../config/app_config.dart';
import '../storage/secure_storage_service.dart';
import '../../data/models/realtime_envelope.dart';
import '../../data/models/chat_model.dart';

class SocketRealtimeService {
  final SecureStorageService _storageService;
  socket_io.Socket? _socket;
  bool _isConnected = false;
  final Set<String> _activeRooms = {};

  final _locationController = StreamController<RealtimeLocationPayload>.broadcast();
  final _deliveryStatusController = StreamController<RealtimeDeliveryStatusPayload>.broadcast();
  final _emergencyController = StreamController<RealtimeEmergencyPayload>.broadcast();
  final _chatMessageController = StreamController<ChatMessageModel>.broadcast();
  final _chatMessageAckController = StreamController<Map<String, dynamic>>.broadcast();
  final _roomErrorController = StreamController<Map<String, dynamic>>.broadcast();

  SocketRealtimeService({required SecureStorageService storageService})
      : _storageService = storageService;

  bool get isConnected => _isConnected;
  Stream<RealtimeLocationPayload> get locationStream => _locationController.stream;
  Stream<RealtimeDeliveryStatusPayload> get deliveryStatusStream => _deliveryStatusController.stream;
  Stream<RealtimeEmergencyPayload> get emergencyStream => _emergencyController.stream;
  Stream<ChatMessageModel> get chatMessageStream => _chatMessageController.stream;
  Stream<Map<String, dynamic>> get chatMessageAckStream => _chatMessageAckController.stream;
  Stream<Map<String, dynamic>> get roomErrorStream => _roomErrorController.stream;

  /// Connect to backend Socket.IO Gateway on namespace /v1/realtime
  Future<void> connect({String? customToken}) async {
    final token = customToken ?? await _storageService.getAccessToken();
    if (token == null || token.isEmpty) {
      debugPrint('SocketRealtimeService: No token available for handshake.');
      return;
    }

    if (_socket != null && _socket!.connected) {
      return;
    }

    _socket?.dispose();

    final wsUrl = '${AppConfig.wsBaseUrl}/v1/realtime';
    debugPrint('Connecting to Socket.IO: $wsUrl');

    _socket = socket_io.io(
      wsUrl,
      socket_io.OptionBuilder()
          .setTransports(['websocket'])
          .disableAutoConnect()
          .enableReconnection()
          .setReconnectionDelay(2000)
          .setReconnectionAttempts(10)
          .setAuth({'token': 'Bearer $token'})
          .build(),
    );

    _socket!.onConnect((_) {
      _isConnected = true;
      debugPrint('🌐 Socket.IO Gateway connected: ${_socket?.id}');

      // Review Focus #4: Re-subscribe to all active rooms on reconnect
      for (final room in _activeRooms) {
        _socket?.emit('join_room', {'room': room});
      }
    });

    _socket!.onDisconnect((data) {
      _isConnected = false;
      debugPrint('🔌 Socket.IO Gateway disconnected: $data');
    });

    _socket!.onConnectError((err) {
      _isConnected = false;
      debugPrint('⚠️ Socket.IO connection error: $err');
    });

    // Heartbeat custom ping-pong response to prevent STALE_HEARTBEAT_TIMEOUT
    _socket!.on('ping', (data) {
      if (data is Map) {
        final pongData = Map<String, dynamic>.from(data);
        pongData['clientTime'] = DateTime.now().millisecondsSinceEpoch;
        if (data['serverTime'] != null) {
          pongData['pingServerTime'] = data['serverTime'];
        }
        _socket?.emit('pong', pongData);
      } else {
        _socket?.emit('pong', data);
      }
    });

    // Event 1: Telemetry location update
    _socket!.on('driver.location.updated', (data) {
      try {
        if (data is Map<String, dynamic>) {
          final payloadData = data['payload'] is Map<String, dynamic> ? data['payload'] : data;
          final payload = RealtimeLocationPayload.fromJson(payloadData as Map<String, dynamic>);
          _locationController.add(payload);
        }
      } catch (e) {
        debugPrint('Error parsing driver.location.updated: $e');
      }
    });

    // Event 2: Delivery status changed
    _socket!.on('delivery.status_changed', (data) {
      try {
        if (data is Map<String, dynamic>) {
          final payloadData = data['payload'] is Map<String, dynamic> ? data['payload'] : data;
          final payload = RealtimeDeliveryStatusPayload.fromJson(payloadData as Map<String, dynamic>);
          _deliveryStatusController.add(payload);
        }
      } catch (e) {
        debugPrint('Error parsing delivery.status_changed: $e');
      }
    });

    // Event 3: SOS Emergency triggered
    _socket!.on('emergency.triggered', (data) {
      try {
        if (data is Map<String, dynamic>) {
          final payloadData = data['payload'] is Map<String, dynamic> ? data['payload'] : data;
          final payload = RealtimeEmergencyPayload.fromJson(payloadData as Map<String, dynamic>);
          _emergencyController.add(payload);
        }
      } catch (e) {
        debugPrint('Error parsing emergency.triggered: $e');
      }
    });

    // Event 4: Relayed chat message
    _socket!.on('chat.message.relayed', (data) {
      try {
        if (data is Map<String, dynamic>) {
          final payloadData = data['payload'] is Map<String, dynamic> ? data['payload'] : data;
          final msg = ChatMessageModel.fromJson(payloadData as Map<String, dynamic>);
          _chatMessageController.add(msg);
        }
      } catch (e) {
        debugPrint('Error parsing chat.message.relayed: $e');
      }
    });

    // Event 4b: Chat message ACK
    _socket!.on('chat.message.ack', (data) {
      try {
        if (data is Map<String, dynamic>) {
          final payloadData = data['payload'] is Map<String, dynamic> ? data['payload'] : data;
          _chatMessageAckController.add(payloadData as Map<String, dynamic>);
        }
      } catch (e) {
        debugPrint('Error parsing chat.message.ack: $e');
      }
    });

    // Room error event
    _socket!.on('room_error', (data) {
      try {
        final payload = data is Map<String, dynamic>
            ? data
            : Map<String, dynamic>.from(data as Map);
        debugPrint('room_error - room: ${payload['room']}, message: ${payload['message']}');
        _roomErrorController.add(payload);
      } catch (e) {
        debugPrint('Error handling room_error: $e');
      }
    });

    _socket!.connect();
  }

  /// Subscribe to a specific real-time room (e.g. 'fleet:monitoring', 'delivery:`<id>`')
  void joinRoom(String room) {
    _activeRooms.add(room);
    if (_isConnected && _socket != null) {
      _socket!.emit('join_room', {'room': room});
      debugPrint('Joined room: $room');
    }
  }

  /// Unsubscribe from a room
  void leaveRoom(String room) {
    _activeRooms.remove(room);
    if (_isConnected && _socket != null) {
      _socket!.emit('leave_room', {'room': room});
      debugPrint('Left room: $room');
    }
  }

  /* -------------------------------------------------------------------------- */
  /*                             CHAT MESSAGING                                 */
  /* -------------------------------------------------------------------------- */

  void sendChatMessageWs({
    required String conversationId,
    required SendMessageDto dto,
  }) {
    final payload = <String, dynamic>{
      'conversationId': conversationId,
      'recipientDeviceId': dto.recipientDeviceId,
      'protocolVersion': dto.protocolVersion,
      'ciphertextBlob': dto.ciphertextBlob,
      'headerJson': dto.headerJson,
    };
    if (dto.idempotencyKey != null) {
      payload['idempotencyKey'] = dto.idempotencyKey;
    }
    _socket?.emit('chat.message.send', payload);
  }

  void disconnect() {
    _socket?.disconnect();
    _socket?.dispose();
    _socket = null;
    _isConnected = false;
  }

  void dispose() {
    disconnect();
    _locationController.close();
    _deliveryStatusController.close();
    _emergencyController.close();
    _chatMessageController.close();
    _chatMessageAckController.close();
    _roomErrorController.close();
  }
}
