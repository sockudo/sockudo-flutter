import 'filter.dart';

typedef EventCallback = void Function(dynamic data, EventMetadata? metadata);
typedef GlobalEventCallback = void Function(String eventName, dynamic data);

enum SockudoTransport { ws, wss }

enum SockudoWireFormat {
  json,
  messagepack,
  protobuf;

  bool get isBinary => this != SockudoWireFormat.json;

  String get queryValue => switch (this) {
    SockudoWireFormat.json => 'json',
    SockudoWireFormat.messagepack => 'messagepack',
    SockudoWireFormat.protobuf => 'protobuf',
  };
}

enum ConnectionState {
  initialized,
  connecting,
  connected,
  disconnected,
  unavailable,
  failed,
}

enum DeltaAlgorithm { fossil, xdelta3 }

class EventMetadata {
  const EventMetadata({this.userId});

  final String? userId;
}

sealed class AuthValue {
  const AuthValue();

  String get stringValue;
}

class AuthString extends AuthValue {
  const AuthString(this.value);

  final String value;

  @override
  String get stringValue => value;
}

class AuthInt extends AuthValue {
  const AuthInt(this.value);

  final int value;

  @override
  String get stringValue => value.toString();
}

class AuthDouble extends AuthValue {
  const AuthDouble(this.value);

  final double value;

  @override
  String get stringValue => value.toString();
}

class AuthBool extends AuthValue {
  const AuthBool(this.value);

  final bool value;

  @override
  String get stringValue => value ? 'true' : 'false';
}

class ChannelDeltaSettings {
  const ChannelDeltaSettings({this.enabled, this.algorithm});

  final bool? enabled;
  final DeltaAlgorithm? algorithm;

  Object toSubscriptionValue() {
    if (enabled == null && algorithm != null) {
      return algorithm!.name;
    }
    if (enabled == false && algorithm == null) {
      return false;
    }
    if (enabled == true && algorithm == null) {
      return true;
    }
    return <String, Object>{
      ...?enabled == null ? null : <String, Object>{'enabled': enabled!},
      ...?algorithm == null
          ? null
          : <String, Object>{'algorithm': algorithm!.name},
    };
  }
}

class MessageExtras {
  const MessageExtras({
    this.headers,
    this.ephemeral,
    this.idempotencyKey,
    this.echo,
  });

  final Map<String, Object>? headers;
  final bool? ephemeral;
  final String? idempotencyKey;
  final bool? echo;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (headers != null) map['headers'] = headers;
    if (ephemeral != null) map['ephemeral'] = ephemeral;
    if (idempotencyKey != null) map['idempotencyKey'] = idempotencyKey;
    if (echo != null) map['echo'] = echo;
    return map;
  }
}

class SubscriptionOptions {
  const SubscriptionOptions({this.filter, this.delta, this.events});

  final FilterNode? filter;
  final ChannelDeltaSettings? delta;
  final List<String>? events;
}

class DeltaOptions {
  const DeltaOptions({
    this.enabled,
    this.algorithms = const <DeltaAlgorithm>[
      DeltaAlgorithm.fossil,
      DeltaAlgorithm.xdelta3,
    ],
    this.debug = false,
    this.onStats,
    this.onError,
  });

  final bool? enabled;
  final List<DeltaAlgorithm> algorithms;
  final bool debug;
  final void Function(DeltaStats stats)? onStats;
  final void Function(Object error)? onError;
}

class ChannelDeltaStats {
  const ChannelDeltaStats({
    required this.channelName,
    required this.conflationKey,
    required this.conflationGroupCount,
    required this.deltaCount,
    required this.fullMessageCount,
    required this.totalMessages,
  });

  final String channelName;
  final String? conflationKey;
  final int conflationGroupCount;
  final int deltaCount;
  final int fullMessageCount;
  final int totalMessages;
}

class DeltaStats {
  const DeltaStats({
    required this.totalMessages,
    required this.deltaMessages,
    required this.fullMessages,
    required this.totalBytesWithoutCompression,
    required this.totalBytesWithCompression,
    required this.bandwidthSaved,
    required this.bandwidthSavedPercent,
    required this.errors,
    required this.channelCount,
    required this.channels,
  });

  final int totalMessages;
  final int deltaMessages;
  final int fullMessages;
  final int totalBytesWithoutCompression;
  final int totalBytesWithCompression;
  final int bandwidthSaved;
  final double bandwidthSavedPercent;
  final int errors;
  final int channelCount;
  final List<ChannelDeltaStats> channels;
}

class PresenceMember {
  const PresenceMember({required this.id, required this.info});

  final String id;
  final Object? info;
}
