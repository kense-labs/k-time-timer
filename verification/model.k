import std;
import time_timer from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    var k = 0; for a in 4 { for b in 4 { for c in 4 { for now in 5 {
        var q = time_timer::Queue { .. }; var id = 0; let delays = [a, b, c]; var winner = 0; var due = 9;
        for j in 3 { let rc = time_timer::schedule_timer(q, -1, delays[j], id); if rc != 0 { id = -1; }
            if delays[j] < due && delays[j] <= now { winner = j + 1; due = delays[j]; } }
        var e = time_timer::Event { .. }; let rc = time_timer::take_due(q, now - 1, e); let want = winner != 0;
        var ok = rc == 3 && e.id == 0 && q.heap.len == 3;
        if want { ok = e.id == winner && e.due_ms == due - 1 && q.heap.len == 2; }
        for j in 3 { let found = time_timer::cancel(q, j + 1); if found == (j + 1 == winner) { ok = false; } }
        law(k, want, rc == 0, ok && id == 3 && q.heap.len == 0); k += 1;
    } } } }
}
