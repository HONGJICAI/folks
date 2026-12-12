# Play 商店页文案

> 字数限制：应用名 ≤ 30 字符，简短说明 ≤ 80 字符，完整说明 ≤ 4000 字符。
> 先上简体中文（默认）和英文；繁体可以用简体版转换。

## 简体中文（zh-CN）

**应用名**
Folks 身边人：生日提醒与家族树

**简短说明**
记住身边的人：家族关系、生日纪念日、共同回忆。数据只存在你手机上。

**完整说明**

过年回老家，分不清表舅和堂叔？朋友生日总是过了才想起来？和老同学一起去过哪儿、随了多少礼，时间一长就记不清？

Folks 身边人帮你把身边的人记下来：谁是谁、什么关系、一起经历过什么。

【家族树，称呼自动算】
· 只要记下爸妈、配偶、子女，整个家族自动连成一棵树
· 每个人该怎么叫，App 帮你算好：表舅、堂姐、姑父……
· 支持「外公外婆」「姥爷姥姥」等不同叫法
· 干亲、还没理清的远亲，也能先放进家族里

【圈子，朋友按标签分组】
· 同学、同事、骑行搭子……用标签给朋友分组
· 按拼音首字母排列，侧边字母条快速跳转
· 朋友后来成了家人？同一个人可以同时在「家人」和「圈子」里

【生日纪念日，提前提醒】
· 支持公历和农历生日，农历生日每年自动换算
· 结婚纪念日等任意纪念日
· 提前 0 / 1 / 3 / 7 天提醒，时间你来定
· 首页一眼看到最近要到的日子

【回忆，留住一起的日子】
· 记下和谁、在哪天、做了什么，配上照片
· 人情往来顺手记：送了什么、收了什么
· 每个人的页面都能看到和 TA 的所有回忆

【纯本地，真隐私】
· 不用注册，不联网，没有广告
· 所有数据只存在你自己的手机上
· 一键备份成 zip 文件（数据 + 照片），换手机时一键恢复
· 备份是看得懂的格式，数据永远属于你

还没想好记谁？在「我 → 看看示例」里先看看一个大家族用起来是什么样。

支持简体中文、繁體中文、English。

## English (en-US)

**App name**
Folks: Family Tree & Birthdays

**Short description**
Remember your people: family, birthdays and memories. Stays on your phone.

**Full description**

Can't remember how you're related to that cousin at the family reunion? Always realize a friend's birthday a day too late? Folks helps you keep track of the people in your life: who they are, how you're related, and what you've shared.

FAMILY TREE
· Add parents, spouses and children, and your family links up into a tree
· Folks works out what to call everyone (especially handy for Chinese kinship terms)
· Godparents and relatives you haven't placed yet can sit in the family too

CIRCLES
· Group friends with tags: classmates, coworkers, cycling buddies…
· Alphabetical list with a quick-jump index
· A friend who became family can be in both

BIRTHDAYS & ANNIVERSARIES
· Gregorian and lunar birthdays, converted every year
· Any anniversary you like
· Reminders 0, 1, 3 or 7 days ahead, at the time you pick
· See what's coming up on the home screen

MEMORIES
· Note who you were with, when, and what you did, with photos
· Keep track of gifts given and received
· Every person's page shows your memories together

PRIVATE BY DESIGN
· No account, no internet, no ads
· Everything is stored only on your phone
· Back up to a zip file (data + photos) and restore on a new phone
· The backup is in a readable format: your data stays yours

Not sure where to start? Open Me → Browse a sample to explore a big family.

Available in English, 简体中文 and 繁體中文.

## 分类与标签

- 应用类别：**生活方式**（备选：效率）
- 内容分级问卷：无暴力、无用户互动、无位置信息分享 → 预计「所有人」
- 目标年龄段：**18 岁以上**（不面向儿童，免走「家庭」政策；与隐私政策里「不面向 13 岁以下」一致）
- 联系邮箱：【联系邮箱】
- 隐私政策网址：【Notion 页面公开链接】（内容见 `docs/privacy-policy.md`）

## 「数据安全」表单怎么填

| 问题 | 答案 | 说明 |
|---|---|---|
| 应用是否收集或分享任何必需声明的用户数据类型？ | **否** | 数据只存在设备上，不传给开发者或第三方。Google 的定义里，只在设备上处理、不离开设备的数据不算「收集」。 |
| 数据是否在传输中加密 | 不适用 | 不传输 |
| 用户能否要求删除数据 | 不适用（可在 App 内删除或卸载） | |

备份导出是用户主动通过系统分享 / 保存的，按 Google 的说明，这属于用户发起的转移，不算应用「分享」数据。

## 图片素材

| 素材 | 规格 | 状态 |
|---|---|---|
| 应用图标 | 512 × 512 PNG | ✅ `design/play-icon-512.png` |
| 置顶大图（Feature graphic） | 1024 × 500 PNG/JPG | ✅ `build/store/<语言>/feature.png` |
| 手机截图 | 2–8 张，9:16，最短边 ≥ 1080px 更好 | ✅ `build/store/<语言>/01–05.png`（1080 × 1920） |

截图和置顶大图是脚本生成的，界面改了重新跑一遍就行：

```
flutter test tool/store_screenshots_test.dart   # 用「大家族」示例渲染原始画面
python tool/frame_screenshots.py                # 加标题、排版
```

标题文案在 `tool/frame_screenshots.py` 的 `TEXT` 里改。英文截图里的人名还是中文（示例数据只有中文）。
