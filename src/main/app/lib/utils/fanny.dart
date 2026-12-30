import 'dart:async';

import 'package:fanny/fanny.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:openapi/openapi.dart';
import 'package:podku/main.dart';
import 'package:podku/player/states/player.dart';
import 'package:podku/router.dart';
import 'package:podku/utils.dart';
import 'package:podku/utils/duration_utils.dart';
import 'package:podku/utils/models/app_action.dart';

/// route name of the Fanny flow runner page, so we only ever pop that page and never go_router's own pages
const String _fannyRouteName = 'fanny';

/// the open runner page, so leaving it can wait for its closing transition
ModalRoute<void>? _runnerRoute;

/// Opens the Fanny flow runner on the root navigator (debug only, see the home app bar)
void openFanny() {
  final route = MaterialPageRoute<void>(
    settings: const RouteSettings(name: _fannyRouteName),
    builder: (_) => const FlowRunnerPage(),
  );
  _runnerRoute = route;
  navigatorKey.currentState?.push(route);
}

/// Pops the runner page and waits for its closing transition: the navigator ignores taps while a route animates,
/// so a flow's first tap would otherwise be lost
Future<void> _leaveRunner() async {
  final route = _runnerRoute;
  final navigator = navigatorKey.currentState;
  // popping blindly would pop go_router's last page when a flow is started without the runner open
  if (navigator == null || route == null || !route.isActive) return;
  // the runner may have a dialog of its own open (the Run All summary), close it with the runner
  navigator.popUntil((r) => r == route);
  navigator.pop();
  final animation = route.animation;
  if (animation == null || animation.status == AnimationStatus.dismissed) return;
  final done = Completer<void>();
  void listener(AnimationStatus status) {
    if (status == AnimationStatus.dismissed && !done.isCompleted) done.complete();
  }

  animation.addStatusListener(listener);
  await done.future.timeout(const Duration(seconds: 2), onTimeout: () {});
  animation.removeStatusListener(listener);
}

/// Tracks the root navigator's routes so Fanny can wait out their transitions (see [setupFanny])
class FannyTransitionObserver extends NavigatorObserver {
  final _routes = <ModalRoute<dynamic>>{};

  /// true while a page or popup (search view, dialog, sheet) is animating in or out
  bool get transitioning {
    _routes.removeWhere((r) => !r.isActive && (r.animation?.isDismissed ?? true));
    return _routes.any((r) => r.animation?.isAnimating ?? false);
  }

  void _track(Route<dynamic>? route) {
    if (route is ModalRoute) _routes.add(route);
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) => _track(route);

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) => _track(route);

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) => _track(newRoute);
}

/// passed to the GoRouter in debug builds
final fannyTransitionObserver = FannyTransitionObserver();

/// Registers Fanny's ui.* handlers and service extensions and teaches it to navigate around go_router
void setupFanny(GoRouter router) {
  registerFannyUiHandlers(FlowHandlerRegistry.instance);
  registerFannyServiceExtensions();
  // Fanny settles a step by comparing the widget tree, which does not change while a route slides in: the next step
  // would act mid-transition, when taps are dropped. Count a running route transition as loading so steps wait for it
  UiDriver.loaderTest = (widget) => widget is Navigator && fannyTransitionObserver.transitioning;
  UiFlowConfig.configure(
    leaveRunnerShell: (_) => _leaveRunner(),
    reopenFannyFlow: (_) => openFanny(),
    resetToHome: () async => router.go('/home/episodes'),
  );
  _registerAppHandlers(router);
}

/// the player cubit lives above the router, the root navigator's context can read it
/// bookmark ids that existed when a flow called app.bookmarks with snapshot, see [_registerAppHandlers]
Set<String> _bookmarkSnapshot = {};

PlayerCubit get _player => navigatorKey.currentContext!.read<PlayerCubit>();

