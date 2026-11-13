# 码表来源 / Dictionary provenance

数据来自用户提供的 `tiger.zip`，目录为“虎码秃版 鼠须管 （Mac）”。
`tigress`、`tigress_ci` 和 `tigress_simp_ci` 声明版本为 2026.08.14，
入口 `tigress.extended` 声明版本为 2.0。

上游 / Upstream: https://www.tiger-code.com/ （与 flash-any-tiger.nvim 相同）。

TSV 保留文字、编码、权重及导入遍历中的原行序，去掉 stem 列。未包含独立的英文、拼音、
笔画等词典，也没有生成 Rime 编码器推导的条目。`data.json` 提供原压缩包、各成员及生成表的 SHA256。

项目代码采用根目录 MIT 许可。

Data comes from the user-supplied `tiger.zip`, under “虎码秃版 鼠须管 （Mac）”.
The three imported dictionaries declare version 2026.08.14; the extended entrypoint
declares version 2.0. The same upstream as flash-any-tiger.nvim is used. TSV preserves text, codes,
weights and traversal row order, omitting stem. Separate English, pinyin and stroke tables are excluded;
Rime encoder-generated entries are not synthesized. SHA256 provenance is in `data.json`.
Project code uses the root MIT license.
