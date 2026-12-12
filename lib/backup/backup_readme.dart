/// 备份包里的 README.md：说明 folks.json 的字段和规则，给人看，也给 AI 看
/// （把备份交给 Claude / ChatGPT 整理时，它先读这个再动手）。
/// 改了 backup_format.dart 的字段，这里要一起改。
library;

String backupReadme({required bool chinese}) => chinese ? _zh : _en;

const _zh = '''
# Folks 身边人 · 备份

这是 Folks 身边人 App 的完整备份。

- `folks.json`：所有人物和回忆。**恢复时只认这个文件。**
- `photos/`：照片和头像。`folks.json` 里用 `photos/xxx.jpg` 引用它们。
- `README.md`：本说明。

文件没有加密，请放在安全的地方。

## 交给 AI 整理

可以把这个文件夹（或只把 `folks.json`）交给 AI 助手：查人、理关系、补生日、整理备注……
改完后把 `folks.json` 放回 zip（或单独保存为 `folks.json`），在 App 里「我 → 备份与导出 → 从备份恢复」导入。

**恢复是整份替换**：App 里现有的数据会被这份文件完全替换。导入前会严格检查，有错会指出位置，整份不导入。

### 给 AI 的规则

1. 保持 JSON 合法，顶层的 `format`、`version` 不要改。
2. `id` 是正整数，在 `people` 里唯一、在 `events` 里唯一。**不要改已有的 id**；新增的人或回忆用一个没用过的 id（比如当前最大值 + 1）。
3. 引用别人写成 `{"id": 3, "name": "张建国"}`。**只认 id**，名字只是方便阅读；改名时引用里的名字可以不改。
4. 必须正好有一个人 `"isMe": true`（用户本人）。
5. 配偶必须双向：A 的 `spouse` 指向 B，B 的 `spouse` 也要指向 A。
6. 日期格式 `YYYY-MM-DD`；生日可以只写 `YYYY` 或 `YYYY-MM`（只知道大概）。
7. 没有的字段直接省略，不要写 `null` 或空字符串。
8. 不要编造照片路径；`photos/` 里没有的文件不要引用。

## 人物 `people[]`

| 字段 | 说明 |
|---|---|
| `id` | 必填，正整数 |
| `name` | 必填。真名或家里常叫的名字（"张建国""阿强"），**不要写称呼**（"大伯"）：称呼由 App 按关系自动推算 |
| `isMe` | 用户本人为 `true`，其余省略 |
| `fullName` | 全名 / 证件名，和 `name` 不同时才填 |
| `gender` | `"male"` / `"female"`；不知道就省略 |
| `birthday` | `"1958"` / `"1958-03"` / `"1958-03-12"`，写到哪位精度就到哪位 |
| `remindBirthday` | 默认提醒生日；`false` = 不提醒 |
| `remindLunarBirthday` | 默认提醒农历生日（按公历生日推算）；`false` = 不提醒 |
| `family` | `true` = 家人：在家族树里，靠父母 / 配偶连起来。和家人有父母 / 配偶 / 子女关系的人必须也是家人 |
| `circle` | `true` = 圈子：朋友、同事、邻居等，靠 `tags` 分组。`family`、`circle` 至少一个为 `true`，可以都是（朋友后来成了配偶） |
| `father` / `mother` | 父亲 / 母亲的引用 |
| `spouse` | 配偶的引用（必须双向） |
| `marriedIn` | `true` = 嫁 / 娶进这个家的（姻亲）。家族树里夫妻以血亲为主位 |
| `callAs` | 用户对 TA 的手填称呼（"大表姐"），只在自动推算不对时才填 |
| `tags` | 标签，如 `["大学室友", "骑行"]`（家人也可以有） |
| `anniversaries` | 每年提醒的纪念日：`[{"label": "结婚纪念日", "date": "1985-10-01"}]` |
| `avatar` | 头像，`photos/` 里的文件 |
| `notes` | 备注（Markdown）：喜好、忌讳、近况…… |

## 回忆 `events[]`

| 字段 | 说明 |
|---|---|
| `id` | 必填，正整数 |
| `type` | 必填。`"material"`：人情往来（红包、礼物、请客）；`"experience"`：一起经历的事；`"milestone"`：重要事件（升学、结婚、搬家） |
| `title` | 必填，一句话标题 |
| `date` | 必填，`YYYY-MM-DD`（可能带时间 `THH:MM:SS`） |
| `people` | 涉及的人，引用列表 |
| `money` | 只有 `material` 才有：`{"direction": "income" 或 "expense", "amount": 500, "currency": "CNY"}`。`income` = 用户收到，`expense` = 用户给出；`currency` 省略 = 默认币种 |
| `tags` | 标签，如 `["春节"]` |
| `photos` | 照片，`photos/` 里的文件 |
| `notes` | 详细记录（Markdown） |
''';

