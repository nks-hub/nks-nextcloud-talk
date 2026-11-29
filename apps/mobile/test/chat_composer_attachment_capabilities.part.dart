part of 'chat_composer_integration_test.dart';

Map<String, Object?> _attachmentCapabilities(
  bool voice, {
  bool caption = false,
}) {
  final result = capabilitiesJson(
    talkFeatures: <String>[
      if (voice) 'voice-message-sharing',
      if (caption) 'media-caption',
      'conversation-v4',
      'chat-v2',
      'chat-reference-id',
      'chat-replies',
      'geo-location-sharing',
    ],
  );
  final ocs = result['ocs']! as Map<String, Object?>;
  final data = ocs['data']! as Map<String, Object?>;
  final capabilities = data['capabilities']! as Map<String, Object?>;
  final spreed = capabilities['spreed']! as Map<String, Object?>;
  final config = spreed['config']! as Map<String, Object?>;
  config['attachments'] = <String, Object?>{
    'allowed': true,
    'conversation-subfolders': true,
  };
  return result;
}
