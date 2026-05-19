# WeChat Send

macOS 微信自动发送消息工具。通过 Accessibility API 模拟 UI 操作，无需逆向微信协议。

## 用法

```bash
./wechat_send.sh "联系人" "消息内容"
```

示例：

```bash
./wechat_send.sh "文件传输助手" "你好！"
```

不传参数时默认为向"文件传输助手"发送"好吗？"。

## 依赖

- macOS（需要辅助功能权限）
- [cliclick](https://github.com/BlueM/cliclick) — `brew install cliclick`
- WeChat for macOS

## 首次使用

1. 安装 cliclick：`brew install cliclick`
2. 打开 系统设置 → 隐私与安全性 → 辅助功能，添加终端或本脚本
3. 运行脚本

## 工作原理

通过 macOS 的 Accessibility API (JXA) 定位 WeChat 窗口元素，使用 cliclick 模拟鼠标点击，通过剪贴板 + 快捷键粘贴发送消息。

## License

MIT