const _en = '''
# Folks backup

A complete backup of the Folks app.

- `folks.json`: all people and memories. **Restore reads only this file.**
- `photos/`: photos and avatars, referenced from `folks.json` as `photos/xxx.jpg`.
- `README.md`: this file.

The backup is not encrypted. Keep it somewhere safe.

## Working with an AI assistant

You can give this folder (or just `folks.json`) to an AI assistant to look people up, sort out relationships, fill in birthdays or tidy notes.
Afterwards put `folks.json` back into the zip (or save it on its own as `folks.json`) and import it in the app: Me → Backup & export → Restore from backup.

**Restoring replaces everything**: the app's current data is replaced by this file. The file is checked strictly first; on any error the app shows where it is and imports nothing.

### Rules for AI assistants

1. Keep the JSON valid. Do not change the top-level `format` and `version`.
2. `id` is a positive integer, unique within `people` and within `events`. **Never change existing ids**; give new people or memories an unused id (e.g. current max + 1).
3. References to a person look like `{"id": 3, "name": "Jian Zhang"}`. **Only the id counts**; the name is there for reading.
4. Exactly one person has `"isMe": true` (the user).
5. Spouses are mutual: if A's `spouse` is B, B's `spouse` must be A.
6. Dates are `YYYY-MM-DD`. A birthday may be just `YYYY` or `YYYY-MM` when only roughly known.
7. Leave out fields that have no value; do not write `null` or empty strings.
8. Do not invent photo paths; only reference files that exist in `photos/`.

## People `people[]`

| Field | Meaning |
|---|---|
| `id` | Required, positive integer |
| `name` | Required. The person's name or the name the family uses. **Not a kinship title** like "Uncle": the app works titles out from relationships |
| `isMe` | `true` for the user; omitted for everyone else |
| `fullName` | Full / legal name, only when different from `name` |
| `gender` | `"male"` / `"female"`; omit when unknown |
| `birthday` | `"1958"` / `"1958-03"` / `"1958-03-12"`; precision follows what is written |
| `remindBirthday` | Birthday reminders are on by default; `false` turns them off |
| `remindLunarBirthday` | Chinese-calendar birthday reminders (derived from the birthday) are on by default; `false` turns them off |
| `family` | `true` = family: shown in the family tree, linked by parents and spouses. Anyone who is a parent, spouse or child of a family member must be family too |
| `circle` | `true` = circle: friends, colleagues, neighbours…, grouped by `tags`. At least one of `family` / `circle` is `true`; both is fine (a friend who became a spouse) |
| `father` / `mother` | Reference to the father / mother |
| `spouse` | Reference to the spouse (must be mutual) |
| `marriedIn` | `true` = married into the family (an in-law). The tree shows the blood relative first |
| `callAs` | What the user calls this person, only when the automatic title is wrong |
| `tags` | Tags, e.g. `["college roommates", "cycling"]` |
| `anniversaries` | Yearly reminders: `[{"label": "Wedding anniversary", "date": "1985-10-01"}]` |
| `avatar` | Avatar, a file in `photos/` |
| `notes` | Notes (Markdown): likes, things to avoid, news… |

## Memories `events[]`

| Field | Meaning |
|---|---|
| `id` | Required, positive integer |
| `type` | Required. `"material"`: gifts and money exchanged; `"experience"`: something done together; `"milestone"`: a life event (graduation, wedding, moving) |
| `title` | Required, a one-line title |
| `date` | Required, `YYYY-MM-DD` (may carry a time `THH:MM:SS`) |
| `people` | People involved, a list of references |
| `money` | Only for `material`: `{"direction": "income" or "expense", "amount": 500, "currency": "CNY"}`. `income` = the user received it, `expense` = the user gave it; no `currency` = the default currency |
| `tags` | Tags, e.g. `["Spring Festival"]` |
| `photos` | Photos, files in `photos/` |
| `notes` | Details (Markdown) |
''';
