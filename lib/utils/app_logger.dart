import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';

/// Routes log lines through [debugPrint] instead of `print`, so output is
/// throttled rather than dropped when many lines are emitted at once.
class DebugPrintOutput extends LogOutput {
  @override
  void output(OutputEvent event) {
    for (final line in event.lines) {
      debugPrint(line);
    }
  }
}

// Shared central logger: debug level in debug builds, warning and above in
// release and profile builds. The filter keys off kDebugMode (not
// kReleaseMode) because DevelopmentFilter only logs inside an assert, so it
// would drop every message in profile builds where asserts are disabled.
final Logger appLogger = Logger(
  filter: kDebugMode ? DevelopmentFilter() : ProductionFilter(),
  level: kDebugMode ? Level.debug : Level.warning,
  printer: PrettyPrinter(),
  output: DebugPrintOutput(),
);
