namespace messaging_deadletter;
import std;
import .internal.messaging_deadletter_core;

struct DlqStore {
    archived:  i64 = 0,
    capacity:  i64 = 16,
    last_hash: u64 = 0,
}

struct DlqResult {
    ok:             bool = false,
    rc:             i64  = 0,
    routed_to_dlq:  bool = false,
    archived_count: i64  = 0,
}

inline fn new_dlq(capacity: i64) -> DlqStore {
    var cap = if capacity < 1 { 1 } else { capacity };
    return DlqStore { archived: 0, capacity: cap, last_hash: 0 };
}

inline fn deadletter_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "missing_message_id_or_reason"; }
    if rc == 2 { return "message_still_eligible_for_retry"; }
    if rc == 3 { return "deadletter_queue_full"; }
    return "unknown_deadletter_error";
}

inline fn dead_letter(
    dlq:         DlqStore&,
    msg_id:      const u8[:],
    reason:      const u8[:],
    attempts:    i64,
    max_retries: i64,
    poison_pill: bool,
) -> DlqResult {
    if msg_id.len == 0 || reason.len == 0 || attempts < 0 || max_retries < 1 {
        return DlqResult { ok: false, rc: 1, archived_count: dlq.archived, .. };
    }
    let eligible = attempts >= max_retries || poison_pill;
    if !eligible {
        return DlqResult { ok: false, rc: 2, routed_to_dlq: false, archived_count: dlq.archived };
    }
    if dlq.archived >= dlq.capacity {
        return DlqResult { ok: false, rc: 3, routed_to_dlq: false, archived_count: dlq.archived };
    }
    dlq.archived += 1;
    dlq.last_hash = messaging_deadletter_core::hash_msg(msg_id);
    return DlqResult { ok: true, rc: 0, routed_to_dlq: true, archived_count: dlq.archived };
}
