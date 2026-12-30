import 'dart:math';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/rendering.dart' show RenderAbstractViewport;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:html/parser.dart' as html_parser;
import 'package:material_3_expressive/components/app_bars/m3e_app_bars.dart';
import 'package:material_3_expressive/components/buttons/m3e_buttons.dart';
import 'package:material_3_expressive/components/dialogs/m3e_dialogs.dart';
import 'package:material_3_expressive/components/icon_buttons/m3e_icon_buttons.dart';
import 'package:material_3_expressive/foundations/foundations.dart';
import 'package:material_loading_indicator/loading_indicator.dart';
import 'package:material_ui/material_ui.dart';
import 'package:openapi/openapi.dart';
import 'package:podku/episodes/models/person.dart';
import 'package:podku/l10n/app_localizations.dart';
import 'package:podku/player/states/player.dart';
import 'package:podku/podcasts/states/podcast.dart';
import 'package:podku/podcasts/views/components/podcast_color_provider.dart';
import 'package:podku/podcasts/views/components/podcast_episode.dart';
import 'package:podku/podcasts/views/components/podcast_image.dart';
import 'package:podku/utils.dart';
import 'package:podku/utils/models/breakpoint.dart';
import 'package:podku/utils/views/components/description.dart';
import 'package:podku/utils/views/components/error_listener.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

const double _imageSize = 200;
const double _desktopHeaderWidth = 320;

class PodcastScreen extends StatelessWidget {
  final String? podcastId;
  final SearchResult? searchResult;

  const PodcastScreen({super.key, this.podcastId, this.searchResult});

  @override
  Widget build(BuildContext context) {
    if (podcastId == null && searchResult == null) {
      return SizedBox.shrink();
    }

    return BlocProvider(
      key: ValueKey(Theme.brightnessOf(context)),
      create: (context) => PodcastCubit(
        PodcastState(),
        podcastId: podcastId,
        searchResult: searchResult,
        playerCubit: context.read<PlayerCubit>(),
      ),
      child: BlocBuilder<PodcastCubit, PodcastState>(
        builder: (context, state) {
          return PodcastColorProvider(
            podcast: state.podcast,
            builder: (context, colorScheme) {
              return ErrorHandler<PodcastCubit, PodcastState>(
                showAsSnack: true,
                child: _PodcastScaffold(state: state, colorScheme: colorScheme),
              );
            },
          );
        },
      ),
    );
  }
}

/// Holds the scroll driven app bar: transparent over the header, then opaque with the podcast name once the
/// name in the header has scrolled away.
class _PodcastScaffold extends StatefulWidget {
  final PodcastState state;
  final M3EColorScheme colorScheme;

  const _PodcastScaffold({required this.state, required this.colorScheme});

  @override
  State<_PodcastScaffold> createState() => _PodcastScaffoldState();
}

class _PodcastScaffoldState extends State<_PodcastScaffold> {
  final _collapsed = ValueNotifier(false);

  @override
  void dispose() {
    _collapsed.dispose();
    super.dispose();
  }

  bool _onScroll(ScrollNotification notification, double threshold) {
    if (notification.depth == 0 && notification.metrics.axis == Axis.vertical) {
      _collapsed.value = notification.metrics.pixels > threshold;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final colors = widget.colorScheme;
    final breakPoint = BreakPoint.of(context);
    final isDesktop = breakPoint == .desktop || breakPoint == .bigDesktop;
    final isMobile = breakPoint == .mobile;

    final appBarSize = M3EAppBar.top().preferredSize;

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: colors.surface,
      appBar: PreferredSize(
        preferredSize: appBarSize,
        child: ValueListenableBuilder(
          valueListenable: _collapsed,
          builder: (context, collapsed, _) => TweenAnimationBuilder<Color?>(
            duration: Duration(milliseconds: 200),
            tween: ColorTween(end: collapsed ? colors.surfaceContainer : colors.surfaceContainer.withValues(alpha: 0)),
            builder: (context, background, _) => M3EAppBar.top(
              automaticallyImplyLeading: true,
              backgroundColor: background,
              actions: _appBarActions(context, state.podcast),
              title: AnimatedOpacity(
                duration: Duration(milliseconds: 200),
                opacity: collapsed ? 1 : 0,
                child: Text(state.podcast?.name ?? '', maxLines: 1, overflow: .ellipsis),
              ),
            ),
          ),
        ),
      ),
      body: state.loading || state.podcast == null
          ? Center(child: LoadingIndicator())
          : isDesktop
          ? _DesktopBody(state: state)
          : NotificationListener<ScrollNotification>(
              // the podcast name sits right under the artwork on mobile, next to it otherwise
              onNotification: (n) => _onScroll(n, isMobile ? _imageSize + pu6 : pu6),
              child: _MobileBody(state: state),
            ),
    );
  }
}

