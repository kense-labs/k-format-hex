# 有限域契约验证

- 实现提交 `bd1b80fff03e5dbdf7eca17d7d34560c4bdce94c`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为按 https://www.rfc-editor.org/rfc/rfc4648 实现十六进制大小写输出与混合大小写输入，可选跳过 CR、LF、CRLF。拒绝奇数位、非法字符和填充。返回一基行列，不接受前缀和空格。
- [独立判据及枚举](model.k) 生成 768 个观察值，期望为真的有 512 个，为假的有 256 个。
- 输入边界为全部 256 个字节以商余数生成独立预期，分别测试连续、跨换行及非法低位输入，核对失败保留和行列。另测 foobar、奇数位、UTF-8、分隔符、零字节及往返。
- 契约文件 SHA-256 为 `201c0d7a2a607594e37744b9ca3cb760a90137c2d8fbc2a352c22cb2787cc379`。

## 结果

```text
states: 1535 generated, 768 distinct, 0 left on queue, depth 2
actions (times enabled): Done=767 Evaluate=767
VERDICT: PASS
states: 1537 generated, 769 distinct, 0 left on queue, depth 2
actions (times enabled): Done=768 Evaluate=768
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `4, 2, false, true, wrapped` 改为 `4, 2, false, true, false` 后，第 1 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
