# SQLite 表结构

> 只覆盖「我的数据」。内置示例（小家庭 / 大家族）仍是内存假数据，不进库。
> 实现用 **drift**；版本号走 drift 的 `schemaVersion` + 迁移；每次连接执行 `PRAGMA foreign_keys = ON`。
> ID 一律自增整数。v1 **不加密**（理由与以后怎么加见文末）。

## 总览

```
person ──< anniversary
  │  └─< person_tag >── tag
  │
  ├─< relationship >─ person      （父 / 母 / 配偶，以后加继父母、干亲、前任…都在这）
  │
  └─< event_person >── event ──< event_photo
                         └─< event_tag >── tag
```

## person — 人

```sql
CREATE TABLE person (
  id                    INTEGER PRIMARY KEY,
  name                  TEXT    NOT NULL,                -- 常用名（列表 / 树 / 搜索）
  real_name             TEXT,                            -- 全名 / 证件名
  gender                TEXT    NOT NULL DEFAULT 'unknown'
                          CHECK (gender IN ('male','female','unknown')),
  birth_date            TEXT,                            -- 'YYYY-MM-DD'；精度不足的部分补 01
  birth_precision       TEXT    NOT NULL DEFAULT 'full'
                          CHECK (birth_precision IN ('year','yearMonth','full')),
  remind_birthday       INTEGER NOT NULL DEFAULT 1,
  remind_lunar_birthday INTEGER NOT NULL DEFAULT 1,
  custom_appellation    TEXT,                            -- 手填称呼（只在"我"的视角用）
  memo                  TEXT,                            -- Markdown
  married_in            INTEGER NOT NULL DEFAULT 0,      -- 姻亲（树里显示为副位）
  is_self               INTEGER NOT NULL DEFAULT 0,
  photo_path            TEXT,                            -- App 私有目录内的相对路径
  created_at            TEXT    NOT NULL,                -- ISO-8601 UTC
  updated_at            TEXT    NOT NULL,
  in_family             INTEGER NOT NULL DEFAULT 1,      -- 「家人」：在家族 Tab
  in_circle             INTEGER NOT NULL DEFAULT 0       -- 「圈子」：在圈子 Tab（可以都是，至少一个）
);
CREATE UNIQUE INDEX person_one_self ON person(is_self) WHERE is_self = 1;   -- 全局只有一个"我"
```