List<Widget> _appBarActions(BuildContext context, Podcast? podcast) {
  if (podcast == null) return [];
  final locals = AppLocalizations.of(context)!;
  final link = Uri.tryParse(podcast.link ?? '');
  return [
    if (link != null && link.hasScheme)
      M3EIconButton(
        variant: .standard,
        tooltip: locals.website,
        icon: Icon(Icons.language),
        onPressed: () => launchUrl(link),
      ),
    if (podcast.url != null)
      M3EIconButton(
        variant: .standard,
        tooltip: locals.share,
        icon: Icon(M3EIcons.share),
        onPressed: () => SharePlus.instance.share(ShareParams(uri: Uri.parse(podcast.url!))),
      ),
  ];
}

class _MobileBody extends StatelessWidget {
  final PodcastState state;

  const _MobileBody({required this.state});

  @override
  Widget build(BuildContext context) {
    final breakPoint = BreakPoint.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxContentWidth = min(constraints.maxWidth, breakPoint == .mobile ? 640.0 : 800.0);
        final horizontalPadding = (constraints.maxWidth - maxContentWidth) / 2 + pu6;

        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: _GradientBackdrop(
                child: Padding(
                  padding: .only(
                    top: MediaQuery.paddingOf(context).top + pu2,
                    left: horizontalPadding,
                    right: horizontalPadding,
                  ),
                  child: _PodcastHeader(state: state),
                ),
              ),
            ),
            ..._episodeSlivers(context, state, .symmetric(horizontal: horizontalPadding), searchSpacer: true),
          ],
        );
      },
    );
  }
}

class _DesktopBody extends StatelessWidget {
  final PodcastState state;

  const _DesktopBody({required this.state});

