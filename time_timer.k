namespace time_timer;
import std;
struct Event { id: i64 = 0, due_ms: i64 = 0 }
struct Queue { last: i64 = 0, heap: Event[>..] = [] }
fn timer_diagnostic(rc: i64) -> const u8[:] { if rc == 0 { return "ok"; } if rc == 1 { return "invalid time or delay"; } if rc == 2 { return "ticket overflow"; } return "not ready or absent"; }
fn earlier(a: Event, b: Event) -> bool { return a.due_ms < b.due_ms || (a.due_ms == b.due_ms && a.id < b.id); }
fn up(q: Queue&, index: i64) {
    if index < 0 || index >= q.heap.len { return; }
    var i = index; while i > 0 { let parent = (i - 1) / 2; if !earlier(q.heap[i], q.heap[parent]) { break; }
        let tmp = q.heap[i]; q.heap[i] = q.heap[parent]; q.heap[parent] = tmp; i = parent; }
}
fn schedule_timer(q: Queue&, now_ms: i64, delay_ms: i64, ticket: i64&) -> i64 {
    if now_ms < -62135596800000 || now_ms > 253402300799999 || delay_ms < 0 || delay_ms > 253402300799999 - now_ms { return 1; }
    if q.last == 9223372036854775807 { return 2; }
    q.last += 1; q.heap.push(Event { id: q.last, due_ms: now_ms + delay_ms }); up(q, q.heap.len - 1); ticket = q.last; return 0;
}
fn erase(q: Queue&, index: i64) {
    if index < 0 || index >= q.heap.len { return; }
    let tail = q.heap[q.heap.len - 1]; q.heap.pop(); if index == q.heap.len { return; }
    q.heap[index] = tail;
    if index > 0 && earlier(tail, q.heap[(index - 1) / 2]) { up(q, index); return; }
    var i = index;
    while 2 * i + 1 < q.heap.len { var child = 2 * i + 1;
        if child + 1 < q.heap.len && earlier(q.heap[child + 1], q.heap[child]) { child += 1; }
        if !earlier(q.heap[child], q.heap[i]) { break; }
        let tmp = q.heap[i]; q.heap[i] = q.heap[child]; q.heap[child] = tmp; i = child;
    }
}
fn cancel(q: Queue&, id: i64) -> bool { for j in q.heap.len { if q.heap[j].id == id { erase(q, j); return true; } } return false; }
fn take_due(q: Queue&, now_ms: i64, out: Event&) -> i64 {
    if now_ms < -62135596800000 || now_ms > 253402300799999 { return 1; }
    if q.heap.len == 0 || q.heap[0].due_ms > now_ms { return 3; }
    let event = q.heap[0]; erase(q, 0); out.id = event.id; out.due_ms = event.due_ms; return 0;
}
