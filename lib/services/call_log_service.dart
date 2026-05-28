import 'package:call_log/call_log.dart';

class CallLogService {
  Future<List<CallLogEntry>> getRecentCalls() async {
    // Get calls from the last 7 days
    var now = DateTime.now();
    var from = now.subtract(const Duration(days: 7));
    
    Iterable<CallLogEntry> entries = await CallLog.query(
      dateFrom: from.millisecondsSinceEpoch,
    );
    
    return entries.toList();
  }
}
