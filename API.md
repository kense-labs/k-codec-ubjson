# 通用二进制对象接口草案

建议导入名为 `codec_ubjson`。以下为讨论用伪签名，未承诺 K ABI。

```text
read_container(buf: const u8[:], out: UbContainer&) -> i64
scalar_width(marker: u8) -> i64
write_optimized_array(elem_type: u8, count: i64, payload: const u8[:], out: u8[>..]&) -> bool
write_u8_array(data: const u8[:], out: u8[>..]&) -> bool
write_bool_array(vals: const bool[:], out: u8[>..]&)
optimized_payload_slice(buf: const u8[:], c: const UbContainer&) -> const u8[:]
ubjson_diagnostic(rc: i64) -> const u8[:]
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 模式与二进制片段，首个夹具使用「为通用二进制对象构造最小有效模式与二进制片段，调用 read_container。对照组覆盖空记录、未知字段和多字节整数」 |
| 成功 | 返回类型值与偏移，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。截断输入不得越界读取 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
