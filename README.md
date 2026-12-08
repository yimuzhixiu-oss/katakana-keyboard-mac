# 片假名虚拟键盘（Katakana Keyboard）

macOS 自定义键盘布局：在 US ANSI 物理键盘上直接输入片假名。

为**零日语基础**下对历史手写片假名材料做视觉字形校对而设计——系统原生虚拟键盘（Keyboard Viewer）的键帽直接显示片假名，按下一个键就能对手稿逐字比对，无需记忆罗马字拼写规则。

A custom macOS keyboard layout that types katakana directly on a US ANSI keyboard. Built for visually proofreading handwritten katakana in historical documents without prior Japanese knowledge: the system Keyboard Viewer shows katakana on the key caps themselves.

## 特性

- **键帽即假名**：虚拟键盘直接显示片假名，适合逐字比对字形
- **系统快捷键不受影响**：Command / Control / Option 组合回落到标准美式 ASCII，复制粘贴、撤销重做、`Cmd+Shift+3` 截图均正常
- **浊音后置**：先按假名再按 `゛`，`カ` + `゛` → `ガ`，符合手写「先写字、后加点」的直觉
- **控制键保留**：Return、Tab、Delete、Escape、方向键、数字小键盘行为与原布局一致

## 安装

```bash
cp KatakanaANSI.keylayout ~/Library/Keyboard\ Layouts/
```

注销并重新登录（或重启系统）以加载布局，然后：

1. 打开 **系统设置 → 键盘 → 文本输入 → 编辑**
2. 点 `+`，在左侧列表底部选择 **其他（Others）**
3. 添加 **Katakana Keyboard**

> 显示名必须是 ASCII。macOS 的输入源 ID 由 `name` 属性派生（`org.unknown.keylayout.<name>`），非 ASCII 名称会生成非 ASCII 的 ID，触发 `TextInputUIMacHelper` 在切换输入法时崩溃——崩溃堆栈为 `-[TUINSCursorUIController _selectCurrentInputSource]` → `CFRelease` → `EXC_BREAKPOINT`。改名后需注销重新登录以清除旧条目缓存。

切换至该输入法后，在菜单栏输入法菜单中开启「显示虚拟键盘」。

## 键位

每格下方为默认层输出，上方为 Shift 层输出。

| 物理键 | 默认 | Shift | | 物理键 | 默认 | Shift |
|---|---|---|---|---|---|---|
| `` ` `` | ヘ | ~ | | `Q` | タ | タ |
| `1` | ヌ | 1 | | `W` | テ | テ |
| `2` | フ | 2 | | `E` | イ | ィ |
| `3` | ア | ァ | | `R` | ス | ス |
| `4` | ウ | ゥ | | `T` | カ | カ |
| `5` | エ | ェ | | `Y` | ン | ン |
| `6` | オ | ォ | | `U` | ナ | ナ |
| `7` | ヤ | ャ | | `I` | ニ | ニ |
| `8` | ユ | ュ | | `O` | ラ | ラ |
| `9` | ヨ | ョ | | `P` | セ | セ |
| `0` | ワ | ヲ | | `[` | ゛（组合） | 」 |
| `-` | ホ | - | | `]` | ム | ー |
| `=` | ゜（组合） | 「 | | `\` | ー | ム |

| 物理键 | 默认 | Shift | | 物理键 | 默认 | Shift |
|---|---|---|---|---|---|---|
| `A` | チ | チ | | `Z` | ツ | ッ |
| `S` | ト | ト | | `X` | サ | サ |
| `D` | シ | シ | | `C` | ソ | ソ |
| `F` | ハ | ハ | | `V` | ヒ | ヒ |
| `G` | キ | キ | | `B` | コ | コ |
| `H` | ク | ク | | `N` | ミ | ミ |
| `J` | マ | マ | | `M` | モ | モ |
| `K` | ノ | ノ | | `,` | ネ | 、 |
| `L` | リ | リ | | `.` | ル | 。 |
| `;` | レ | レ | | `/` | メ | ・ |
| `'` | ケ | ロ | | `Space` | 空格 | 空格 |

## 浊音与半浊音

采用**组合字符后置**方案：`[` 输出 U+3099（组合浊音符），`=` 输出 U+309A（组合半浊音符）。

| 操作 | 结果 |
|---|---|
| `カ` `゛` | ガ |
| `キ` `゛` | ギ |
| `ハ` `゜` | パ |
| `ハ` `゛` | バ |

按 Unicode NFC 归一后与预组合单字等价，显示引擎渲染为同一字形。

## 层级结构

| keyMap | 修饰键 | 内容 |
|---|---|---|
| 0 | 无 | 标准片假名 |
| 1 | Shift / Caps Lock | 小假名（ァィゥェォッャュョ）、ヲ 及标点 |
| 2 | Command / Control / Option | 美式 ASCII 基础层 |
| 3 | Command / Control / Option + Shift | ASCII 的 Shift 变体 |

第 3 层用于区分大写、符号与截图类快捷键。`Option` 单独按下时同样输出 ASCII，可作为临时输入路径或文件路径的应急通道（`Option+Shift+3` → `#`）。

## 技术说明

**为什么是 XML 1.1。** 键盘布局需要引用 C0 控制字符（`&#x0008;` 退格、`&#x001B;` 转义、`&#x001C;`–`&#x001F;` 方向键），而 XML 1.0 的字符集不包含这些码位。Apple 自带的系统布局同样声明 `<?xml version="1.1"?>`。

**`xmllint` 无法校验此文件。** libxml2 不支持 XML 1.1 的 C0 字符引用，`xmllint --noout --dtdvalid` 对任何真实布局（含 Apple 系统布局）都会报 `xmlParseCharRef: invalid xmlChar value`。可行的替代方案：

1. 将 C0 引用临时替换为合法占位字符，声明改为 1.0，再跑 `xmllint --dtdvalid` 校验结构与属性
2. 用 `TISRegisterInputSource` 检查返回 `OSStatus == 0`，确认系统能解析
3. 用 `UCKeyTranslate` 逐键取值，与映射表比对

**验证结果。** 48 键 × 4 层全部与映射表一致；`Cmd+C`、`Cmd+V`、`Cmd+A`、`Cmd+Z`、`Ctrl+C`、`Return`、`Delete`、`Escape` 均返回预期字符。

## 文件

| 文件 | 说明 |
|---|---|
| `KatakanaANSI.keylayout` | 布局本体，安装到 `~/Library/Keyboard Layouts/` |
| `KatakanaANSI_keylayout_plan.md` | 设计文档：键位映射表、技术约束、验证步骤 |

## 已知取舍

- **符号位让渡**：Shift 层的数字位用于小假名，`!@#$%^&*()` 需经 `Option+Shift+数字` 输入
- **无预组合单字**：采用组合序列而非 Dead Key 状态机，输出为 `カ` + U+3099 而非单个 `ガ`（U+30AC）。视觉与 NFC 归一一致，但按字符计数的场景（如字数统计）会有差异
- **未覆盖旧假名**：`ヰ`、`ヱ`、`ヿ` 等历史材料常见字未映射，如有需要可扩展第 5 层

## 许可证

MIT © 2026 yimuzhixiu-oss
