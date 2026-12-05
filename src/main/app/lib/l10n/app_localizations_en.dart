// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get podcasts => 'Podcasts';

  @override
  String get episodes => 'Episodes';

  @override
  String get search => 'Search';

  @override
  String get searchPodcasts => 'Search Podcasts';

  @override
  String get subscribe => 'Subscribe';

  @override
  String get subscribed => 'Subscribed';

  @override
  String get unsubscribe => 'Unsubscribe';

  @override
  String get downloads => 'Downloads';

  @override
  String get downloadSettings => 'Download settings';

  @override
  String get automaticDownload => 'Download episodes automatically';

  @override
  String automaticDownloadExplanation(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count newest episodes',
      one: 'newest episode',
    );
    return 'Keep the $_temp0, will clear the rest';
  }

  @override
  String get episodesToKeepPerPodcast => 'Episodes per podcast to keep';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Cancel';

  @override
  String get error => 'Error';

  @override
  String get go => 'Go';

  @override
  String get serverUrl => 'Server URL';

  @override
  String get loggingOut => 'Logging out';

  @override
  String get loggingOutText => 'Logging out of the server will delete all the locally downloaded podcast episodes';

  @override
  String get offline => 'Offline';

  @override
  String get play => 'Play';

  @override
  String get markAsPlayed => 'Mark as played';

  @override
  String get download => 'Download';

  @override
  String get addPodcastFromUrl => 'Add podcast from url';

  @override
  String get addPodcast => 'Add podcast';

  @override
  String get next => 'Next';

  @override
  String get podcastUrl => 'Podcast feed URL';

  @override
  String nEpisodes(num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count episodes', one: '1 episode');
    return '$_temp0';
  }

  @override
  String get podcastAdded => 'Podcast added';

  @override
  String get podcastAddedText => 'Podcast was added successfully';

  @override
  String get back => 'Back';

  @override
  String get podcastParsingError => 'Could not parse podcast';

  @override
  String get importOpml => 'Import OPML file';

  @override
  String get downloadOpml => 'Download OPML file';

  @override
  String get fileDownloaded => 'File downloaded';

  @override
  String get podcastImported => 'Podcasts imported';

  @override
  String get discoverNewPodcasts => 'Discover';

  @override
  String get yourPodcasts => 'Your podcasts';

  @override
  String get yourEpisodes => 'Your episodes';

  @override
  String get openSearch => 'Open full screen search';

  @override
  String get searchForPodcasts => 'Search for new podcasts';

  @override
  String get aiGeneratedTranscript => 'AI generated transcript';

  @override
  String get devices => 'Connected devices';

  @override
  String get thisDevice => 'This device';

  @override
  String get devicesExplanation => 'Select which device should be playing audio';

  @override
  String get share => 'Share';

  @override
  String get fromTranscript => 'From transcript';

  @override
  String get bookmarks => 'Bookmarks';

  @override
  String get bookmarkAdded => 'Bookmark saved';

  @override
  String get addBookmark => 'Add bookmark';

  @override
  String get deleteBookmark => 'Delete bookmark?';

  @override
  String get cannotBeUndone => 'This action cannot be undone';

  @override
  String get noBookmarks => 'No bookmarks, tap ';

  @override
  String get noBookmarksEnd => 'when playing a podcast.';

  @override
  String get past5MinutesSummary => 'Last 5 minutes summary';

  @override
  String get getPast5MinutesSummary => 'Summarize last 5 minutes';

  @override
  String getPastNMinutesSummary(num minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'last $minutes minutes',
      one: 'the last minute',
    );
    return 'Summarize $_temp0';
  }

  @override
  String get today => 'Today';

  @override
  String get pastSevenDays => 'Past 7 days';

  @override
  String get older => 'Older';

  @override
  String get loadMore => 'Load more';

  @override
  String get logout => 'Log out';

  @override
  String get continuePlaying => 'Continue listening';

  @override
  String get watchVideo => 'Watch the video';

  @override
  String get listenToAudio => 'Listen to the audio';

  @override
  String get fullscreen => 'Full screen';

  @override
  String get exitFullscreen => 'Exit full screen';

  @override
  String get pause => 'Pause';

  @override
  String get rewind => 'Rewind 10 seconds';

  @override
  String get skipForward => 'Skip forward 10 seconds';

  @override
  String get youMightAlsoLike => 'You might also like';

  @override
  String get aiTranscriptLanguage => 'AI';

  @override
  String get playLatest => 'Play latest';

  @override
  String get website => 'Website';

  @override
  String get showMore => 'Show more';

  @override
  String get showLess => 'Show less';

  @override
  String get newestFirst => 'Newest first';

  @override
  String get oldestFirst => 'Oldest first';

  @override
  String get unplayed => 'Unplayed';

  @override
  String get noUnplayedEpisodes => 'You\'re all caught up, no unplayed episodes';

  @override
  String get searchEpisodes => 'Search episodes';

  @override
  String get closeSearch => 'Close search';

  @override
  String get noMatchingEpisodes => 'No episodes match your search';

  @override
  String unsubscribeConfirmation(String name) {
    return 'Unsubscribe from $name?';
  }

  @override
  String get nowPlaying => 'Now playing';

  @override
  String get minimizePlayer => 'Minimize player';

  @override
  String get closePlayer => 'Close player';

  @override
  String get volume => 'Volume';

  @override
  String get playbackSpeed => 'Playback speed';

  @override
  String get showTranscript => 'Show transcript';

  @override
  String get hideTranscript => 'Hide transcript';
}
