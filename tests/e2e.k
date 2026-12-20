import std;
import messaging_deadletter from "..";

fn main() {
    // 01: route exhausted message and poison pill to DLQ
    var dlq = messaging_deadletter::new_dlq(2);
    let r1 = messaging_deadletter::dead_letter(dlq, "m1", "timeout", 3, 3, false);
    assert(r1.ok && r1.routed_to_dlq && r1.archived_count == 1);
    let r2 = messaging_deadletter::dead_letter(dlq, "m2", "bad_schema", 1, 5, true);
    assert(r2.ok && r2.routed_to_dlq && r2.archived_count == 2);

    // 02: diagnostics for full DLQ, still retryable, missing reason
    let e1 = messaging_deadletter::dead_letter(dlq, "m3", "err", 5, 3, false);
    assert(!e1.ok && e1.rc == 3 && messaging_deadletter::deadletter_diagnostic(e1.rc) == "deadletter_queue_full");
    var dlq2 = messaging_deadletter::new_dlq(4);
    let e2 = messaging_deadletter::dead_letter(dlq2, "m4", "temp", 2, 3, false);
    assert(!e2.ok && e2.rc == 2 && messaging_deadletter::deadletter_diagnostic(e2.rc) == "message_still_eligible_for_retry");
    let e3 = messaging_deadletter::dead_letter(dlq2, "m4", "", 3, 3, false);
    assert(!e3.ok && e3.rc == 1 && messaging_deadletter::deadletter_diagnostic(e3.rc) == "missing_message_id_or_reason");

    // 03: isolated replay
    assert(dlq2.archived == 0);
    // diagnostic coverage
    assert(messaging_deadletter::deadletter_diagnostic(0) == "ok");
    assert(messaging_deadletter::deadletter_diagnostic(1) == "missing_message_id_or_reason");
    assert(messaging_deadletter::deadletter_diagnostic(2) == "message_still_eligible_for_retry");
    assert(messaging_deadletter::deadletter_diagnostic(3) == "deadletter_queue_full");
    assert(messaging_deadletter::deadletter_diagnostic(99) == "unknown_deadletter_error");
    assert(messaging_deadletter::deadletter_diagnostic(-1) == "unknown_deadletter_error");
    print("E2E OK");
}
