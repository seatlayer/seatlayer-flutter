/// What the picker draws of a ticket offer: its mark, its badge, and the
/// banner over the prices.
library;

import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show internal;
import 'package:flutter/material.dart';

import 'picker_a11y.dart';
import 'picker_internal.dart';
import 'picker_motion.dart';
import 'picker_offer.dart';
import 'picker_seat_icons.dart';
import 'picker_tokens.g.dart';
import 'seat_layer_picker_scope.dart';
import 'seat_layer_picker_theme.dart';

/// The mark of an offer: a ticket tag in [color], or the early bird's orange
/// tag with a percent sign.
///
/// It says nothing to a screen reader. Whoever places it reads out the offer's
/// name.
@internal
class SeatLayerOfferMark extends StatelessWidget {
  /// Creates the mark.
  const SeatLayerOfferMark({
    super.key,
    required this.earlyBird,
    required this.color,
    this.size = SeatLayerSizeTokens.offerMarkSize,
  });

  /// Whether to draw the early bird's own mark.
  final bool earlyBird;

  /// The ink of an ordinary offer's tag.
  final Color color;

  /// The drawn box.
  final double size;

  @override
  Widget build(BuildContext context) {
    final dark = seatLayerPickerThemeOf(context).brightness == Brightness.dark;
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size.square(size),
        painter: _OfferMarkPainter(
          earlyBird: earlyBird,
          color: color,
          from: dark
              ? SeatLayerDarkTokens.offerGoldDeep
              : SeatLayerLightTokens.offerGoldDeep,
          to: dark
              ? SeatLayerDarkTokens.offerGold
              : SeatLayerLightTokens.offerGold,
        ),
      ),
    );
  }
}

/// The web picker's own drawings, in their own boxes: 24 for the tag, 32 for
/// the early bird's.
final Path _tag = seatLayerParseSvgPath(
  'M20.6 13.6 13.7 20.5a2 2 0 0 1-2.8 0L3.5 13.1A2 2 0 0 1 3 11.7V4h7.7'
  'a2 2 0 0 1 1.4.6l8.5 8.5a.7.7 0 0 1 0 .5Z',
)..addOval(Rect.fromCircle(center: const Offset(7.5, 8.5), radius: 1));

final Path _earlyBird = seatLayerParseSvgPath(
  'M16 22.751a1.071 1.071 0 1 0 0-2.142 1.071 1.071 0 0 0 0 2.142Z'
  'M16 11.39a1.071 1.071 0 1 0 0-2.141 1.071 1.071 0 0 0 0 2.141Z'
  'M31.137.863A2.928 2.928 0 0 0 29.054 0H17.836c-.787 0-1.527.307-2.083.863'
  'L.863 15.753A2.93 2.93 0 0 0 0 17.836c0 .787.307 1.527.863 2.083'
  'l11.218 11.218A2.927 2.927 0 0 0 14.164 32c.787 0 1.527-.307 2.083-.863'
  'l14.89-14.89A2.928 2.928 0 0 0 32 14.164V2.946c0-.788-.307-1.527-.863-2.083Z'
  'M16 7.374a2.946 2.946 0 1 1 0 5.891 2.946 2.946 0 0 1 0-5.891Z'
  'm0 17.252a2.946 2.946 0 1 1 0-5.891 2.946 2.946 0 0 1 0 5.891Z'
  'm6.025-7.689H9.975a.938.938 0 0 1 0-1.875h12.05a.938.938 0 0 1 0 1.875Z'
  'm4.017-10.041a.938.938 0 1 1 0-1.875.938.938 0 0 1 0 1.875Z',
);

class _OfferMarkPainter extends CustomPainter {
  const _OfferMarkPainter({
    required this.earlyBird,
    required this.color,
    required this.from,
    required this.to,
  });

