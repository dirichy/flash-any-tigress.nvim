# flash-any-tigress.nvim

[English](README.en.md)

配合 [flash-any.nvim](https://github.com/dirichy/flash-any.nvim)，在 Neovim 中输入虎码搜索单字、词组并跳转。
包含单字和词组，沿用 tiger source 的 text/code/weight 三列 TSV 格式。

当前码表为 2026.08.14 版：233,929 个不同文字条目，其中 130,444 个为多码点条目。
更新脚本按原始 Rime 导入关系合并词典，保留编码、权重及行序，去掉 stem 构词列；不执行自动造词或动态调频。

## 安装

需要支持 source 单表接口的 flash-any.nvim（main），以及 Neovim 0.11+和 C 编译器。
这个 source 包不需要编译。lazy.nvim 示例：

```lua
{
  "dirichy/flash-any.nvim",
  branch = "main",
  version = false,
  build = "lua/flash-any/compiler.lua",
  dependencies = {
    "folke/flash.nvim",
    "dirichy/flash-any-tigress.nvim",
  },
  opts = { sources = { "tigress" } },
  keys = {
    { "s", mode = { "n", "x", "o" }, function() require("flash-any").jump() end },
  },
}
```

## 使用

按 `s` 输入编码，再按屏幕上显示的标签跳转。继续输入可以匹配更长的文本。

- `dgrn` 匹配“中国”。
- `drjd` 匹配“中国人民”。
- `zhmn` 匹配“虎码”。
- `drjdzhmn` 连续匹配“中国人民虎码”。
- 单字仍可使用原有编码，例如 `zhh` 匹配“虎”。

词组可以重叠，只从完整字素边界开始和结束，不跨行。ASCII 直接按原文匹配。
默认启用首选空格、次选分号，按原始权重分配；所有候选仍可输入裸码。
关闭选键：

```lua
opts = { sources = { { name = "tigress", selection = false } } }
```

这是独立的 `tigress` source，不会替换已有的 `tiger` source。

## 测试和更新

```sh
nvim --clean -l tests/run.lua ~/flash-any.nvim /path/to/flash.nvim
python3 scripts/update.py /path/to/tiger.zip
```

测试需要已编译的 flash-any.nvim 和 folke/flash.nvim；省略第二个路径时使用核心目录下的 `.dev/flash.nvim`。
测试构建完整词库，检查导入统计、单字、重叠词组、连续词码、选键及真实 Flash 集成。GitHub Actions 使用核心 main 和 Flash main 运行同一套测试。
更新脚本读取四份原始词典并生成 TSV，`data.json` 记录压缩包、原文件和生成表的 SHA256。
修改码表或构建规则后须同步更新 source 的 version，安装更新后重启 Neovim；手动改数据可调用 `require("flash-any").rebuild()`。

本地开发时，可将依赖 `"dirichy/flash-any-tigress.nvim"` 换成 `{ dir = vim.fn.expand("~/flash-any-tigress.nvim") }`。

项目代码采用 [MIT](LICENSE)。码表来源见 [THIRD_PARTY.md](THIRD_PARTY.md)。
