import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nock/nock.dart';
import 'package:podku/player/views/components/past_5_minute_summary.dart';
import 'package:podku/server/states/server.dart';
import 'package:podku/utils.dart';
import 'package:snaptest/snaptest.dart';

import '../test_helper.dart';

const _episodeId = 'ep-1';
const _language = 'en';
const _time = 300;

/// Builds an SSE body the way Spring writes it: `data:` followed by a separator space, then the token. A token
/// holding a newline is sent as one `data:` line per line of the token.
String _sse(List<String> tokens) => tokens.map((t) => '${t.split('\n').map((l) => 'data: $l').join('\n')}\n\n').join();

void main() {
  setUpAll(() {
    nock.init();
  });

  setUp(() {
    nock.cleanAll();
    setupTestGetIt();
  });

  Future<void> pumpSummary(WidgetTester tester, List<String> tokens) async {
    tester.view.physicalSize = const Size(400, 500);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    nock(testServerUrl)
        .get('/api/transcripts/$_episodeId/$_language/summary-until/$_time')
        .reply(200, _sse(tokens), headers: {'content-type': 'text/event-stream'});

    await tester.pumpWidget(
      wrapWithMaterial(
        serverCubit: getIt<ServerCubit>(),
        child: const Past5MinuteSummary(episodeId: _episodeId, language: _language, time: _time),
      ),
    );

    // The loading indicator animates forever, so pumpAndSettle would time out: pump until the stream is done and the
    // indicator has scaled away.
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    // FadeInText times its fade with a real Stopwatch, not the fake test clock: let the real fade duration elapse so
    // every chunk is fully visible in the golden instead of whatever opacity it had reached.
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 600)));
    await tester.pump();
    await tester.pump();
  }

  testWidgets('Past5MinuteSummary joins streamed tokens without extra spaces', (tester) async {
    // Tokens split mid word and digit by digit, like the LLM streams them
    await pumpSummary(tester, [
      'The',
      ' hosts',
      ' discuss',
      ' The',
      ' Witch',
      'er',
      ' ',
      '4',
      ' and',
      ' ',
      '2',
      '0',
      '2',
      '7',
      '.',
      '\n\n',
      'They',
      ' also',
      ' mention',
      ' Fable',
      '.',
    ]);

    expect(
      find.text('The hosts discuss The Witcher 4 and 2027.\n\nThey also mention Fable.', findRichText: true),
      findsOneWidget,
    );

    await snap(name: 'past_5_minute_summary', matchToGolden: true);
  });
}
