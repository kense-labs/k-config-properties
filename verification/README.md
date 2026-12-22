# 有限域契约验证

- 实现提交 `da7e2c201c0d09d5a69b0e3622bb33e4d5a1f134`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为Java .properties 键值属性文件解析，支持 #/! 注释、=/:/空格分隔、转义还原与同层重复键检测（附行号）。
- [独立判据及枚举](model.k) 生成 33 个观察值，期望为真的有 3 个，为假的有 30 个。
- 输入边界为覆盖空行、注释、转义序列、同层重复键、缺失键、非法转义与容量上限共 32 组样本。
- 契约文件 SHA-256 为 `cd1635d70e586294ad3b6b952fbca9155cde54143a59365cb1c4ec1e05680843`。

## 结果

```text
states: 65 generated, 33 distinct, 0 left on queue, depth 2
actions (times enabled): Done=32 Evaluate=32
VERDICT: PASS
states: 67 generated, 34 distinct, 0 left on queue, depth 2
actions (times enabled): Done=33 Evaluate=33
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if dup >= 0 {` 改为 `if dup > 999 {` 后，第 1 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
