#!/bin/bash
# WeChat 消息发送工具
# 用法: bash wechat_send.sh "联系人名称" "消息内容"
# 示例: bash wechat_send.sh "文件传输助手" "你好！"

export WECHAT_TARGET="${1:-文件传输助手}"
export WECHAT_MESSAGE="${2:-好吗？}"

osascript -l JavaScript <<'JXA'
(function() {
    var app = Application.currentApplication();
    app.includeStandardAdditions = true;

    // 从环境变量读取参数
    var target = app.doShellScript("echo \"$WECHAT_TARGET\"");
    var message = app.doShellScript("echo \"$WECHAT_MESSAGE\"");

    app.doShellScript("open -a WeChat");
    delay(1.5);

    var sys = Application('System Events');
    var proc = sys.processes['WeChat'];
    if (!proc) { return; }

    // 找到主窗口（标题为"微信"），过滤掉独立对话窗口
    var win = null;
    var allWins = proc.windows;
    for (var i = 0; i < allWins.length; i++) {
        try {
            if (String(allWins[i].title()) === "微信") {
                win = allWins[i];
                break;
            }
        } catch(e) {}
    }
    if (!win) { return; }

    // === 工具函数 ===

    // 查找消息输入框（非搜索框、宽度 > 200 的 textArea）
    function findInput(root) {
        try {
            var kids = root.uiElements();
            for (var i = 0; i < kids.length; i++) {
                try {
                    if (String(kids[i].role()) === "AXTextArea") {
                        var t = "";
                        try { t = String(kids[i].title()); } catch(e) {}
                        if (t.indexOf("搜索") >= 0) continue;
                        var s = kids[i].size();
                        if (s[0] > 200) return kids[i];
                    }
                } catch(e) {}
                var found = findInput(kids[i]);
                if (found) return found;
            }
        } catch(e) {}
        return null;
    }

    function clickAt(x, y) {
        app.doShellScript("cliclick c:" + x + "," + y);
    }

    // 查找 chat list 某行，返回坐标和选中状态
    function findRow(rows, name) {
        for (var i = 0; i < rows.length; i++) {
            try {
                var title = rows[i].title();
                if (title && String(title).indexOf(name) >= 0) {
                    var pos = rows[i].position();
                    var size = rows[i].size();
                    return {
                        cx: Math.round(pos[0] + size[0] / 2),
                        cy: Math.round(pos[1] + size[1] / 2)
                    };
                }
            } catch(e) {}
        }
        return null;
    }

    // 单击后验证输入框，若消失（反选）则补点一次
    function selectChat(x, y) {
        clickAt(x, y);
        delay(0.3);
        if (!findInput(win)) {
            delay(0.7);
            clickAt(x, y);
            delay(0.3);
        }
    }

    // === 获取 chat list ===
    var chatList = null;
    try {
        chatList = win.groups[0].splitterGroups[0].groups[1].splitterGroups[0].lists[0];
    } catch(e) {}
    if (!chatList) { return; }

    var found = false;

    // === 尝试一：在 chat list 中直接查找目标联系人 ===
    var rows = chatList.uiElements();
    var pos = findRow(rows, target);
    if (pos) {
        selectChat(pos.cx, pos.cy);
        found = true;
    }

    // === 尝试二：通过搜索框查找（用于折叠聊天等场景） ===
    if (!found) {
        try {
            var searchField = win.groups[0].splitterGroups[0].groups[1].splitterGroups[0].textAreas[0];
            if (searchField) {
                var sp = searchField.position();
                var ss = searchField.size();
                var sx = Math.round(sp[0] + ss[0] / 2);
                var sy = Math.round(sp[1] + ss[1] / 2);
                clickAt(sx, sy);
                delay(0.3);

                app.setTheClipboardTo(target);
                delay(0.1);
                sys.keystroke("v", { using: "command down" });
                delay(1.5);

                // 在搜索框下方 62px 点击第一个搜索结果
                var rx = sx;
                var ry = Math.round(sp[1] + ss[1] + 62);
                clickAt(rx, ry);
                delay(0.3);
                if (!findInput(win)) {
                    delay(0.7);
                    clickAt(rx, ry);
                    delay(0.3);
                }

                found = true;
            }
        } catch(e) {}
    }

    if (!found) { return; }

    delay(1);

    // 点击消息输入框确保焦点
    var input = findInput(win);
    if (input) {
        var p = input.position();
        var s = input.size();
        clickAt(Math.round(p[0] + s[0] / 2), Math.round(p[1] + s[1] / 2));
    }
    delay(0.3);

    // 粘贴并发送
    app.setTheClipboardTo(message);
    delay(0.1);
    sys.keystroke("v", { using: "command down" });
    delay(0.3);
    sys.keyCode(36);
})();
JXA
