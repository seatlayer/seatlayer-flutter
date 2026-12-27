// The page asks for a public event while its scripts are still on their way.
import 'package:flutter_test/flutter_test.dart';
import 'package:seatlayer/seatlayer.dart';
import 'package:seatlayer/src/bridge/bridge_client.dart';
import 'package:seatlayer/src/bridge/envelope.dart';

final class _Channel implements BridgeChannel {
  final sent = <Envelope>[];

  @override
  Future<void> send(Envelope envelope) async => sent.add(envelope);
}

/// What the app answers a page that says it is opening.
Future<List<Envelope>> _answerTo(SeatLayerConfiguration configuration) async {
  final controller = SeatLayerController();
  addTearDown(controller.dispose);
  final channel = _Channel();
  controller.beginHandshake(channel, configuration).ignore();
  controller.ingestRaw(
    const Envelope(kind: EnvelopeKind.evt, type: 'page.opening').encode(),
  );
  await pumpEventQueue();
  return channel.sent;
}

void main() {
  test('a page that is still loading learns which event to ask for', () async {
    final sent = await _answerTo(
      SeatLayerConfiguration(
        event: 'ev_1',
        apiBase: 'https://api.test',
        publicKey: 'pk_live_1',
      ),
    );

    final prepare = sent.single;
    expect(prepare.kind, EnvelopeKind.cmd);
    expect(prepare.type, 'page.prepare');
    // Nothing waits for an answer to it.
    expect(prepare.id, isNull);
    expect(prepare.payload, <String, Object?>{
      'event': 'ev_1',
      'publicKey': 'pk_live_1',
      'apiBase': 'https://api.test',
    });
  });

  test('an event without a public key waits for init', () async {
    expect(await _answerTo(SeatLayerConfiguration(event: 'ev_1')), isEmpty);
    expect(
      await _answerTo(
        SeatLayerConfiguration(
          event: 'ev_1',
          publicKey: 'pk_live_1',
          buyerAccessTokenProvider: (_) =>
              const BuyerAccessToken(token: 'tok_test'),
        ),
      ),
      isEmpty,
    );
  });
}
