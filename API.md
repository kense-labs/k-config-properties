# 键值属性文件接口草案

建议导入名为 `config_properties`。以下为讨论用伪签名，未承诺 K ABI。

```text
parse_properties(p, input, max_entries) -> i64
has_key(p, key) -> bool
get_value(p, key) -> const u8[:]
get_or_default(p, key, fallback) -> const u8[:]
set_property(p, key, value) -> i64
format_properties(p, out) -> i64
properties_diagnostic(error) -> Diagnostic
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 配置层与字段声明，首个夹具使用「为键值属性文件构造最小有效配置层与字段声明，调用 parse_properties。对照组覆盖默认值、空文件和显式覆盖」 |
| 成功 | 返回配置结果及来源，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。同层冲突返回键路径 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
