# k-time-timer

K0049 · 定时器队列 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

调用方传入 UTC 毫秒的单线程最小堆定时器队列，按到期时间及入队编号依次取出，支持按编号取消。限制在公历 1–9999 年，拒绝负延迟与编号溢出。未实现后台线程、重复触发和持久化。

## 架构与安装

公开接口与实现位于 [`time_timer.k`](time_timer.k)。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import time_timer;`：

```sh
k add kense-labs/k-time-timer --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](time_timer.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：三个延迟分别为 0–3 毫秒，五个固定观察时刻，用线性扫描找首个到期事件，逐项取消核对剩余成员。端到端另测跨年、闰日、溢出、隔离和 100 项队列取消后有序排空。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