  final bool earlyBird;
  final Color color;
  final Color from;
  final Color to;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.shortestSide / (earlyBird ? 32 : 24));
    if (earlyBird) {
      canvas.drawPath(
        _earlyBird,
        Paint()
          ..shader = ui.Gradient.linear(
            const Offset(29.492, 0),
            const Offset(20.028, 36.183),
            <Color>[from, to],
          ),
      );
    } else {
      canvas.drawPath(
        _tag,
        Paint()
          ..style = PaintingStyle.stroke
          ..color = color
          ..strokeWidth = 1.8
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _OfferMarkPainter old) =>
      old.earlyBird != earlyBird ||
      old.color != color ||
      old.from != from ||
      old.to != to;
}

/// The mark and the name of an offer in one line, where it says that a price is
/// on offer.
@internal
class SeatLayerOfferBadge extends StatelessWidget {
  /// Creates the badge.
  const SeatLayerOfferBadge({
    super.key,
    required this.name,
    required this.earlyBird,
    required this.color,
  });

  /// The offer's name.
  final String name;

  /// Whether to draw the early bird's own mark.
  final bool earlyBird;

  /// The ink of the name and of an ordinary offer's tag.
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          SeatLayerOfferMark(earlyBird: earlyBird, color: color, size: 13),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              name,
              style: TextStyle(
                color: color,
                fontSize: 11,
                height: 1.3,
                fontWeight: seatLayerBoldWeight(context, FontWeight.w700),
                fontFamily: seatLayerPickerThemeOf(context).fontFamily,
              ),
            ),
          ),
        ],
      );
}

/// The banner of the ticket offer that runs, or of the next one: its name, its
/// price, how many tickets are left and when it ends.
///
/// Draws nothing while the event has no offer, so it can be placed
/// unconditionally. The words are the page's.
class SeatLayerPickerOfferBanner extends StatefulWidget {
  /// Creates the banner. [margin] stands around it only while it is drawn.
  const SeatLayerPickerOfferBanner({super.key, this.margin = EdgeInsets.zero});

  /// The room around the banner.
  final EdgeInsetsGeometry margin;

  @override
  State<SeatLayerPickerOfferBanner> createState() =>
      _SeatLayerPickerOfferBannerState();
}

