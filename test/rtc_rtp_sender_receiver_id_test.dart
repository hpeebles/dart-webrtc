@TestOn('browser')
library;

import 'package:dart_webrtc/dart_webrtc.dart';
import 'package:test/test.dart';

void main() {
  late RTCPeerConnection pc;
  late RTCRtpTransceiver audio;
  late RTCRtpTransceiver video;

  setUp(() async {
    pc = await createPeerConnection({});
    addTearDown(pc.close);
    audio = await pc.addTransceiver(
        kind: RTCRtpMediaType.RTCRtpMediaTypeAudio,
        init: RTCRtpTransceiverInit(direction: TransceiverDirection.SendRecv));
    video = await pc.addTransceiver(
        kind: RTCRtpMediaType.RTCRtpMediaTypeVideo,
        init: RTCRtpTransceiverInit(direction: TransceiverDirection.SendRecv));
  });

  test('each sender has its own id, the same on every read', () async {
    final audioId = audio.sender.senderId;
    final videoId = video.sender.senderId;

    expect(audioId, isNotEmpty);
    expect(videoId, isNot(audioId));
    expect(audio.sender.senderId, audioId);
    expect((await pc.getSenders()).map((s) => s.senderId), [audioId, videoId]);

    await pc.setLocalDescription(await pc.createOffer());

    expect((await pc.getSenders()).map((s) => s.senderId), [audioId, videoId]);
  });

  test('each receiver has its own id, the same on every read', () async {
    final audioId = audio.receiver.receiverId;
    final videoId = video.receiver.receiverId;

    expect(audioId, isNotEmpty);
    expect(videoId, isNot(audioId));
    expect(audio.receiver.receiverId, audioId);
    expect(
        (await pc.getReceivers()).map((r) => r.receiverId), [audioId, videoId]);

    await pc.setLocalDescription(await pc.createOffer());

    expect(
        (await pc.getReceivers()).map((r) => r.receiverId), [audioId, videoId]);
  });
}
