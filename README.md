# k-format-hex

K0344 · 十六进制编解码 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

按 https://www.rfc-editor.org/rfc/rfc4648 实现十六进制大小写输出与混合大小写输入，可选跳过 CR、LF、CRLF。拒绝奇数位、非法字符和填充。返回一基行列，不接受前缀和空格。

## 使用与验证

在消费项目运行 `k add kense-labs/k-format-hex` 和 `k lock`，然后在源码中使用 `import format_hex;`。

[实现](format_hex.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

全部 256 个字节以商余数生成独立预期，分别测试连续、跨换行及非法低位输入，核对失败保留和行列。另测 foobar、奇数位、UTF-8、分隔符、零字节及往返。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
