# k-codec-ubjson

K0280 · 通用二进制对象 · **v0.1.1** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

UBJSON 通用二进制 JSON 容器解析器，支持数组 [...] 与优化定型计数容器 [$type#count...]，校验元素边界与合法类型标记。

## 架构与安装

根门面 [`codec_ubjson.k`](codec_ubjson.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import codec_ubjson;`：

```sh
k add kense-labs/k-codec-ubjson --version "^0.1.1"
k lock
k audit
```

## 本地验证与版本演进

[实现](codec_ubjson.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：覆盖普通数组、优化计数数组、未知类型标记、负计数与截断载荷共 32 组样本。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
