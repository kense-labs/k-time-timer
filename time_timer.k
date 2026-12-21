namespace time_timer;
import std;
struct Event { id: i64 = 0, due_ms: i64 = 0 }
struct Queue { last: i64 = 0, heap: Event[>..] = [] }
inline fn timer_diagnostic(rc: i64) -> const u8[:] { if rc == 0 { return "ok"; } if rc == 1 { return "invalid time or delay"; } if rc == 2 { return "ticket overflow"; } return "not ready or absent"; }
inline fn earlier(a: Event, b: Event) -> bool { return a.due_ms < b.due_ms || (a.due_ms == b.due_ms && a.id < b.id); }
inline fn up(q: Queue&, index: i64) {
    if index < 0 || index >= q.heap.len { return; }
    var i = index;
    while i > 0 && i < q.heap.len {
        let parent = (i - 1) >> 1;
        if parent < 0 || parent >= q.heap.len || !earlier(q.heap[i], q.heap[parent]) { break; }
        let tmp = q.heap[i]; q.heap[i] = q.heap[parent]; q.heap[parent] = tmp; i = parent;
    }
}
inline fn schedule_timer(q: Queue&, now_ms: i64, delay_ms: i64, ticket: i64&) -> i64 {
    if now_ms < -62135596800000 || now_ms > 253402300799999 || delay_ms < 0 || delay_ms > 253402300799999 - now_ms { return 1; }
    if q.last == 9223372036854775807 { return 2; }
    q.last += 1; q.heap.push(Event { id: q.last, due_ms: now_ms + delay_ms }); up(q, q.heap.len - 1); ticket = q.last; return 0;
}
inline fn erase(q: Queue&, index: i64) {
    if index < 0 || index >= q.heap.len { return; }
    let tail = q.heap[q.heap.len - 1]; q.heap.pop(); if index == q.heap.len { return; }
    q.heap[index] = tail;
    if index > 0 {
        let par = (index - 1) >> 1;
        if par >= 0 && par < q.heap.len && earlier(tail, q.heap[par]) { up(q, index); return; }
    }
    var i = index;
    while i >= 0 && i < q.heap.len {
        var child = (i << 1) + 1;
        if child >= q.heap.len { break; }
        if child + 1 < q.heap.len && earlier(q.heap[child + 1], q.heap[child]) { child += 1; }
        if child < 0 || child >= q.heap.len || !earlier(q.heap[child], q.heap[i]) { break; }
        let tmp = q.heap[i]; q.heap[i] = q.heap[child]; q.heap[child] = tmp; i = child;
    }
}
inline fn cancel(q: Queue&, id: i64) -> bool { for j in q.heap.len { if q.heap[j].id == id { erase(q, j); return true; } } return false; }
inline fn take_due(q: Queue&, now_ms: i64, out: Event&) -> i64 {
    if now_ms < -62135596800000 || now_ms > 253402300799999 { return 1; }
    if q.heap.len == 0 || q.heap[0].due_ms > now_ms { return 3; }
    let event = q.heap[0]; erase(q, 0); out.id = event.id; out.due_ms = event.due_ms; return 0;
}
