# k-time-timer

K0049 · 定时器队列 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

调用方传入 UTC 毫秒的单线程最小堆定时器队列，按到期时间及入队编号依次取出，支持按编号取消。限制在公历 1–9999 年，拒绝负延迟与编号溢出。未实现后台线程、重复触发和持久化。

## 使用与验证

在消费项目运行 `k add kense-labs/k-time-timer` 和 `k lock`，然后在源码中使用 `import time_timer;`。

[实现](time_timer.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

三个延迟分别为 0–3 毫秒，五个固定观察时刻，用线性扫描找首个到期事件，逐项取消核对剩余成员。端到端另测跨年、闰日、溢出、隔离和 100 项队列取消后有序排空。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
