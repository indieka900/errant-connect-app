import 'package:errantconnect_mobile/core/widgets/status_badge.dart';

/// Maps a backend status string (task / payment / withdrawal) to a badge tone
/// so status colours stay consistent everywhere.
StatusTone toneForStatus(String? status) {
  switch (status?.toUpperCase()) {
    case 'COMPLETED':
    case 'APPROVED':
    case 'ACCEPTED':
    case 'RELEASED':
    case 'ACTIVE':
    case 'PAID':
      return StatusTone.success;
    case 'PENDING':
    case 'IN_PROGRESS':
    case 'SUBMITTED':
    case 'PROCESSING':
    case 'INITIATED':
    case 'ASSIGNED':
      return StatusTone.warning;
    case 'CANCELLED':
    case 'REJECTED':
    case 'FAILED':
    case 'DISPUTED':
    case 'EXPIRED':
      return StatusTone.error;
    case 'OPEN':
      return StatusTone.info;
    default:
      return StatusTone.neutral;
  }
}

/// Turns `IN_PROGRESS` into `In progress` for display.
String humanizeStatus(String? status) {
  if (status == null || status.isEmpty) return '';
  final words = status.replaceAll('_', ' ').toLowerCase().split(' ');
  return words
      .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
      .join(' ');
}
