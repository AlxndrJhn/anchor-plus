import 'dart:async';

import '../logging/app_logger.dart';
import '../logging/log_tags.dart';

typedef AppSyncRequester = Future<void> Function();

AppSyncRequester? _appSyncRequester;

/// The sync runs in the zone it's registered from, not the one it's asked for
/// in: drift ties a transaction to its zone, so a sync asked for inside one
/// would go on using it after it closed, and fail.
void registerAppSyncRequester(AppSyncRequester? requester) {
  _appSyncRequester = requester == null
      ? null
      : Zone.current.bindCallback(requester);
}

Future<void> requestAppSync({String trigger = 'unknown'}) async {
  final requester = _appSyncRequester;
  if (requester == null) {
    AppLogger.instance.debug(
      LogTags.sync,
      'requestAppSync($trigger): no requester registered, skipping',
    );
    return;
  }
  AppLogger.instance.info(LogTags.sync, 'requestAppSync($trigger)');
  await requester();
}

void scheduleAppSync({String trigger = 'unknown'}) {
  final requester = _appSyncRequester;
  if (requester == null) {
    AppLogger.instance.debug(
      LogTags.sync,
      'scheduleAppSync($trigger): no requester registered, skipping',
    );
    return;
  }
  AppLogger.instance.info(LogTags.sync, 'scheduleAppSync($trigger)');
  requester();
}
