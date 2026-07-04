# 白霜拼音输入法 - HarmonyOS

基于鸿蒙 IME Kit 开发的中文拼音输入法，支持 **26键全拼**、**9键T9**、**英文26键**、**符号键盘**、**数字键盘** 五种布局，使用 [白霜词库 (rime-frost)](https://github.com/gaboolic/rime-frost) 作为词库数据源。

## 功能特性

- ✅ **26键 QWERTY 全拼输入** — 标准全键盘拼音输入
- ✅ **9键 T9 输入** — 手机经典九键布局
- ✅ **英文26键** — 中/英一键切换，英文直接上屏，支持大小写
- ✅ **符号键盘** — 5大分类（常用/中文/英文/数学/特殊），180+符号
- ✅ **数字键盘** — 独立数字面板，支持基本运算符号
- ✅ **白霜词库** — 基于7.45亿字高质量语料统计的词频数据
- ✅ **候选词栏** — 横向滚动候选词，点击选择
- ✅ **拼音切分** — 自动切分多音节拼音（如 nihao → ni hao）
- ✅ **Shift/大写锁定** — 支持临时大写和Caps Lock
- ✅ **键盘切换** — 26键/9键一键切换，符号/数字面板自由切换

## 项目结构

```
harmony-pinyin-ime/
├── AppScope/                           # 应用级配置
│   ├── app.json5
│   └── resources/
├── entry/                              # 主模块
│   ├── src/main/
│   │   ├── ets/
│   │   │   ├── inputmethod/
│   │   │   │   └── InputMethodService.ets   # 输入法扩展能力入口
│   │   │   ├── controller/
│   │   │   │   ├── KeyboardController.ets   # 面板生命周期+按键逻辑
│   │   │   │   └── InputController.ets      # 文本插入/删除
│   │   │   ├── engine/
│   │   │   │   ├── PinyinEngine.ets         # 全拼搜索引擎
│   │   │   │   ├── T9Engine.ets             # T9九键搜索引擎
│   │   │   │   └── DictionaryLoader.ets     # 词典加载器
│   │   │   ├── views/
│   │   │   │   ├── KeyboardView.ets         # 主键盘视图(模式切换)
│   │   │   │   ├── QwertyKeyboard.ets       # 26键布局(中文/英文)
│   │   │   │   ├── T9Keyboard.ets           # 9键T9布局
│   │   │   │   ├── SymbolKeyboard.ets       # 符号键盘(5分类)
│   │   │   │   ├── NumberKeyboard.ets       # 数字键盘
│   │   │   │   ├── CandidateBar.ets         # 候选词栏
│   │   │   │   └── KeyboardKey.ets          # 按键组件
│   │   │   ├── models/
│   │   │   │   └── Models.ets               # 数据模型定义
│   │   │   ├── utils/
│   │   │   │   └── Constants.ets            # 常量+T9映射
│   │   │   └── pages/
│   │   │       └── KeyboardPage.ets         # 面板UI页面
│   │   ├── resources/
│   │   │   ├── base/                        # 资源文件
│   │   │   └── rawfile/                     # 词典JSON文件放这里
│   │   └── module.json5                     # 模块配置
│   ├── build-profile.json5
│   ├── oh-package.json5
│   └── hvigorfile.ts
├── dictionary-processor/                   # Python词典处理脚本
│   └── process_dict.py
├── build-profile.json5
├── oh-package.json5
└── hvigorfile.ts
```

## 快速开始

### 1. 环境要求

- [DevEco Studio](https://developer.huawei.com/consumer/cn/deveco-studio/) 5.0+
- HarmonyOS SDK 5.0.0(API 12)+
- Python 3.8+（用于词典处理）

### 2. 处理白霜词库

```bash
# 克隆白霜词库
git clone --depth 1 https://github.com/gaboolic/rime-frost

# 运行处理脚本
cd harmony-pinyin-ime/dictionary-processor
python3 process_dict.py \
  --input /path/to/rime-frost \
  --output ../entry/src/main/resources/rawfile
```

处理完成后，`rawfile/` 目录下会生成：
- `pinyin_index.json` — 全拼索引（拼音→词语列表）
- `t9_index.json` — T9索引（数字序列→词语列表）
- `char_index.json` — 单字索引
- `essay.json` — 词频表

### 3. 导入 DevEco Studio

1. 打开 DevEco Studio
2. 选择 `File → Open`，导入 `harmony-pinyin-ime` 目录
3. 等待项目同步完成
4. 连接鸿蒙设备或启动模拟器
5. 点击运行

### 4. 启用输入法

1. 在设备上进入 `设置 → 系统 → 语言和输入法 → 输入法管理`
2. 启用「白霜拼音」输入法
3. 在任意输入框中切换到本输入法

## 架构说明

### 搜索引擎

**全拼引擎 (PinyinEngine)**：
1. 用户输入拼音串（如 `nihao`）
2. 引擎尝试精确匹配索引 → 找到 `nihao` 对应的词语
3. 自动切分音节（`ni` + `hao`），匹配多字词
4. 前缀匹配：已完成的音节 + 剩余部分作为前缀
5. 单字匹配：输入单个音节时返回同音字
6. 按词频排序返回候选

**T9引擎 (T9Engine)**：
1. 用户按数字键（如 `64426`）
2. 引擎在 T9 索引中精确匹配
3. 同时将数字展开为可能的拼音组合（动态规划）
4. 在拼音索引中查找展开后的拼音
5. 前缀匹配 + 部分匹配
6. 按词频排序返回候选

### T9 数字映射

| 键 | 字母 | 键 | 字母 |
|----|------|----|------|
| 2 | ABC | 6 | MNO |
| 3 | DEF | 7 | PQRS |
| 4 | GHI | 8 | TUV |
| 5 | JKL | 9 | WXYZ |

## 键盘模式

输入法支持 5 种键盘模式，通过底栏按钮自由切换：

| 模式 | 常量 | 说明 |
|------|------|------|
| 26键拼音 | `MODE_QWERTY_26` | 默认模式，QWERTY 布局 + 拼音候选 |
| 英文26键 | `MODE_ENGLISH` | 同 QWERTY 布局，字母直接上屏 |
| 9键 T9 | `MODE_T9_9` | 九键布局，数字拼音搜索 |
| 符号键盘 | `MODE_SYMBOL` | 5分类符号面板，180+ 符号 |
| 数字键盘 | `MODE_NUMBER` | 数字 + 基本运算符号 |

**切换按钮说明**：

- **中/EN** — 中英文切换（26键拼音 ↔ 英文26键，T9下切换输入语言）
- **9键/26键** — 键盘布局切换（26键 ↔ 9键）
- **符** — 进入符号键盘
- **123** — 进入数字键盘
- **返回** — 从符号/数字键盘返回之前的键盘模式

## 技术要点

- **IME Kit**: 使用 `InputMethodExtensionAbility` 作为输入法入口，通过 `inputMethodAbility` API 管理面板生命周期
- **面板创建**: `createPanel()` 创建软键盘面板，`setUiContent()` 加载 ArkUI 页面
- **文本输入**: `insertText()` 向编辑框插入文本，`deleteBackward()` 删除文本
- **ArkUI**: 使用声明式 UI 构建键盘布局，`@Component` + `@Builder` 组合
- **词典索引**: JSON 格式存储，通过 `rawfile` 资源打包到应用中

## 许可证

GPL-3.0（与白霜词库保持一致）

## 致谢

- [白霜词库 rime-frost](https://github.com/gaboolic/rime-frost) — 高质量中文词库
- [HarmonyOS IME Kit](https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ime-kit) — 鸿蒙输入法开发框架