  @override
  Widget build(BuildContext context) {
    final breakPoint = BreakPoint.of(context);
    return Stack(
      children: [
        Positioned(top: 0, left: 0, right: 0, height: 480, child: _GradientBackdrop(child: SizedBox.expand())),
        SafeArea(
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: _desktopHeaderWidth + (breakPoint == .bigDesktop ? 1000 : 800)),
              child: Row(
                crossAxisAlignment: .start,
                children: [
                  SizedBox(
                    width: _desktopHeaderWidth,
                    child: SingleChildScrollView(
                      padding: .only(left: pu6, top: pu2, bottom: pu6),
                      child: _VerticalPodcastHeader(state: state),
                    ),
                  ),
                  Expanded(
                    child: CustomScrollView(
                      slivers: [
                        SliverGap(pu2),
                        ..._episodeSlivers(context, state, .symmetric(horizontal: pu6)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// [searchSpacer] adds room below the results while searching, so the search field can always be scrolled up to
/// the top of the screen, even when only a few episodes match.
List<Widget> _episodeSlivers(
  BuildContext context,
  PodcastState state,
  EdgeInsets padding, {
  bool searchSpacer = false,
}) {
  final locals = AppLocalizations.of(context)!;
  final colors = M3ETheme.of(context).colorScheme;
  final textTheme = M3ETheme.of(context).textTheme;
  final episodes = state.visibleEpisodes;

  return [
    SliverPadding(
      padding: padding.copyWith(top: pu2, bottom: pu2),
      sliver: SliverToBoxAdapter(child: _EpisodesHeader(state: state)),
    ),
    if (episodes.isEmpty && state.isFiltering)
      SliverPadding(
        padding: padding.copyWith(top: pu8),
        sliver: SliverToBoxAdapter(
          child: Text(
            state.searchQuery.trim().isNotEmpty ? locals.noMatchingEpisodes : locals.noUnplayedEpisodes,
            textAlign: .center,
            style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
          ),
        ),
      ),
    SliverPadding(
      padding: padding.copyWith(bottom: MediaQuery.paddingOf(context).bottom + pu8),
      sliver: SliverList.builder(
        key: const ValueKey('podcastEpisodes'),
        itemCount: episodes.length,
        itemBuilder: (context, index) => PodcastEpisode(
          key: ValueKey(episodes[index].id ?? episodes[index].guid),
          itemCount: episodes.length,
          index: index,
          episode: episodes[index],
          showPodcastImage: false,
        ),
      ),
    ),
    if (searchSpacer && state.searching) SliverToBoxAdapter(child: SizedBox(height: MediaQuery.sizeOf(context).height)),
  ];
}

/// Tints the top of the screen with the podcast color, fading into the surface.
class _GradientBackdrop extends StatelessWidget {
  final Widget child;

  const _GradientBackdrop({required this.child});

  @override
  Widget build(BuildContext context) {
    final colors = M3ETheme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: .topCenter,
          end: .bottomCenter,
          colors: [colors.primaryContainer, colors.primaryContainer.withValues(alpha: 0.35), colors.surface],
          stops: [0, 0.45, 1],
        ),
      ),
      child: child,
    );
  }
}

class _PodcastHeader extends StatelessWidget {
  final PodcastState state;

  const _PodcastHeader({required this.state});

  @override
  Widget build(BuildContext context) {
    final isMobile = BreakPoint.of(context) == .mobile;
    final podcast = state.podcast!;

    if (isMobile) {
      return Column(
        crossAxisAlignment: .stretch,
        children: [
          Center(child: _Artwork(podcast: podcast)),
          Gap(pu4),
          _TitleBlock(podcast: podcast, textAlign: .center),
          Gap(pu4),
          _PodcastActions(state: state, alignment: .center),
          Gap(pu4),
          _PodcastDescription(podcast: podcast),
          _PeopleRow(podcast: podcast),
          Gap(pu2),
        ],
      );
    }

    return Column(
      crossAxisAlignment: .stretch,
      children: [
        Row(
          crossAxisAlignment: .end,
          children: [
            _Artwork(podcast: podcast),
            Gap(pu6),
            Expanded(
              child: Column(
                crossAxisAlignment: .start,
                children: [
                  _TitleBlock(podcast: podcast, textAlign: .start),
                  Gap(pu4),
                  _PodcastActions(state: state, alignment: .start),
                ],
              ),
            ),
          ],
        ),
        Gap(pu6),
        _PodcastDescription(podcast: podcast),
        _PeopleRow(podcast: podcast),
        Gap(pu2),
      ],
    );
  }
}

class _VerticalPodcastHeader extends StatelessWidget {
  final PodcastState state;

  const _VerticalPodcastHeader({required this.state});

  @override
  Widget build(BuildContext context) {
    final podcast = state.podcast!;
    return Column(
      crossAxisAlignment: .stretch,
      children: [
        Center(
          child: _Artwork(podcast: podcast, size: _desktopHeaderWidth - pu6),
        ),
        Gap(pu4),
        _TitleBlock(podcast: podcast, textAlign: .start),
        Gap(pu4),
        _PodcastActions(state: state, alignment: .start, size: .sm),
        Gap(pu4),
        _PodcastDescription(podcast: podcast, collapsible: false),
        _PeopleRow(podcast: podcast),
      ],
    );
  }
}

class _Artwork extends StatelessWidget {
  final Podcast podcast;
  final double size;

  const _Artwork({required this.podcast, this.size = _imageSize});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: .circular(pu4),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.3), blurRadius: pu6, offset: Offset(0, pu2))],
      ),
      child: PodcastImage(podcast: podcast, width: size, height: size, borderRadius: pu4),
    );
  }
}

class _TitleBlock extends StatelessWidget {
  final Podcast podcast;
  final TextAlign textAlign;

