# 有限域契约验证

- 实现提交 `192697085af79dbda76012fb14e025b2065252d6`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为调用方传入 UTC 毫秒的单线程最小堆定时器队列，按到期时间及入队编号依次取出，支持按编号取消。限制在公历 1–9999 年，拒绝负延迟与编号溢出。未实现后台线程、重复触发和持久化。
- [独立判据及枚举](model.k) 生成 320 个观察值，期望为真的有 284 个，为假的有 36 个。
- 输入边界为三个延迟分别为 0–3 毫秒，五个固定观察时刻，用线性扫描找首个到期事件，逐项取消核对剩余成员。端到端另测跨年、闰日、溢出、隔离和 100 项队列取消后有序排空。
- 契约文件 SHA-256 为 `48ad09759aa9dafeb6a246ca2d5c82781b58aa2729f47e3185b9b0cd34a6689e`。

## 结果

```text
states: 639 generated, 320 distinct, 0 left on queue, depth 2
actions (times enabled): Done=319 Evaluate=319
VERDICT: PASS
states: 641 generated, 321 distinct, 0 left on queue, depth 2
actions (times enabled): Done=320 Evaluate=320
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `due_ms > now_ms` 改为 `due_ms >= now_ms` 后，第 0 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
