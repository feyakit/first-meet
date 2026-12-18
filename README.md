# 小满孕记 🌸

极简、无广告、无焦虑的私人与家庭孕期跟踪 App（Flutter 跨端：Android & iOS）。

## 核心功能
- **首页孕周看板**：自动计算当前孕周、预产期倒计时、40 周宝宝大小比喻、准妈妈今日轻打卡 / 准爸爸专属每周小贴士。
- **数胎动计时器**：1 小时倒计时、大触控按钮 + 震动反馈、5 分钟内连续胎动自动合并计 1 次、历史记录。
- **宫缩计时器**：一键记录持续时间与间隔、自动识别 5-1-1 临产规律温和提醒。
- **体征记录曲线**：体重趋势折线图（结合孕前 BMI 给出 IOM 合理增重区间）、血糖（含空腹/餐后 2h 阈值提醒）、血压记录。
- **产检时间轴 & AI 报告解读**：内置 0~40 周标准产检计划，支持拍照/相册上传报告并调用自定义多模态大模型一键解读。
- **自定义 AI 孕期助手**：支持任意 OpenAI 兼容接口（OpenAI、Gemini、DeepSeek、通义千问、OneAPI/NewAPI），自动注入当前孕周上下文。
- **共享待产包清单 & 孕期日记**：分类勾选备齐进度、图文记录孕期时光。
- **双人云同步（Supabase）**：夫妻双方在 Android 与 iOS 填入相同家庭邀请码与 Supabase 配置，一键上传/拉取同步共享记录和图片。

---

## 本地运行

Flutter 3.38.9，已提交双端工程及依赖锁。iOS 需 Mac、Xcode 和自己的签名。

```bash
flutter pub get --enforce-lockfile
flutter analyze --no-fatal-infos
flutter test
flutter run
```

## 家庭同步 v2（可选）

1. 新建或选择自有 Supabase 项目。旧版用户先保留两部手机上的资料并备份数据库。**两端同时升级**：在 SQL Editor 执行 [schema.sql](supabase/schema.sql)。脚本会封存旧快照表，保留旧表数据，不再允许旧客户端访问。旧码不能证明身份，故不自动认领。若只有云端副本，先联系项目管理员恢复，不要直接覆盖。
2. 在 Authentication 开启 Anonymous Sign-Ins。使用项目 HTTPS URL 和 Anon / Publishable 公钥，切勿填写 service_role。媒体桶 `family-media` 为私有；如复用项目，请确认没有覆盖全部桶的宽泛访问策略。
3. 在「设置与同步」填写配置。先由记录完整的一方上传，再将应用生成的随机码私下交给伴侣，另一方填写相同配置与同步码，选择拉取。每个家庭最多绑定两个匿名账号。设备会话存于系统安全存储；重装或更换设备前请备份，由管理员在 `bump_members` 中核对并移除旧设备的绑定。如同步码遗失或泄露，请改用新家庭并由管理员撤销旧绑定。
4. 上传采用版本检查，冲突时不自动合并。拉取会替换本机共享记录；编辑或再次上传前可撤销最近一次拉取。两端都修改时请先分别备份，手动核对后再上传。剪贴板 JSON 不含图片文件、同步码或密钥，不可代替完整备份。旧设备缺失的图片需重新选择；旧媒体不自动清理。同步不会共享 AI 密钥、角色、当日打卡或紧急联系人。
5. 记录与设置保存在本机，云端并非端到端加密。使用 AI 识图时压缩后的报告会发送给你配置的服务，请先遮挡身份信息。

数据库回归（独立 PostgreSQL 环境，模拟 Supabase 角色和 Storage 表）：
```bash
npm install --no-save --package-lock=false @electric-sql/pglite@0.6.3
node supabase/test.mjs
```

## GitHub Actions 云打包
已内置双端构建工作流：
- **Android APK**：`.github/workflows/build-android.yml`（在 Actions 页面点击 `Run workflow` 或推送 `v*` 标签，下载 `app-release.apk` 直接安装）。
- **iOS IPA**：`.github/workflows/build-ios.yml`（构建未签名 `.ipa` 供自签工具安装；或在 Mac 上直接 `flutter run --release` 签名安装）。