- 父 / 母 / 配偶不在这张表里，存在 [relationship](#relationship--人与人的关系)。
- 「家人」「圈子」是两个开关（界面上是两个删不掉的标签），App 保证：至少一个；和家人有父 / 母 / 配偶 / 子女关系的人也是家人（见 `MemoryRepository._enforceLists`）。
- 删人：TA 的关系行、回忆绑定都由外键级联删掉，回忆本身保留。
- 日期一律存 `YYYY-MM-DD` 文本，不带时区（生日是"日历上的日子"，不是时间点）。

## anniversary — 纪念日（每年循环）

```sql
CREATE TABLE anniversary (
  id         INTEGER PRIMARY KEY,
  person_id  INTEGER NOT NULL REFERENCES person(id) ON DELETE CASCADE,
  label      TEXT    NOT NULL,                           -- 结婚纪念日 / 相识 / 忌日…
  date       TEXT    NOT NULL,                           -- 'YYYY-MM-DD'
  sort       INTEGER NOT NULL DEFAULT 0
);
CREATE INDEX anniversary_person ON anniversary(person_id);
```

现在模型里是 `label|date;;label|date` 拼成一个字符串，进库时拆成独立表。

## tag / person_tag / event_tag — 标签

```sql
CREATE TABLE tag (
  id    INTEGER PRIMARY KEY,
  name  TEXT NOT NULL UNIQUE COLLATE NOCASE
);
CREATE TABLE person_tag (
  person_id INTEGER NOT NULL REFERENCES person(id) ON DELETE CASCADE,
  tag_id    INTEGER NOT NULL REFERENCES tag(id)    ON DELETE CASCADE,
  PRIMARY KEY (person_id, tag_id)
);
CREATE TABLE event_tag (
  event_id  INTEGER NOT NULL REFERENCES event(id)  ON DELETE CASCADE,
  tag_id    INTEGER NOT NULL REFERENCES tag(id)    ON DELETE CASCADE,
  PRIMARY KEY (event_id, tag_id)
);
```

- 人的标签（大学室友）和回忆的标签（春节）共用一张 `tag` 表，名字相同就是同一个标签。
- 拆表而不是分号拼串：标签里有分号也不会坏；以后"重命名 / 合并标签"只改一行。
- 没人用的标签在删人 / 删回忆后顺手清掉。

## event — 回忆 / 人情往来

```sql
CREATE TABLE event (
  id           INTEGER PRIMARY KEY,
  type         TEXT    NOT NULL CHECK (type IN ('material','experience','milestone')),
  title        TEXT    NOT NULL,
  detail       TEXT,                                     -- Markdown 手记
  occur_date   TEXT    NOT NULL,                         -- 'YYYY-MM-DD'
  direction    TEXT    CHECK (direction IN ('income','expense')),   -- 仅 material
  amount_minor INTEGER,                                  -- 金额 × 100（分），避免浮点误差
  currency     TEXT,                                     -- ISO 4217：CNY / USD / HKD…；空 = 默认币种（界面 v1 只用默认币种）
  created_at   TEXT    NOT NULL,
  updated_at   TEXT    NOT NULL
);
CREATE INDEX event_date ON event(occur_date);

CREATE TABLE event_person (
  event_id  INTEGER NOT NULL REFERENCES event(id)  ON DELETE CASCADE,
  person_id INTEGER NOT NULL REFERENCES person(id) ON DELETE CASCADE,
  PRIMARY KEY (event_id, person_id)
);
CREATE INDEX event_person_person ON event_person(person_id);

CREATE TABLE event_photo (
  id        INTEGER PRIMARY KEY,
  event_id  INTEGER NOT NULL REFERENCES event(id) ON DELETE CASCADE,
  path      TEXT    NOT NULL,                            -- App 私有目录内的相对路径
  sort      INTEGER NOT NULL DEFAULT 0
);
CREATE INDEX event_photo_event ON event_photo(event_id);
```

- 删人：只解绑（`event_person` 级联删），回忆本身保留。回忆没人绑了也保留。
- 照片文件：每次启动时扫一遍 `photos/`，删掉库里没引用的（删掉的回忆、换掉的头像、选了没保存的）。
- web 没有文件系统：照片路径列直接存 `b64:<base64>`。

## relationship — 人与人的关系

```sql
CREATE TABLE relationship (
  id         INTEGER PRIMARY KEY,
  from_id    INTEGER NOT NULL REFERENCES person(id) ON DELETE CASCADE,
  to_id      INTEGER NOT NULL REFERENCES person(id) ON DELETE CASCADE,
  type       TEXT    NOT NULL,
  note       TEXT,
  created_at TEXT    NOT NULL,
  CHECK (from_id <> to_id)
);
CREATE INDEX relationship_from ON relationship(from_id);
CREATE INDEX relationship_to   ON relationship(to_id);
-- 一人最多一位父亲、一位母亲（from = 孩子）
CREATE UNIQUE INDEX relationship_one_parent ON relationship(from_id, type)
  WHERE type IN ('father', 'mother');
```

| type | from → to | v1 |
|---|---|---|
| `father` / `mother` | 孩子 → 父 / 母 | ✅ |
| `spouse` | 两人各一行，互指 | ✅ |
| `step_father` / `step_mother` / `adoptive_*` | 孩子 → 继 / 养父母 | 以后 |
| `ex_spouse` / `godparent` / `mentor` … | 视类型 | 以后 |

- **存储和模型分开**：Repository 读库时把关系行拼回 `Person.fatherId / motherId / spouseId`，写入时拆回关系行。称呼引擎、家族树、页面、内置示例都不用改。
- **约束**：父 / 母唯一靠上面的唯一索引；配偶"双向、同时只有一位"在 Repository 的事务里保证（与现在假数据层的规则一致）。
- 以后加继父、干爹只是新 `type` 的行，不改表、不迁移用户数据。

## 不进 SQLite 的

| 数据 | 存哪 |
|---|---|
| 设置（语言、提醒时间、提前天数、称呼习惯…） | `shared_preferences` |
| 照片文件 | App 私有目录 `photos/`，库里只存相对路径 |
| 内置示例 | 内存（`FakeRepository`），不落盘 |
| 上次备份时间、首次启动时间 | `shared_preferences`（`backup.last` / `backup.since`） |

## 备份格式

备份是 zip：`folks.json` + `README.md` + `photos/`，导出的是**数据**不是库文件，表结构以后怎么改都不影响旧备份（`version` 升级时写迁移）。
字段和规则见 `lib/backup/backup_format.dart`（读写 + 校验）和 `lib/backup/backup_readme.dart`（随包附带的说明，改字段要一起改）。

## 系统自动备份：关闭

`AndroidManifest.xml` 设 `android:allowBackup="false"`（Android 11 及以下）；Android 12+ 用 `res/xml/data_extraction_rules.xml` 排除全部云备份，**手机对手机直传保留**（本地传输，不经云端，换机更省事；以后加密时再一并排除）。
理由：「数据只在你手机上」说到底；以后加密时不必改变行为；Google Drive 自动备份是高级版卖点。
不备份就丢数据的风险，靠备份页的到期提醒补。

## 搜索

不建全文索引。个人数据量（几百人、几千条回忆）全部读进内存过滤即可，拼音 / 繁简匹配继续在 Dart 里做，和现在一致。

## 加密：v1 不加

多数 App 的本地库是明文，靠 App 沙盒 + Android 10 起强制的整机加密。额外风险只剩 root / 解锁状态下被取证导出，可接受。
以后要加：新版本首次启动时生成密钥存 Keystore（`flutter_secure_storage`），用 SQLCipher 的 `sqlcipher_export` 把明文库整库导出成加密库，确认能打开后删旧库；中途被杀下次重做。备份导出走数据而不是库文件，不受密钥影响。
