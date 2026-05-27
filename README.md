# 🔥 毒舌记账 DuShe

> **每一笔消费，都逃不过 AI 的审判。**

一款用 AI 给你的每笔消费"判刑"的毒舌记账 App。记账不再是冷冰冰的数字，而是来自四种人格的灵魂拷问。

花了 200 块买奶茶？暴躁老妈会把你骂到怀疑人生。  
充了 648 游戏？冷酷 CEO 会用 ROI 分析让你无地自容。  
买了本书？佛系禅师会温柔地说"善哉善哉"。

---

## ✨ 核心玩法

### 🎭 四大审判人格，随心切换

| 人格 | 风格 | 示例 |
|------|------|------|
| 👩 暴躁老妈 | 翻旧账、拿别人家孩子比较 | "败家子！你知不知道这钱够你妈买多少斤排骨！" |
| 💅 阴阳怪气闺蜜 | 正话反说、表面夸你实则内涵 | "哇~有钱人就是不一样呢~买这个一定很开心吧~" |
| 🧊 冷酷CEO | 数据驱动、商业术语碾压 | "这笔支出的 ROI 为 -100%，建议立即止损。" |
| 🧘 佛系禅师 | 禅意哲理、表面佛系实则扎心 | "施主，钱如流水，流走便不再回头...阿弥陀佛。" |

### 🎨 自定义角色

不满足于内置人格？自己创建！点击"+"按钮，输入角色名称、图标和提示词，打造专属审判官。

### 🧠 智能判定逻辑

- **必需品**（正餐、通勤、医疗、教育）→ 温柔认可
- **非必需品**（奢侈品、娱乐、游戏充值）→ 毒舌全开
- **历史分析**：会翻你的旧账，发现你本月第 8 次点外卖时，评价会更加犀利
- **正面识别**：备注里写了"送妈妈"？AI 会瞬间变温柔

---

## 📱 功能一览

- 🎯 **一键记账** — 输入金额、选类别、点"接受审判"
- 🤖 **AI 毒舌评价** — 基于 LLM 生成个性化吐槽
- 📊 **消费历史** — 回顾每一笔被审判的消费
- 🎭 **人格切换** — 4 种内置 + 无限自定义角色
- 🔐 **API 密钥安全存储** — 使用系统级加密存储
- 🌐 **多模型支持** — Claude / OpenAI / DeepSeek / Mimo 随你选

---

## 🛠️ 技术栈

| 技术 | 用途 |
|------|------|
| Flutter 3.41 | 跨平台 UI 框架 |
| Dart 3.11 | 开发语言 |
| Riverpod | 状态管理 |
| sqflite | 本地数据库 |
| Dio | 网络请求 |
| flutter_secure_storage | 密钥安全存储 |

---

## 🚀 快速开始

### 环境要求

- Flutter 3.x+
- Dart 3.x+
- Android SDK（Android 构建）

### 安装运行

```bash
# 克隆项目
git clone https://github.com/你的用户名/DuShe-Accounting.git
cd DuShe-Accounting

# 安装依赖
flutter pub get

# 运行（Android 设备/模拟器）
flutter run

# 打包 APK
flutter build apk --release
```

### 配置 API

应用内进入「设置」页面，选择 API 提供商并填入你的 API Key：

- **DeepSeek**（推荐，便宜好用）：[platform.deepseek.com](https://platform.deepseek.com)
- **Claude**：[console.anthropic.com](https://console.anthropic.com)
- **OpenAI**：[platform.openai.com](https://platform.openai.com)

---

## 📸 截图

<!-- 在这里放你的应用截图 -->
<!-- ![首页](screenshots/home.png) -->
<!-- ![审判结果](screenshots/result.png) -->
<!-- ![历史记录](screenshots/history.png) -->

---

## 🗺️ 路线图

- [x] 基础记账 + AI 评价
- [x] 4 种内置人格切换
- [x] 自定义角色创建
- [x] 历史记录查看
- [x] 多 API 提供商支持
- [ ] iOS 版本
- [ ] 消费统计图表
- [ ] 语音记账
- [ ] 多语言支持

---

## 🤝 贡献

欢迎 PR 和 Issue！无论是新人格创意、Bug 修复还是功能建议，都非常欢迎。

---

## 📄 License

MIT License

---

<p align="center">
  <b>记账本身不有趣，被骂才有趣。</b><br>
  <sub>让每一笔消费都有灵魂。</sub>
</p>
