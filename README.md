# k-format-hex

K0344 · 十六进制编解码 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

按 https://www.rfc-editor.org/rfc/rfc4648 实现十六进制大小写输出与混合大小写输入，可选跳过 CR、LF、CRLF。拒绝奇数位、非法字符和填充。返回一基行列，不接受前缀和空格。

## 架构与安装

根门面 [`format_hex.k`](format_hex.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import format_hex;`：

```sh
k add kense-labs/k-format-hex --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](format_hex.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：全部 256 个字节以商余数生成独立预期，分别测试连续、跨换行及非法低位输入，核对失败保留和行列。另测 foobar、奇数位、UTF-8、分隔符、零字节及往返。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
