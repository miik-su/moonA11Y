# MoonA11y

MoonBit 原生静态无障碍分析工具库，提供 HTML5 输入、名称与描述计算、
ARIA 校验、21 条内置规则、自定义规则、显式颜色对比度和文本/JSON 报告。
静态检测不能证明网站符合 WCAG，也不能替代人工与辅助技术测试。

需要近期 MoonBit 工具链（本地验证版本 0.1.20261126）及 Node.js 22+。

```sh
moon update
moon check
moon run cmd/moon-a11y -- check examples/valid.html
moon run cmd/moon-a11y -- check examples/invalid.html --format json
moon run cmd/moon-a11y -- check examples/invalid.html --severity warning --disable HTML003
moon run cmd/moon-a11y -- check examples/valid.html examples/invalid.html --format json --output report.json
moon run cmd/moon-a11y -- contrast '#000' '#fff'
moon run cmd/moon-a11y -- rules
```

`--severity` 同时控制输出过滤和失败阈值，默认 error；要查看所有提示用 info。
输出文件采用独占创建，不覆盖已有文件。批量输入使用显式路径，不展开目录。
退出码：0 无达到阈值的问题，1 检测发现问题，2 参数错误，3 输入/输出失败。
HTML 错误恢复本身不导致失败；其数量单独写入报告。

库使用方式见 [README.mbt.md](README.mbt.md)，精确签名见各包的
`pkg.generated.mbti`。原生 MoonBit 核心可供其他目标复用；当前 CLI 使用 JS 目标。

- [架构与报告约定](docs/architecture.md)
- [已实现规则](docs/rules.md)
- [限制与安全边界](docs/limitations.md)
- [设计来源与许可证](docs/ecosystem.md)、[NOTICE](NOTICE)
- [验证方法与证据](docs/testing.md)
- [本地验证与性能记录](docs/verification.md)、[申报说明草稿](docs/submission.md)
- [逐阶段计划](docs/implementation.md)

按功能分别提交，避免将代码量或提交数当作标准符合性的证明。
项目当前没有宣称通过比赛初审或完成独立人工规范审查。