  const _TitleBlock({required this.podcast, required this.textAlign});

  @override
  Widget build(BuildContext context) {
    final locals = AppLocalizations.of(context)!;
    final colors = M3ETheme.of(context).colorScheme;
    final textTheme = M3ETheme.of(context).textTheme;
    final crossAxisAlignment = textAlign == .center ? CrossAxisAlignment.center : CrossAxisAlignment.start;
    final episodeCount = podcast.episodes?.length ?? 0;

    return Column(
      crossAxisAlignment: crossAxisAlignment,
      spacing: pu,
      children: [
        Text(
          podcast.name ?? '',
          key: const ValueKey('podcastName'),
          textAlign: textAlign,
          maxLines: 3,
          overflow: .ellipsis,
          style: textTheme.headlineSmall?.copyWith(fontWeight: .w600, color: colors.onSurface),
        ),
        if (podcast.author?.isNotEmpty ?? false)
          Text(
            podcast.author!,
            textAlign: textAlign,
            style: textTheme.titleSmall?.copyWith(color: colors.primary),
          ),
        if (episodeCount > 0)
          Text(
            locals.nEpisodes(episodeCount),
            textAlign: textAlign,
            style: textTheme.labelMedium?.copyWith(color: colors.onSurfaceVariant),
          ),
      ],
    );
  }
}

class _PodcastActions extends StatelessWidget {
  final PodcastState state;
  final WrapAlignment alignment;
  final M3EButtonSize size;

  const _PodcastActions({required this.state, required this.alignment, this.size = .md});

  @override
  Widget build(BuildContext context) {
    final podcast = state.podcast!;
    final latest = state.latestEpisode;

    return Wrap(
      alignment: alignment,
      crossAxisAlignment: .center,
      spacing: pu2,
      runSpacing: pu2,
      children: [
        _SubscribeButton(podcast: podcast, subscribing: state.subscribing, subscribed: state.subscribed, size: size),
        if (latest != null) _PlayLatestButton(episode: latest, size: size),
      ],
    );
  }
}

class _SubscribeButton extends StatelessWidget {
  final Podcast podcast;
  final bool subscribing;
  final bool subscribed;
  final M3EButtonSize size;

  const _SubscribeButton({
    required this.podcast,
    required this.subscribing,
    required this.subscribed,
    required this.size,
  });

  Future<void> _confirmUnsubscribe(BuildContext context, PodcastCubit cubit) async {
    final locals = AppLocalizations.of(context)!;
    final confirmed = await M3EDialog.show<bool>(
      context,
      dialog: Builder(
        builder: (context) => M3EDialog(
          title: locals.unsubscribeConfirmation(podcast.name ?? ''),
          actions: [
            M3EButton(style: .text, child: Text(locals.cancel), onPressed: () => Navigator.of(context).pop(false)),
            M3EButton(style: .text, child: Text(locals.unsubscribe), onPressed: () => Navigator.of(context).pop(true)),
          ],
        ),
      ),
    );
    if (confirmed ?? false) {
      await cubit.unsubscribe();
    }
  }

  @override
  Widget build(BuildContext context) {
    final locals = AppLocalizations.of(context)!;
    final cubit = context.read<PodcastCubit>();

    return M3EButton.icon(
      key: const ValueKey('podcastSubscribeButton'),
      style: subscribed ? .tonal : .filled,
      size: size,
      onPressed: subscribing ? null : () => subscribed ? _confirmUnsubscribe(context, cubit) : cubit.subscribe(),
      label: subscribing
          ? SizedBox(width: 25, height: 25, child: Center(child: LoadingIndicator()))
          : Text(subscribed ? locals.subscribed : locals.subscribe),
      icon: Icon(subscribed ? M3EIcons.check : M3EIcons.add),
    );
  }
}

class _PlayLatestButton extends StatelessWidget {
  final Episode episode;
  final M3EButtonSize size;

  const _PlayLatestButton({required this.episode, required this.size});

