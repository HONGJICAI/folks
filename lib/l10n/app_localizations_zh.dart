// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => 'Folks 身边人';

  @override
  String get tabFamily => '家族';

  @override
  String get tabCircle => '圈子';

  @override
  String get tabMemory => '回忆';

  @override
  String get tabMe => '我';

  @override
  String get tabHome => '首页';

  @override
  String get tabPeople => '身边人';

  @override
  String homeNoReminders(int days) {
    return '近 $days 天没有生日或纪念日';
  }

  @override
  String get recentMemories => '最近的回忆';

  @override
  String get seeAll => '查看全部';

  @override
  String get settingsSection => '设置';

  @override
  String get settingLanguage => '语言';

  @override
  String get optionSystem => '跟随系统';

  @override
  String get optionLight => '浅色';

  @override
  String get optionDark => '深色';

  @override
  String get settingAppearance => '深色模式';

  @override
  String get settingAppLock => '应用锁';

  @override
  String get settingBackup => '备份与导出';

  @override
  String get settingAbout => '关于';

  @override
  String get clearData => '清空数据';

  @override
  String get clearDataConfirm => '删除所有人和所有回忆？此操作不可撤销，仅保留一张空白的\"我\"。';

  @override
  String get actionClear => '清空';

  @override
  String get clearDataDone => '数据已清空';

  @override
  String get meNoSelf => '还没设置\"我\"。打开某位家族成员，把 TA 标记为你自己。';

  @override
  String get searchHint => '搜索身边人与回忆';

  @override
  String get searchNoResults => '没有匹配项';

  @override
  String get searchSectionPeople => '人物';

  @override
  String get eventTagsHint => '春节 旅行';

  @override
  String get actionSave => '保存';

  @override
  String get actionCancel => '取消';

  @override
  String get actionDelete => '删除';

  @override
  String get actionEdit => '编辑';

  @override
  String get actionAdd => '添加';

  @override
  String get actionExport => '导出';

  @override
  String get familyEmpty => '还没有家族成员\n点右下角从\"我\"开始添加';

  @override
  String get addFamilyMember => '添加家族成员';

  @override
  String get swapPrimary => '主副对调';

  @override
  String get viewList => '列表';

  @override
  String get viewTree => '族谱';

  @override
  String get circleEmpty => '还没有朋友\n点右下角添加，并打上标签归类';

  @override
  String get addFriend => '添加朋友';

  @override
  String get ungrouped => '未分组';

  @override
  String get memoryEmpty => '还没有回忆\n记下一次随礼、一次聚会或一个里程碑';

  @override
  String get recordEntry => '记一笔';

  @override
  String get editEntry => '编辑记录';

  @override
  String get filterAll => '全部';

  @override
  String get filterMore => '更多';

  @override
  String get allTagsTitle => '全部标签';

  @override
  String get searchTagsHint => '搜索标签';

  @override
  String filterUnlinked(int count) {
    return '无关联 ($count)';
  }

  @override
  String monthHeader(int year, int month) {
    return '$year年$month月';
  }

  @override
  String get personGone => '该成员已不存在';

  @override
  String get relationFather => '父亲';

  @override
  String get relationMother => '母亲';

  @override
  String get relationSpouse => '配偶';

  @override
  String get sectionChildren => '子女';

  @override
  String get addChild => '添加子女';

  @override
  String get addFather => '添加父亲';

  @override
  String get addMother => '添加母亲';

  @override
  String get addSpouse => '添加配偶';

  @override
  String get chooseParentRole => '这位家长是孩子的父亲还是母亲？';

  @override
  String get exchangesTitle => '人情往来';

  @override
  String get youGave => '你支出';

  @override
  String get youReceived => '你收到';

  @override
  String get timelineTitle => '往来与回忆';

  @override
  String noRecordsWith(String name) {
    return '还没有与 $name 的往来记录';
  }

  @override
  String get deleteMemberTitle => '删除成员';

  @override
  String deleteMemberBody(String name) {
    return '确定删除「$name」吗？\n与 TA 的亲属/配偶关系会被解除，回忆记录里也会移除 TA。';
  }

  @override
  String get markAsSelf => '这是我自己';

  @override
  String get editProfile => '编辑资料';

  @override
  String get fieldDisplayName => '显示名 *';

  @override
  String get fieldGender => '性别 *';

  @override
  String get fieldRealName => '全名（选填）';

  @override
  String get validateName => '请填写名字';

  @override
  String get fieldNickname => '小名 / 乳名';

  @override
  String get fieldAppellation => '称呼（选填）';

  @override
  String get fieldEmail => '邮箱';

  @override
  String get fieldBirthday => '生日';

  @override
  String get labelYear => '年';

  @override
  String get labelMonth => '月';

  @override
  String get labelDay => '日';

  @override
  String get fieldTags => '标签（空格或逗号分隔）';

  @override
  String get fieldTagsHint => '大学室友 骑行搭子';

  @override
  String get fieldMemo => '备注';

  @override
  String get genderMale => '男';

  @override
  String get genderFemale => '女';

  @override
  String get genderUnknown => '未知';

  @override
  String get genderLockedByParentRole => '性别由父/母角色决定，不可更改';

  @override
  String get genderRequired => '请选择性别';

  @override
  String ageYears(int age) {
    return '$age 岁';
  }

  @override
  String get fieldEventTitle => '事件标题 *';

  @override
  String get fieldEventTitleHint => '如 大表姐结婚随礼';

  @override
  String get validateTitle => '请填写标题';

  @override
  String get fieldOccurDate => '发生日期';

  @override
  String get dirExpense => '支出';

  @override
  String get dirIncome => '收入';

  @override
  String get giftGiven => '送出';

  @override
  String get giftReceived => '收到';

  @override
  String get fieldAmount => '金额';

  @override
  String get relatedPeople => '关联的人';

  @override
  String get relatedPeopleReq => '关联的人 *';

  @override
  String get relatedPeopleHint => '可多选；记录会出现在每个人的时光轴里';

  @override
  String get atLeastOnePerson => '请至少关联一个人';

  @override
  String get sectionPhotos => '照片';

  @override
  String get fieldJournal => '手记';

  @override
  String get noLinkedMembers => '无关联成员';

  @override
  String get eventGone => '该记录已不存在';

  @override
  String get deleteEntryTitle => '删除记录';

  @override
  String deleteEntryBody(String title) {
    return '确定删除「$title」吗？';
  }

  @override
  String get typeMaterial => '物质往来';

  @override
  String get typeExperience => '共同经历';

  @override
  String get typeMilestone => '重要里程碑';

  @override
  String get cantOpenImage => '无法打开该图片';

  @override
  String pageIndicator(int index, int total) {
    return '$index / $total';
  }

  @override
  String get dateToday => '今天';

  @override
  String get dateYesterday => '昨天';

  @override
  String daysAgo(int n) {
    return '$n天前';
  }

  @override
  String monthsAgo(int n) {
    return '$n个月前';
  }

  @override
  String yearsAgo(int n) {
    return '$n年前';
  }

  @override
  String get sectionReminders => '近期提醒';

  @override
  String get labelBirthday => '生日';

  @override
  String get sectionDates => '重要日期';

  @override
  String get discardTitle => '放弃修改？';

  @override
  String get actionDiscard => '放弃';

  @override
  String get tagSuggestions => '已有标签';

  @override
  String anniversaryYears(int n) {
    return '$n 周年';
  }

  @override
  String get remindSolarBirthday => '提醒公历生日';

  @override
  String get remindLunarBirthday => '提醒农历生日';

  @override
  String lunarDate(String date) {
    return '农历$date';
  }

  @override
  String get labelLunarBirthday => '农历生日';

  @override
  String get sectionAnniversaries => '纪念日';

  @override
  String get addAnniversary => '添加纪念日';

  @override
  String get anniversaryLabelHint => '如 结婚纪念日';

  @override
  String get sectionUpcomingBirthdays => '近期生日';

  @override
  String get birthdayToday => '今天生日！';

  @override
  String birthdayInDays(int n) {
    return '还有$n天';
  }

  @override
  String turnsAge(int age) {
    return '将满$age岁';
  }

  @override
  String get toastSaved => '已保存';

  @override
  String get toastDeleted => '已删除';

  @override
  String get kinYouCall => '你叫 TA';

  @override
  String get kinCallsYou => 'TA 叫你';

  @override
  String viewpoint(String name) {
    return '视角：$name';
  }

  @override
  String get viewAsThis => '以 TA 的视角看';

  @override
  String get backToMe => '回到我';

  @override
  String get chooseViewpoint => '以谁的视角看家族';

  @override
  String get viewpointSelf => '视角';

  @override
  String get genGreatGrand => '曾祖辈';

  @override
  String get genGrand => '祖辈';

  @override
  String get genParent => '父辈';

  @override
  String get genSame => '同辈';

  @override
  String get genChild => '晚辈';

  @override
  String get genGrandchild => '孙辈';

  @override
  String get genGreatGrandchild => '曾孙辈';

  @override
  String get genUnlinked => '未关联';

  @override
  String get genGreatGreatGrand => '高祖辈';

  @override
  String get genGreatGreatGrandchild => '玄孙辈';

  @override
  String appellationAuto(String title) {
    return '自动推算：$title。算错了或家里另有叫法再填';
  }

  @override
  String get appellationHelp => '会按关系自动推算，一般不用填';

  @override
  String get settingKinDialect => '称呼习惯';

  @override
  String get greetingMorning => '早上好';

  @override
  String get greetingAfternoon => '下午好';

  @override
  String get greetingEvening => '晚上好';

  @override
  String greetingWithName(String greeting, String name) {
    return '$greeting，$name';
  }

  @override
  String get daysLater => '天后';

  @override
  String reminderBirthdayAge(int age) {
    return '生日 · $age 岁';
  }

  @override
  String reminderLunarBirthdayAge(int age) {
    return '农历生日 · $age 岁';
  }

  @override
  String get sectionFamily => '家人';

  @override
  String get relationSon => '儿子';

  @override
  String get relationDaughter => '女儿';

  @override
  String relationOf(String name, String relation) {
    return '$name的$relation';
  }

  @override
  String get familyHint => '点一下看 TA · 长按可更换或解除';

  @override
  String get actionViewPerson => '查看 TA';

  @override
  String get actionReplaceLink => '换成别人';

  @override
  String get unlinkTitle => '解除关联';

  @override
  String get unlinkHint => '只拆开这层关系，两个人都还在';

  @override
  String unlinkConfirmBody(String who, String owner, String relation) {
    return '$who将不再是$owner的$relation。两个人都还在，之后可以重新关联。';
  }

  @override
  String get lockEnable => '开启应用锁';

  @override
  String get lockEnableHint => '打开 App 时需要输入 PIN';

  @override
  String get lockChangePin => '修改 PIN';

  @override
  String get lockBiometric => '指纹 / 面容解锁';

  @override
  String get lockRelockAfter => '离开多久后上锁';

  @override
  String get relockImmediately => '立即';

  @override
  String relockMinutes(int n) {
    return '$n 分钟';
  }

  @override
  String get lockNow => '现在锁定';

  @override
  String get lockForgetNote => 'PIN 只保存在这台设备上，忘了没法找回，只能清空数据重来，或者用备份恢复。';

  @override
  String get lockOn => '应用锁已开启';

  @override
  String get lockOff => '应用锁已关闭';

  @override
  String get lockPinChanged => 'PIN 已修改';

  @override
  String get statusOn => '已开启';

  @override
  String get statusOff => '未开启';

  @override
  String get pinEnterToUnlock => '输入 PIN 解锁';

  @override
  String get pinCreate => '设置 4 位 PIN';

  @override
  String get pinConfirm => '再输入一次';

  @override
  String get pinMismatch => '两次输入不一样，请重新设置';

  @override
  String get pinEnterCurrent => '输入当前 PIN';

  @override
  String pinWrong(int left) {
    return 'PIN 不对，还可以试 $left 次';
  }

  @override
  String pinLockedOut(int seconds) {
    return '试错太多次，请 $seconds 秒后再试';
  }

  @override
  String get pinForgot => '忘记 PIN？';

  @override
  String get pinForgotBody => 'PIN 只保存在这台设备上，没法找回。\n\n可以清空所有数据并关闭应用锁，之后再从备份恢复。';

  @override
  String get pinForgotClear => '清空数据';

  @override
  String get pinForgotClearConfirm => '确定清空？所有人和回忆都会被删除，不可撤销。';

  @override
  String get biometricUnlock => '用指纹解锁';

  @override
  String get biometricFakeTitle => '模拟指纹验证';

  @override
  String get biometricFakeBody => '这是演示用的模拟验证，接入真实指纹后会换成系统的验证界面。';

  @override
  String get biometricFakeOk => '验证成功';

  @override
  String backupLast(String when) {
    return '上次备份：$when';
  }

  @override
  String get backupNever => '还没有备份过';

  @override
  String get backupOverdue => '已经很久没备份了。换手机或误删时，没有备份就找不回来。';

  @override
  String get backupNow => '立即备份';

  @override
  String get backupDone => '备份已生成';

  @override
  String backupContents(int people, int events, int photos) {
    return '$people 人 · $events 条回忆 · $photos 张照片';
  }

  @override
  String get backupShare => '分享…';

  @override
  String get backupSaveTo => '保存到…';

  @override
  String get backupDemo => '演示：接入存储后会打开系统面板';

  @override
  String get backupRestore => '从备份恢复';

  @override
  String get backupRestoreTitle => '用这份备份替换当前数据？';

  @override
  String backupRestoreBody(
    String when,
    String contents,
    int people,
    int events,
  ) {
    return '备份时间：$when\n备份内容：$contents\n\n当前的 $people 人、$events 条回忆会被替换，不可撤销。建议先备份一次当前数据。';
  }

  @override
  String get backupRestoreConfirm => '替换';

  @override
  String get backupRestoreDemo => '演示：接入存储后才会真正恢复';

  @override
  String get backupAuto => '自动备份';

  @override
  String get backupAutoHint => '定期在你选的文件夹里存一份，只保留最近 5 份';

  @override
  String get backupFrequency => '频率';

  @override
  String get backupDaily => '每天';

  @override
  String get backupWeekly => '每周';

  @override
  String get backupFolder => '备份位置';

  @override
  String get backupFolderNone => '还没选，点一下选择文件夹';

  @override
  String get backupFakeFolder => '下载/Folks 备份';

  @override
  String get backupNote => '备份文件包含所有人物、回忆和照片，没有加密，请放在安全的地方。';

  @override
  String aboutVersion(String version) {
    return '版本 $version';
  }

  @override
  String get aboutTagline => '记住身边的亲戚朋友，理清彼此的关系，留住共同的回忆。';

  @override
  String get aboutPrivacyTitle => '隐私';

  @override
  String get aboutPrivacyLocal => '所有数据只存在这台设备上，不会上传。';

  @override
  String get aboutLicenses => '开源许可';

  @override
  String get quickAddTitle => '快速添加';

  @override
  String get quickAddMenu => '快速添加多人';

  @override
  String get quickAddMenuHint => '一次输入好几个名字，统一打标签';

  @override
  String get addOneMenuHint => '填写完整资料';

  @override
  String get quickAddNamesLabel => '名字';

  @override
  String get quickAddNamesHint => '输入或粘贴名字，用空格、逗号或换行隔开';

  @override
  String get quickAddAllMale => '全设为男';

  @override
  String get quickAddAllFemale => '全设为女';

  @override
  String get quickAddSameName => '圈子里已经有叫这个名字的人';

  @override
  String get quickAddTagsLabel => '标签（这批人都会打上）';

  @override
  String quickAddSubmit(int n) {
    return '添加 $n 人';
  }

  @override
  String quickAddMissingGender(int n) {
    return '还有 $n 人没选性别';
  }

  @override
  String quickAddDone(int n) {
    return '已添加 $n 人';
  }

  @override
  String get settingReminders => '提醒设置';

  @override
  String remindersSummary(int days, String notify) {
    return '首页显示 $days 天内 · $notify';
  }

  @override
  String get remindersNoNotify => '不发通知';

  @override
  String get remindersNotifySection => '通知';

  @override
  String get remindersHomeSection => '首页';

  @override
  String get remindersLunarSection => '农历生日';

  @override
  String get remindersPermissionOff => '系统通知还没打开，到日子不会收到提醒';

  @override
  String get remindersPermissionTurnOn => '打开通知';

  @override
  String get remindersPermissionOn => '已允许通知';

  @override
  String get remindersTime => '提醒时间';

  @override
  String get remindersLeadDays => '什么时候提醒';

  @override
  String get remindersLeadHint => '可多选；都不选就只在首页看，不发通知';

  @override
  String get leadDay0 => '当天';

  @override
  String leadDayN(int n) {
    return '提前 $n 天';
  }

  @override
  String get remindersHomeWindow => '首页显示多少天内的';

  @override
  String remindersDays(int n) {
    return '$n 天';
  }

  @override
  String get remindersLunarDefault => '新加的人默认提醒农历生日';

  @override
  String get remindersLunarDefaultHint => '已有的人在各自资料里单独开关';

  @override
  String get remindersDemoNote => '演示版：首页范围会立即生效；真正发通知要等接入本地通知后。';

  @override
  String get welcomeTitle => '欢迎使用身边人';

  @override
  String get welcomeTagline => '记下家人和朋友：称呼、生日、一起经历的事。所有数据只存在这台设备上。';

  @override
  String get welcomeStartWithYou => '先从你自己开始';

  @override
  String get welcomeWhy => '家族树和称呼都从你算起，所以需要知道你的性别。其他资料以后再补。';

  @override
  String get welcomeNameLabel => '名字（选填）';

  @override
  String get welcomeNameHint => '不填就叫「我」';

  @override
  String get welcomeStart => '开始';

  @override
  String get welcomeOrSample => '还没想好？';

  @override
  String get sampleBrowse => '看看示例';

  @override
  String get sampleNote => '示例和你的数据分开放，在示例里随便改，回来就恢复原样。';

  @override
  String get sampleSmall => '小家庭';

  @override
  String get sampleSmallDesc => '三代人、几位朋友、几条回忆：日常用起来的样子';

  @override
  String get sampleLarge => '大家族';

  @override
  String get sampleLargeDesc => '五代、双方亲戚齐全、一大圈朋友：复杂称呼和家族树';

  @override
  String sampleBanner(String name) {
    return '正在看示例「$name」· 改动不会保留';
  }

  @override
  String get sampleBack => '回到我的数据';

  @override
  String get startTitle => '从家人开始';

  @override
  String get startBody => '打开你的资料，在「家人」里加上爸妈、配偶和孩子，称呼和家族树会自动算出来。';

  @override
  String get startAddFamily => '添加家人';
}
