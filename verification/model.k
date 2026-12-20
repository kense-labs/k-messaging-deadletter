import std;
import messaging_deadletter from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for att in 5 {
        for poison in 2 {
            for cap_ok in 2 {
                var dlq = messaging_deadletter::new_dlq(1);
                if cap_ok == 0 { dlq.archived = 1; }
                let before = dlq.archived;
                let r = messaging_deadletter::dead_letter(dlq, "m1", "fail", att, 3, poison == 1);
                let exp = (att >= 3 || poison == 1) && cap_ok == 1;
                let post = if exp {
                    r.rc == 0 && r.routed_to_dlq && dlq.archived == before + 1
                } else {
                    r.rc != 0 && !r.routed_to_dlq && dlq.archived == before
                };
                law(idx, exp, r.ok, post);
                idx += 1;
            }
        }
    }
}
