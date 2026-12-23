/// The page's events that are said in one toast.
library;

import '../json.dart';
import 'picker_toast.dart';

/// The toast for `evt picker.notice { message, tone }`, or null without a
/// message. The words are the page's; a tone this SDK does not know is
/// neutral.
SeatLayerPickerToast? seatLayerNoticeToast(Object? payload) {
  final message = jStr(jGet(payload, 'message'))?.trim() ?? '';
  if (message.isEmpty) return null;
  return SeatLayerPickerToast(
    message,
    tone: switch (jStr(jGet(payload, 'tone'))) {
      'success' => SeatLayerPickerToastTone.success,
      'warning' => SeatLayerPickerToastTone.warning,
      _ => SeatLayerPickerToastTone.neutral,
    },
  );
}