class _SeatLayerPickerOfferBannerState
    extends State<SeatLayerPickerOfferBanner> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final offer = SeatLayerPickerScope.stateOf(context).offer;
    if (offer == null) return const SizedBox.shrink();
    final theme = seatLayerPickerThemeOf(context);
    final dark = theme.brightness == Brightness.dark;
    final gold =
        dark ? SeatLayerDarkTokens.offerGold : SeatLayerLightTokens.offerGold;
    // The gold is mixed into the page's own ground on light: into the grey of a
    // card it turns muddy.
    Color golden(double part) => Color.alphaBlend(
          pickerAlpha(gold, part),
          dark ? theme.surface : theme.background,
        );
    final ground = offer.earlyBird
        ? golden(.14)
        : Color.alphaBlend(pickerAlpha(theme.accent, .08), theme.surface);
    final ink =
        seatLayerAccentTextFor(theme.accent, ground, ground, theme.text);
    final radius = BorderRadius.circular(SeatLayerRadiusTokens.peekButton);
    return Padding(
      padding: widget.margin,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: offer.earlyBird ? null : ground,
          gradient: offer.earlyBird
              ? LinearGradient(
                  begin: AlignmentDirectional.topStart,
                  end: AlignmentDirectional.bottomEnd,
                  colors: <Color>[ground, golden(.04)],
                )
              : null,
          borderRadius: radius,
          border: Border.all(
            color: offer.earlyBird
                ? golden(.58)
                : Color.alphaBlend(
                    pickerAlpha(theme.accent, .34), theme.divider),
          ),
        ),
        child: offer.kicker == null
            ? _short(context, theme, offer, ink)
            : _whole(context, theme, offer, ink),
      ),
    );
  }

  /// An offer on some ticket types: its name, and its end at the other side.
  Widget _short(
    BuildContext context,
    SeatLayerResolvedPickerTheme theme,
    SeatLayerTicketOffer offer,
    Color ink,
  ) =>
      Semantics(
        container: true,
        label: _spoken(offer),
        child: ExcludeSemantics(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 2,
              children: <Widget>[
                _name(context, theme, offer, ink),
                if (offer.line.isNotEmpty) _line(theme, offer),
              ],
            ),
          ),
        ),
      );

  Widget _whole(
    BuildContext context,
    SeatLayerResolvedPickerTheme theme,
    SeatLayerTicketOffer offer,
    Color ink,
  ) {
    final detail = offer.detail;
    const pad = SeatLayerSizeTokens.offerPad;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: Semantics(
                container: true,
                label: _spoken(offer),
                child: ExcludeSemantics(
                  child: Padding(
                    padding: EdgeInsetsDirectional.fromSTEB(
                        pad, pad, detail == null ? pad : 0, pad),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          offer.kicker!,
                          style: TextStyle(
                            color: ink,
                            fontSize: 11,
                            height: 1.3,
                            fontWeight:
                                seatLayerBoldWeight(context, FontWeight.w700),
                            fontFamily: theme.fontFamily,
                          ),
                        ),
                        const SizedBox(height: 3),
                        _name(context, theme, offer, ink),
                        if (offer.line.isNotEmpty) ...<Widget>[
                          const SizedBox(height: 3),
                          _line(theme, offer),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (detail != null) _info(theme, offer),
          ],
        ),
        if (detail != null)
          AnimatedSize(
            duration: SeatLayerPickerMotion.of(
              context,
              SeatLayerPickerMotion.crossfade,
            ),
            alignment: Alignment.topCenter,
            child: _open
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(pad, 0, pad, pad),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        border: Border(top: BorderSide(color: theme.divider)),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.only(top: 9),
                        child: Text(
                          detail,
                          style: TextStyle(
                            color: theme.mutedText,
                            fontSize: 12,
                            height: 1.4,
                            fontFamily: theme.fontFamily,
                          ),
                        ),
                      ),
                    ),
                  )
                : const SizedBox(width: double.infinity),
          ),
      ],
    );
  }

  Widget _info(
          SeatLayerResolvedPickerTheme theme, SeatLayerTicketOffer offer) =>
      Semantics(
        container: true,
        button: true,
        expanded: _open,
        label: offer.detailLabel ?? offer.name,
        onTap: _toggle,
        child: ExcludeSemantics(
          child: InkResponse(
            onTap: _toggle,
            radius: SeatLayerSizeTokens.minimumHitTarget / 2,
            child: SizedBox.square(
              dimension: SeatLayerSizeTokens.minimumHitTarget,
              child: Icon(
                _open ? Icons.info_rounded : Icons.info_outline_rounded,
                size: 18,
                color: _open ? theme.text : theme.mutedText,
              ),
            ),
          ),
        ),
      );

  void _toggle() => setState(() => _open = !_open);

  Widget _name(
    BuildContext context,
    SeatLayerResolvedPickerTheme theme,
    SeatLayerTicketOffer offer,
    Color ink,
  ) =>
      Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          SeatLayerOfferMark(
            earlyBird: offer.earlyBird,
            color: ink,
            size: offer.earlyBird
                ? SeatLayerSizeTokens.offerMarkLargeSize
                : SeatLayerSizeTokens.offerMarkSize,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              offer.name,
              style: TextStyle(
                color: theme.text,
                fontSize: 14,
                height: 1.3,
                fontWeight: seatLayerBoldWeight(context, FontWeight.w800),
                fontFamily: theme.fontFamily,
              ),
            ),
          ),
        ],
      );

  Widget _line(
          SeatLayerResolvedPickerTheme theme, SeatLayerTicketOffer offer) =>
      Text(
        offer.line,
        style: TextStyle(
          color: theme.mutedText,
          fontSize: 12,
          height: 1.35,
          fontFamily: theme.fontFamily,
          fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
        ),
      );

  static String _spoken(SeatLayerTicketOffer offer) => <String>[
        if (offer.kicker case final kicker?) kicker,
        offer.name,
        if (offer.line.isNotEmpty) offer.line,
      ].join(', ');
}
