# k-etl-binlog

K0746 · 数据库变更日志 · **v0.1.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

数据库 Binlog 二进制事件解析器，校验 0xFE 帧头、事件类型(1=WRITE/2=UPDATE/3=DELETE)、载荷长度与校验和。

## 架构与安装

根门面 [`etl_binlog.k`](etl_binlog.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import etl_binlog;`：

```sh
k add kense-labs/k-etl-binlog --version "^0.1.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](etl_binlog.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：魔数 0..1、事件类型 0..4 与校验和有效位 0..1 共 24 组 Binlog 帧解析。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
