# 失败消息归档接口草案

建议导入名为 `messaging_deadletter`。以下为讨论用伪签名，未承诺 K ABI。

```text
dead_letter(input, options) -> Result
deadletter_diagnostic(error) -> Diagnostic
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 主题与带编号消息，首个夹具使用「为失败消息归档构造最小有效主题与带编号消息，调用 dead_letter。对照组覆盖模拟代理投递三条记录后重连」 |
| 成功 | 返回投递回执或位点，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。确认失败不得无声推进位点 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