  @override
  Widget build(BuildContext context) {
    final locals = AppLocalizations.of(context)!;
    final isPlaying = context.select(
      (PlayerCubit c) => c.state.playing && episode.id != null && c.state.episode?.id == episode.id,
    );

    return M3EButton.icon(
      style: .tonal,
      size: size,
      onPressed: () => context.read<PlayerCubit>().playEpisode(episode),
      icon: Icon(isPlaying ? M3EIcons.pause : M3EIcons.play_arrow),
      label: Text(isPlaying ? locals.pause : locals.playLatest),
    );
  }
}

/// Shows the description as 3 lines of plain text, expanding to the full HTML (links, formatting) on demand.
class _PodcastDescription extends StatefulWidget {
  final Podcast podcast;

  /// When false the full description is always shown, for layouts where it already sits in its own scrollable area.
  final bool collapsible;

  const _PodcastDescription({required this.podcast, this.collapsible = true});

  @override
  State<_PodcastDescription> createState() => _PodcastDescriptionState();
}

class _PodcastDescriptionState extends State<_PodcastDescription> {
  static const _collapsedLines = 3;
  bool _expanded = false;
  late String _plainText = _toPlainText(widget.podcast.description);

  static String _toPlainText(String? html) {
    if (html == null || html.isEmpty) return '';
    final text = html_parser.parse(html).body?.text ?? '';
    return text.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  @override
  void didUpdateWidget(covariant _PodcastDescription oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.podcast.description != widget.podcast.description) {
      _plainText = _toPlainText(widget.podcast.description);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_plainText.isEmpty) return SizedBox.shrink();

    final locals = AppLocalizations.of(context)!;
    final colors = M3ETheme.of(context).colorScheme;
    final style = M3ETheme.of(context).textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant);

    if (!widget.collapsible) {
      return DefaultTextStyle.merge(
        style: style,
        child: HtmlDescription(podcast: widget.podcast, offline: false),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final overflows = (TextPainter(
          text: TextSpan(text: _plainText, style: style),
          maxLines: _collapsedLines,
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
        )..layout(maxWidth: constraints.maxWidth)).didExceedMaxLines;

        return Column(
          crossAxisAlignment: .start,
          children: [
            AnimatedSize(
              duration: Duration(milliseconds: 250),
              curve: Curves.easeInOutCubic,
              alignment: .topCenter,
              child: _expanded
                  ? DefaultTextStyle.merge(
                      style: style,
                      child: HtmlDescription(podcast: widget.podcast, offline: false),
                    )
                  : GestureDetector(
                      onTap: overflows ? () => setState(() => _expanded = true) : null,
                      child: Text(_plainText, maxLines: _collapsedLines, overflow: .ellipsis, style: style),
                    ),
            ),
            if (overflows)
              M3EButton(
                style: .text,
                size: .xs,
                onPressed: () => setState(() => _expanded = !_expanded),
                child: Text(_expanded ? locals.showLess : locals.showMore),
              ),
          ],
        );
      },
    );
  }
}

class _PeopleRow extends StatelessWidget {
  static const double _avatarSize = 48;
  final Podcast podcast;

  const _PeopleRow({required this.podcast});