void _registerAppHandlers(GoRouter router) {
  FlowHandlerRegistry.instance.register(
    'app.playerState',
    (params) async {
      // let playback run (or not) for a while before reading, to check the time moves or stays put
      final waitMs = int.tryParse('${params['waitMs'] ?? ''}') ?? 0;
      if (waitMs > 0) await Future<void>.delayed(Duration(milliseconds: waitMs));
      final state = _player.state;
      final position = state.position.inSeconds;
      // a value extracted by an earlier step comes back interpolated as a string
      final rawFrom = params['from'];
      final from = rawFrom is num ? rawFrom.toInt() : int.tryParse('${rawFrom ?? ''}');
      return {
        'status': 'ok',
        'playing': state.playing,
        'loading': state.loading,
        'positionSeconds': position,
        'durationSeconds': state.duration.inSeconds,
        'percent': state.duration.inSeconds == 0 ? 0 : (position * 100 / state.duration.inSeconds).round(),
        // seconds moved since [from], so a flow can assert a skip without doing arithmetic
        'delta': from == null ? 0 : position - from,
        'distance': from == null ? 0 : (position - from).abs(),
        'episodeTitle': state.episode?.title ?? '',
        'podcastName': state.episode?.podcast?.name ?? '',
      };
    },
    spec: const FannyActionSpec(
      description:
          'Reads the player: position, playing, episode. Pass from (seconds) to get delta = position - from and '
          'distance = |delta|, waitMs to read after that long',
      optionalParams: {'from', 'waitMs'},
      returns: {
        'status',
        'playing',
        'loading',
        'positionSeconds',
        'durationSeconds',
        'percent',
        'delta',
        'distance',
        'episodeTitle',
        'podcastName',
      },
    ),
  );

  FlowHandlerRegistry.instance.register(
    'app.bookmarks',
    (params) async {
      final bookmarks = (await client.bookmarks.callGet()).data?.map((b) => b.bookmark).nonNulls.toList() ?? [];
      String idOf(Bookmark b) => b.id ?? '';
      if (params['snapshot'] == true || params['snapshot'] == 'true') {
        _bookmarkSnapshot = bookmarks.map(idOf).toSet();
      }
      final created = bookmarks.where((b) => !_bookmarkSnapshot.contains(idOf(b))).toList();
      var deleted = 0;
      if (params['deleteNew'] == true || params['deleteNew'] == 'true') {
        for (final b in created) {
          await client.bookmarks.delete(id: idOf(b));
          deleted++;
        }
        actionStream.add(.refreshBookmarks);
      }
      final newest = created.lastOrNull;
      final time = Duration(seconds: newest?.time ?? 0);
      final rawFrom = params['from'];
      final from = rawFrom is num ? rawFrom.toInt() : int.tryParse('${rawFrom ?? ''}');
      return {
        'status': 'ok',
        'count': bookmarks.length,
        'snapshotCount': _bookmarkSnapshot.length,
        // bookmarks added since the snapshot
        'newCount': created.length,
        'newIsLast': newest != null && bookmarks.last == newest,
        'newId': newest?.id ?? '',
        'newTime': time.inSeconds,
        // newTime - from, to check the bookmark was taken at the player position
        'newDelta': from == null ? 0 : time.inSeconds - from,
        'newEpisodeTitle': newest?.episode?.title ?? '',
        // expect values are not interpolated, so a flow passes the title it extracted and asserts this
        'newOnEpisode': newest != null && newest.episode?.title == '${params['episodeTitle'] ?? ''}',
        'newPodcastName': newest?.episode?.podcast?.name ?? '',
        // the time as the bookmarks list and the bookmark screen print it
        'newListTime': formatDuration(time),
        'newDetailTime': printDuration(time),
        'deleted': deleted,
      };
    },
    spec: const FannyActionSpec(
      description:
          'Lists bookmarks. snapshot remembers the current ones, later calls describe the bookmarks added since '
          '(newCount, and the newest as new*). from (seconds) gives newDelta = newTime - from. deleteNew deletes the '
          'added ones (cleanup). episodeTitle gives newOnEpisode = the newest is on that episode',
      optionalParams: {'snapshot', 'from', 'deleteNew', 'episodeTitle'},
      returns: {
        'status',
        'count',
        'snapshotCount',
        'newCount',
        'newIsLast',
        'newId',
        'newTime',
        'newDelta',
        'newEpisodeTitle',
        'newOnEpisode',
        'newPodcastName',
        'newListTime',
        'newDetailTime',
        'deleted',
      },
    ),
  );

  FlowHandlerRegistry.instance.register(
    'app.continueListening',
    (params) async {
      final episodes = (await client.episodes.getInProgressEpisodes()).data ?? [];
      final first = episodes.firstOrNull;
      final duration = first?.durationSeconds ?? 0;
      return {
        'status': 'ok',
        'count': episodes.length,
        'firstTitle': first?.title ?? '',
        // expect values are not interpolated, so a flow passes the title it extracted and asserts this
        'isFirst': first != null && first.title == '${params['episodeTitle'] ?? ''}',
        'firstProgressSeconds': first?.progress?.round() ?? 0,
        'firstPercent': duration == 0 ? 0 : ((first?.progress ?? 0) * 100 / duration).round(),
      };
    },
    spec: const FannyActionSpec(
      description:
          'Reads the server continue listening list (in progress episodes, most recently listened first). '
          'episodeTitle gives isFirst = that episode is first',
      optionalParams: {'episodeTitle'},
      returns: {'status', 'count', 'firstTitle', 'isFirst', 'firstProgressSeconds', 'firstPercent'},
    ),
  );

  FlowHandlerRegistry.instance.register(
    'app.compare',
    (params) async {
      final actual = '${params['actual'] ?? ''}';
      final expected = '${params['expected'] ?? ''}';
      return {'status': 'ok', 'equal': actual == expected, 'actual': actual, 'expected': expected};
    },
    spec: const FannyActionSpec(
      description:
          'Compares two values as text. Fanny does not interpolate \$vars in expect values, so pass extracted '
          'values here and assert equal',
      requiredParams: {'actual', 'expected'},
      returns: {'status', 'equal', 'actual', 'expected'},
    ),
  );

  FlowHandlerRegistry.instance.register(
    'app.isSubscribed',
    (params) async {
      final name = '${params['name'] ?? ''}';
      final subscriptions = (await client.podcasts.getPodcasts()).data ?? [];
      return {
        'status': 'ok',
        'subscribed': subscriptions.any((p) => p.name == name),
        'subscriptionCount': subscriptions.length,
      };
    },
    spec: const FannyActionSpec(
      description: 'Asks the server whether a podcast with this exact name is subscribed',
      requiredParams: {'name'},
      returns: {'status', 'subscribed', 'subscriptionCount'},
    ),
  );

  FlowHandlerRegistry.instance.register(
    'app.unsubscribe',
    (params) async {
      final name = '${params['name'] ?? ''}';
      final subscriptions = (await client.podcasts.getPodcasts()).data ?? [];
      var unsubscribed = 0;
      for (final podcast in subscriptions.where((p) => p.name == name && p.id != null)) {
        await client.podcasts.unsubsribe(id: podcast.id!);
        unsubscribed++;
      }
      return {'status': 'ok', 'unsubscribed': unsubscribed};
    },
    spec: const FannyActionSpec(
      description: 'Unsubscribes from every subscribed podcast with this exact name (cleanup)',
      requiredParams: {'name'},
      returns: {'status', 'unsubscribed'},
    ),
  );

  FlowHandlerRegistry.instance.register(
    'app.goHome',
    (params) async {
      final stopPlayer = params['stopPlayer'] as bool? ?? true;
      if (stopPlayer) _player.stop();
      // close what sits above go_router's pages (search view, dialogs, sheets), go() alone leaves them open
      navigatorKey.currentState?.popUntil((route) => route.settings is Page);
      router.go('/home/episodes');
      return {'status': 'ok', 'location': '/home/episodes', 'playerStopped': stopPlayer};
    },
    spec: const FannyActionSpec(
      description: 'Closes the player (unless stopPlayer is false) and goes to the home episodes tab',
      optionalParams: {'stopPlayer'},
      returns: {'status', 'location', 'playerStopped'},
    ),
  );
}
