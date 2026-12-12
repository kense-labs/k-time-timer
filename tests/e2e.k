import std;
import time_timer from "..";
fn main() {
    var q = time_timer::Queue { .. }; var id = 0; var e = time_timer::Event { .. };
    assert(time_timer::schedule_timer(q, -1, 1, id) == 0 && id == 1);
    assert(time_timer::schedule_timer(q, 951782399999, 1, id) == 0 && id == 2);
    assert(time_timer::timer_diagnostic(time_timer::schedule_timer(q, 1, 9223372036854775807, id)) == "invalid time or delay" && id == 2 && q.heap.len == 2);
    assert(time_timer::take_due(q, -1, e) == 3 && e.id == 0);
    assert(time_timer::take_due(q, 0, e) == 0 && e.id == 1 && e.due_ms == 0);
    assert(time_timer::take_due(q, 951782400000, e) == 0 && e.id == 2);
    var b = time_timer::Queue { .. };
    for i in 100 { assert(time_timer::schedule_timer(b, -1, (i * 37) % 11, id) == 0); }
    for j in 25 { assert(time_timer::cancel(b, j * 4 + 1) && !time_timer::cancel(b, j * 4 + 1)); }
    var prev = -2; var prior = 0;
    for j in 75 { assert(time_timer::take_due(b, 20, e) == 0 && (e.id - 1) % 4 != 0 && (e.due_ms > prev || (e.due_ms == prev && e.id > prior))); prev = e.due_ms; prior = e.id; }
    assert(time_timer::take_due(b, 20, e) == 3 && q.last == 2);
    q.last = 9223372036854775807; assert(time_timer::schedule_timer(q, 0, 0, id) == 2 && q.heap.len == 0);
    print("E2E OK");
}