  @override
  Widget build(BuildContext context) {
    final people = podcast.people ?? [];
    if (people.isEmpty) return SizedBox.shrink();

    final colors = M3ETheme.of(context).colorScheme;
    final textTheme = M3ETheme.of(context).textTheme;

    return Padding(
      padding: .only(top: pu4),
      child: SizedBox(
        height: _avatarSize + pu8 + pu2,
        child: ListView.separated(
          scrollDirection: .horizontal,
          itemCount: people.length,
          separatorBuilder: (context, index) => Gap(pu3),
          itemBuilder: (context, index) {
            final person = people[index];
            final name = person.name ?? '';
            return Tooltip(
              message: [name, person.role].nonNulls.join(' · '),
              child: SizedBox(
                width: _avatarSize + pu6,
                child: Column(
                  spacing: pu,
                  children: [
                    Container(
                      width: _avatarSize,
                      height: _avatarSize,
                      clipBehavior: .hardEdge,
                      decoration: BoxDecoration(color: colors.secondaryContainer, shape: .circle),
                      child: person.imageEncrypted != null
                          ? CachedNetworkImage(
                              imageUrl: person.imageUrl,
                              cacheKey: person.image,
                              imageRenderMethodForWeb: .HttpGet,
                              fit: .cover,
                            )
                          : Center(
                              child: Text(
                                name.isEmpty ? '?' : name.substring(0, 1),
                                style: textTheme.titleMedium?.copyWith(color: colors.onSecondaryContainer),
                              ),
                            ),
                    ),
                    Text(name, maxLines: 1, overflow: .ellipsis, textAlign: .center, style: textTheme.labelSmall),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _EpisodesHeader extends StatefulWidget {
  final PodcastState state;

  const _EpisodesHeader({required this.state});

  @override
  State<_EpisodesHeader> createState() => _EpisodesHeaderState();
}

class _EpisodesHeaderState extends State<_EpisodesHeader> {
  late final _controller = TextEditingController(text: widget.state.searchQuery);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _openSearch() {
    context.read<PodcastCubit>().openSearch();
    // wait for the search spacer to be laid out so there is enough room to scroll
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToTop());
  }

  void _closeSearch() {
    FocusScope.of(context).unfocus();
    _controller.clear();
    context.read<PodcastCubit>().closeSearch();
  }

  /// Brings the search field right under the app bar so the results are visible above the keyboard.
  void _scrollToTop() {
    if (!mounted) return;
    final box = context.findRenderObject() as RenderBox?;
    final position = Scrollable.maybeOf(context)?.position;
    if (box == null || position == null) return;
    final target =
        RenderAbstractViewport.of(box).getOffsetToReveal(box, 0).offset - MediaQuery.paddingOf(context).top - pu2;
    position.animateTo(
      target.clamp(position.minScrollExtent, position.maxScrollExtent),
      duration: Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final locals = AppLocalizations.of(context)!;
    final colors = M3ETheme.of(context).colorScheme;
    final textTheme = M3ETheme.of(context).textTheme;
    final cubit = context.read<PodcastCubit>();

    return Row(
      spacing: pu2,
      children: [
        Expanded(
          child: AnimatedSwitcher(
            duration: Duration(milliseconds: 200),
            child: state.searching
                ? TextField(
                    key: ValueKey('search'),
                    controller: _controller,
                    autofocus: true,
                    onChanged: cubit.setSearchQuery,
                    textInputAction: .search,
                    decoration: InputDecoration(
                      hintText: locals.searchEpisodes,
                      isDense: true,
                      filled: true,
                      fillColor: colors.surfaceContainerHigh,
                      prefixIcon: Icon(M3EIcons.search),
                      suffixIcon: IconButton(
                        tooltip: locals.closeSearch,
                        icon: Icon(M3EIcons.close),
                        onPressed: _closeSearch,
                      ),
                      border: OutlineInputBorder(borderRadius: .circular(100), borderSide: BorderSide.none),
                    ),
                  )
                : Align(
                    key: ValueKey('title'),
                    alignment: .centerLeft,
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(text: locals.episodes),
                          TextSpan(
                            text: '  ${state.visibleEpisodes.length}',
                            style: TextStyle(color: colors.onSurfaceVariant),
                          ),
                        ],
                      ),
                      style: textTheme.titleLarge,
                    ),
                  ),
          ),
        ),
        if (!state.searching)
          M3EIconButton(
            variant: .standard,
            tooltip: locals.searchEpisodes,
            icon: Icon(M3EIcons.search),
            onPressed: _openSearch,
          ),
        // progress is not tracked for podcasts we're not subscribed to
        if (state.subscribed)
          FilterChip(label: Text(locals.unplayed), selected: state.unplayedOnly, onSelected: cubit.setUnplayedOnly),
        M3EIconButton(
          variant: .standard,
          tooltip: state.newestFirst ? locals.newestFirst : locals.oldestFirst,
          icon: Icon(state.newestFirst ? M3EIcons.arrow_downward : M3EIcons.arrow_upward),
          onPressed: cubit.toggleSortOrder,
        ),
      ],
    );
  }
}
