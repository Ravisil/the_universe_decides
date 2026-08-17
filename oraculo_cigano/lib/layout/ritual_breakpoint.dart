import 'package:flutter/widgets.dart';

/// Smallest width that stops being a hand-held column.
const double kMediumMinWidth = 600;

/// Smallest width that fits a spread beside a reading panel.
const double kExpandedMinWidth = 1024;

/// Bands come from the window width, never from the platform, so a narrow
/// browser window and a phone get the identical layout.
enum RitualBand { compact, medium, expanded }

extension RitualBandQueries on RitualBand {
  bool get isCompact => this == RitualBand.compact;
  bool get isMedium => this == RitualBand.medium;
  bool get isExpanded => this == RitualBand.expanded;
}

RitualBand ritualBandForWidth(double width) {
  if (width >= kExpandedMinWidth) return RitualBand.expanded;
  if (width >= kMediumMinWidth) return RitualBand.medium;
  return RitualBand.compact;
}

RitualBand ritualBandOf(BuildContext context) =>
    ritualBandForWidth(MediaQuery.sizeOf(context).width);

/// How many cards fit per row for a spread that prefers [preferred] columns.
int columnsForBand(RitualBand band, int preferred) => switch (band) {
  RitualBand.compact => preferred > 3 ? 3 : preferred,
  RitualBand.medium => preferred > 4 ? 4 : preferred + 1,
  RitualBand.expanded => preferred > 5 ? 5 : preferred + 2,
};
