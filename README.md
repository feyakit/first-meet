# 初见 FirstMeet 🌸

极简、无广告、无焦虑的私人与家庭孕期跟踪 App（Flutter 跨端：Android & iOS）。

## 核心功能
- **首页孕周看板**：自动计算当前孕周、预产期倒计时、40 周宝宝大小比喻、准妈妈今日轻打卡 / 准爸爸专属每周小贴士。
- **数胎动计时器**：1 小时倒计时、大触控按钮 + 震动反馈、5 分钟内连续胎动自动合并计 1 次、历史记录。
- **宫缩计时器**：一键记录持续时间与间隔、自动识别 5-1-1 临产规律温和提醒。
- **体征记录曲线**：体重趋势折线图（结合孕前 BMI 给出 IOM 合理增重区间）、血糖（含空腹/餐后 2h 阈值提醒）、血压记录。
- **产检时间轴 & AI 报告解读**：内置 0~40 周标准产检计划，支持拍照/相册上传报告并调用自定义多模态大模型一键解读。
- **自定义 AI 孕期助手**：支持任意 OpenAI 兼容接口（OpenAI、Gemini、DeepSeek、通义千问、OneAPI/NewAPI），自动注入当前孕周上下文。
- **共享待产包清单 & 孕期日记**：分类勾选备齐进度、图文记录孕期时光。
- **双人云同步（Supabase）**：夫妻双方在 Android 与 iOS 填入相同家庭邀请码与 Supabase 配置，一键上传/拉取同步全部数据。

---

## 本地运行（Mac）

```bash
# 1. 生成当前 Flutter 版本对应的 android/ios 工程外壳
flutter create --platforms=android,ios --org=com.firstmeet --project-name=first_meet .

# 2. 安装依赖并运行
flutter pub get
flutter run
```

## 开启夫妻双人同步（Supabase）
1. 在 [Supabase](https://supabase.com) 新建免费项目。
2. 打开 **SQL Editor**，粘贴并执行 [`supabase/schema.sql`](supabase/schema.sql)。
3. 在 App 内打开 **清单 → 右上角设置 → 夫妻双人云同步**，填入 `Project URL`、`Anon Key` 和相同的 `家庭邀请码`（如 `MEET26`）即可开始双端同步。

## GitHub Actions 云打包
已内置双端构建工作流：
- **Android APK**：`.github/workflows/build-android.yml`（在 Actions 页面点击 `Run workflow` 或推送 `v*` 标签，下载 `app-release.apk` 直接安装）。
- **iOS IPA**：`.github/workflows/build-ios.yml`（构建未签名 `.ipa` 供自签工具安装；或在 Mac 上直接 `flutter run --release` 签名安装）。
