/// Limits prompts without interpreting immobility as a medical measurement.
class ReminderPolicy {
  ReminderPolicy({this.day = '', this.sent = 0, this.unanswered = 0});
  String day;
  int sent;
  int unanswered;
  String _key(DateTime now) => '${now.year}-${now.month}-${now.day}';
  void _rollDay(DateTime now) {
    if (day != _key(now)) {
      day = _key(now);
      sent = 0;
      unanswered = 0;
    }
  }

  bool canNotify(DateTime now) {
    _rollDay(now);
    return sent < 4 && unanswered < 2;
  }

  void record(DateTime now) {
    _rollDay(now);
    sent++;
    unanswered++;
  }

  void acknowledge() {
    unanswered = 0;
  }
}
