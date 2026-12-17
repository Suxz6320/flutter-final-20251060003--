# 排训小助手 VolleyTrainer 🏐

> 一款面向排球爱好者的训练辅助 App，帮助你按位置拆解职责、记录训练打卡、沉淀训练笔记。

## 简介

排训小助手是一款为排球爱好者设计的 Flutter 移动端应用。它解决了排球训练中"不知道练什么、练了没记录、心得没沉淀"的痛点：

- **按位置拆训练**：主攻 / 副攻 / 二传 / 接应 / 自由人，每个位置有独立的职责说明与训练套餐
- **训练打卡**：记录每次训练的项目、次数和感受，自动生成打卡日历
- **训练笔记**：随时写下训练心得，支持增删改
- **排球知识库**：基础规则 + 常见失误自查，附每日小测
- **多语言支持**：简体中文 / English / 日本語 / Русский（一带一路沿线语种）

## 界面预览

| 首页 | 新闻详情 | 搜索 |
|:---:|:---:|:---:|
| ![首页](screenshots/01_home.png) | ![新闻](screenshots/02_news.png) | ![搜索](screenshots/03_search.png) |

| 位置训练 | 位置详情 | 训练打卡 |
|:---:|:---:|:---:|
| ![位置训练](screenshots/04_positions.png) | ![位置详情](screenshots/05_position_detail.png) | ![训练打卡](screenshots/06_checkin.png) |

| 打卡日历 | 笔记列表 | 笔记编辑 |
|:---:|:---:|:---:|
| ![打卡日历](screenshots/07_calendar.png) | ![笔记列表](screenshots/08_notes.png) | ![笔记编辑](screenshots/09_note_edit.png) |

| 知识库 | 我的 | 个人资料 |
|:---:|:---:|:---:|
| ![知识库](screenshots/10_knowledge.png) | ![我的](screenshots/11_me.png) | ![个人资料](screenshots/12_profile.png) |

| 训练目标 | 成就展示 | 关于应用 |
|:---:|:---:|:---:|
| ![训练目标](screenshots/13_goal.png) | ![成就展示](screenshots/14_badge.png) | ![关于应用](screenshots/15_about.png) |

## 下载安装

### 方式一：扫码下载 APK

![下载二维码](download_qr.png)

用 Android 手机扫码即可跳转到 Release 页面下载安装。

### 方式二：直接下载 APK

前往 [Releases 页面](https://github.com/Suxz6320/flutter-final-20251060003--/releases/latest) 下载最新的 `app-release.apk`，传输到 Android 手机安装即可。

> 安装前请在手机设置中允许"安装未知来源应用"。

## 功能

| 模块 | 功能说明 |
|------|---------|
| 首页 | 新闻自动轮播（可点击跳转详情）、搜索框、4 个功能入口、最近训练记录 |
| 位置训练 | 5 个排球位置列表，点击进入对应职责与训练套餐 |
| 训练打卡 | 记录训练项目 / 次数 / 感受，保存后同步到首页"最近训练" |
| 打卡日历 | 月视图日历，点击日期可标记 / 取消打卡，统计本月打卡数与连续天数 |
| 训练笔记 | 笔记列表 + 新建 / 编辑 / 删除，内容持久化存储 |
| 排球知识库 | 基础规则、常见失误自查、标准场区示意图、每日小测 |
| 我的 | 个人资料编辑（昵称 / 简介，本地保存）、训练目标、成就展示、语言切换、关于应用 |
| 多语言 | 简体中文 / English / 日本語 / Русский 四种语言实时切换，选择持久化 |

## 开发

- **框架**：Flutter 3.47.4 (Dart 3.13.3)
- **本地存储**：`shared_preferences`（用户资料、语言偏好、打卡日期、笔记列表均持久化到本地）
- **设计风格**：深色高级感主题（深夜墨蓝灰 + 古铜金），Material 3 设计语言

### 项目结构

```
volley_trainer/
├── lib/
│   ├── main.dart      # 主程序，所有页面与路由
│   ├── store.dart      # 本地存储层（SharedPreferences 封装）
│   └── i18n.dart       # 多语言字典（zh / en / ja / ru）
├── screenshots/        # 界面截图
├── pubspec.yaml       # 依赖配置
└── app-release.apk    # 构建产物
```

### 运行

```bash
flutter pub get
flutter run
```

### 构建 APK

```bash
flutter build apk --release
# 产物位于 build/app/outputs/flutter-apk/app-release.apk
```

## 隐私

本应用所有数据（笔记、打卡记录、个人资料、语言偏好）**仅存储在本机设备上**，不联网、不上传、不收集任何个人信息。卸载应用后数据随之清除。

---

📍 GitHub 仓库：https://github.com/Suxz6320/flutter-final-20251060003--
