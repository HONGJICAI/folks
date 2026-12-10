// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Folks';

  @override
  String get tabFamily => 'Family';

  @override
  String get tabCircle => 'Circle';

  @override
  String get tabMemory => 'Memories';

  @override
  String get tabMe => 'Me';

  @override
  String get tabHome => 'Home';

  @override
  String get tabPeople => 'People';

  @override
  String homeNoReminders(int days) {
    return 'No birthdays or anniversaries in the next $days days';
  }

  @override
  String get recentMemories => 'Recent memories';

  @override
  String get seeAll => 'See all';

  @override
  String get settingsSection => 'Settings';

  @override
  String get settingLanguage => 'Language';

  @override
  String get optionSystem => 'System';

  @override
  String get optionLight => 'Light';

  @override
  String get optionDark => 'Dark';

  @override
  String get settingAppearance => 'Dark mode';

  @override
  String get settingAppLock => 'App lock';

  @override
  String get settingBackup => 'Backup & export';

  @override
  String get settingAbout => 'About';

  @override
  String get clearData => 'Clear all data';

  @override
  String get clearDataConfirm =>
      'Delete everyone and every memory? This can\'t be undone. A blank \"Me\" is kept.';

  @override
  String get actionClear => 'Clear';

  @override
  String get clearDataDone => 'All data cleared';

  @override
  String get meNoSelf =>
      'No \"Me\" set yet. Open a family member and mark them as you.';

  @override
  String get searchHint => 'Search people & memories';

  @override
  String get searchNoResults => 'No matches';

  @override
  String get searchSectionPeople => 'People';

  @override
  String get eventTagsHint => 'Spring Festival  Trip';

  @override
  String get actionSave => 'Save';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionDelete => 'Delete';

  @override
  String get actionEdit => 'Edit';

  @override
  String get actionAdd => 'Add';

  @override
  String get actionExport => 'Export';

  @override
  String get familyEmpty =>
      'No family members yet.\nTap + to start from \"Me\".';

  @override
  String get addFamilyMember => 'Add family member';

  @override
  String get swapPrimary => 'Swap main / partner';

  @override
  String get viewList => 'List';

  @override
  String get viewTree => 'Tree';

  @override
  String get circleEmpty => 'No friends yet.\nTap + to add and tag them.';

  @override
  String get addFriend => 'Add friend';

  @override
  String get ungrouped => 'Ungrouped';

  @override
  String get memoryEmpty =>
      'No memories yet.\nRecord a gift, a gathering or a milestone.';

  @override
  String get recordEntry => 'New entry';

  @override
  String get editEntry => 'Edit entry';

  @override
  String get filterAll => 'All';

  @override
  String get filterMore => 'More';

  @override
  String get allTagsTitle => 'All tags';

  @override
  String get searchTagsHint => 'Search tags';

  @override
  String filterUnlinked(int count) {
    return 'Unlinked ($count)';
  }

  @override
  String monthHeader(int year, int month) {
    return '$month/$year';
  }

  @override
  String get personGone => 'This member no longer exists.';

  @override
  String get relationFather => 'Father';

  @override
  String get relationMother => 'Mother';

  @override
  String get relationSpouse => 'Spouse';

  @override
  String get sectionChildren => 'Children';

  @override
  String get addChild => 'Add child';

  @override
  String get addFather => 'Add father';

  @override
  String get addMother => 'Add mother';

  @override
  String get addSpouse => 'Add spouse';

  @override
  String get chooseParentRole => 'Is this parent the father or mother?';

  @override
  String get exchangesTitle => 'Exchanges';

  @override
  String get youGave => 'You gave';

  @override
  String get youReceived => 'You received';

  @override
  String get timelineTitle => 'Exchanges & memories';

  @override
  String noRecordsWith(String name) {
    return 'No records with $name yet.';
  }

  @override
  String get deleteMemberTitle => 'Delete member';

  @override
  String deleteMemberBody(String name) {
    return 'Delete \"$name\"? Their family / spouse links will be removed, and they\'ll be unlinked from memories.';
  }

  @override
  String get markAsSelf => 'This is me';

  @override
  String get editProfile => 'Edit profile';

  @override
  String get fieldDisplayName => 'Display name *';

  @override
  String get fieldGender => 'Gender *';

  @override
  String get fieldRealName => 'Full name (optional)';

  @override
  String get validateName => 'Please enter a name';

  @override
  String get fieldNickname => 'Nickname';

  @override
  String get fieldAppellation => 'Appellation (optional)';

  @override
  String get fieldBirthday => 'Birthday';

  @override
  String get labelYear => 'Year';

  @override
  String get labelMonth => 'Month';

  @override
  String get labelDay => 'Day';

  @override
  String get fieldTags => 'Tags (space or comma separated)';

  @override
  String get fieldTagsHint => 'college roommate  cycling buddy';

  @override
  String get fieldMemo => 'Notes';

  @override
  String get genderMale => 'Male';

  @override
  String get genderFemale => 'Female';

  @override
  String get genderUnknown => 'Unknown';

  @override
  String get genderLockedByParentRole => 'Gender is fixed by the parent role';

  @override
  String get genderRequired => 'Please select a gender';

  @override
  String ageYears(int age) {
    return '$age yo';
  }

  @override
  String get fieldEventTitle => 'Title *';

  @override
  String get fieldEventTitleHint => 'e.g. Big Cousin\'s wedding gift';

  @override
  String get validateTitle => 'Please enter a title';

  @override
  String get fieldOccurDate => 'Date';

  @override
  String get dirExpense => 'Expense';

  @override
  String get dirIncome => 'Income';

  @override
  String get giftGiven => 'Gift given';

  @override
  String get giftReceived => 'Gift received';

  @override
  String get fieldAmount => 'Amount';

  @override
  String get relatedPeople => 'Linked people';

  @override
  String get relatedPeopleReq => 'Linked people *';

  @override
  String get relatedPeopleHint =>
      'Multi-select; the entry appears on each person\'s timeline.';

  @override
  String get atLeastOnePerson => 'Please link at least one person.';

  @override
  String get sectionPhotos => 'Photos';

  @override
  String get photoOriginal => 'Original';

  @override
  String photoOriginalWithSize(String size) {
    return 'Original ($size)';
  }

  @override
  String get fieldJournal => 'Journal';

  @override
  String get noLinkedMembers => 'No linked members';

  @override
  String get eventGone => 'This entry no longer exists.';

  @override
  String get deleteEntryTitle => 'Delete entry';

  @override
  String deleteEntryBody(String title) {
    return 'Delete \"$title\"?';
  }

  @override
  String get typeMaterial => 'Gift / money';

  @override
  String get typeExperience => 'Shared experience';

  @override
  String get typeMilestone => 'Milestone';

  @override
  String get cantOpenImage => 'Can\'t open this image';

  @override
  String pageIndicator(int index, int total) {
    return '$index / $total';
  }

  @override
  String get dateToday => 'Today';

  @override
  String get dateYesterday => 'Yesterday';

  @override
  String daysAgo(int n) {
    return '${n}d ago';
  }

  @override
  String monthsAgo(int n) {
    return '${n}mo ago';
  }

  @override
  String yearsAgo(int n) {
    return '${n}y ago';
  }

  @override
  String get sectionReminders => 'Upcoming';

  @override
  String get labelBirthday => 'Birthday';

  @override
  String get sectionDates => 'Important dates';

  @override
  String get discardTitle => 'Discard changes?';

  @override
  String get actionDiscard => 'Discard';

  @override
  String get tagSuggestions => 'Existing tags';

  @override
  String anniversaryYears(int n) {
    return '$n yr';
  }

  @override
  String get remindSolarBirthday => 'Remind on birthday';

  @override
  String get remindLunarBirthday => 'Remind on lunar birthday';

  @override
  String lunarDate(String date) {
    return 'Lunar $date';
  }

  @override
  String get labelLunarBirthday => 'Lunar birthday';

  @override
  String get sectionAnniversaries => 'Anniversaries';

  @override
  String get addAnniversary => 'Add anniversary';

  @override
  String get anniversaryLabelHint => 'e.g. Wedding anniversary';

  @override
  String get sectionUpcomingBirthdays => 'Upcoming birthdays';

  @override
  String get birthdayToday => 'Birthday today!';

  @override
  String birthdayInDays(int n) {
    return 'in $n days';
  }

  @override
  String turnsAge(int age) {
    return 'turns $age';
  }

  @override
  String get toastSaved => 'Saved';

  @override
  String get toastDeleted => 'Deleted';

  @override
  String get kinYouCall => 'You call them';

  @override
  String get kinCallsYou => 'They call you';

  @override
  String viewpoint(String name) {
    return 'Viewing as: $name';
  }

  @override
  String get viewAsThis => 'View tree as this person';

  @override
  String get backToMe => 'Back to me';

  @override
  String get chooseViewpoint => 'View the family as…';

  @override
  String get viewpointSelf => 'Viewer';

  @override
  String get genGreatGrand => 'Great-grandparents';

  @override
  String get genGrand => 'Grandparents';

  @override
  String get genParent => 'Parents\' generation';

  @override
  String get genSame => 'Same generation';

  @override
  String get genChild => 'Children\'s generation';

  @override
  String get genGrandchild => 'Grandchildren';

  @override
  String get genGreatGrandchild => 'Great-grandchildren';

  @override
  String get genUnlinked => 'Not linked';

  @override
  String get genGreatGreatGrand => 'Great-great-grandparents';

  @override
  String get genGreatGreatGrandchild => 'Great-great-grandchildren';

  @override
  String appellationAuto(String title) {
    return 'Auto: $title. Fill in only to override.';
  }

  @override
  String get appellationHelp =>
      'Worked out from relationships; usually leave blank.';

  @override
  String get settingKinDialect => 'Kinship terms';

  @override
  String get greetingMorning => 'Good morning';

  @override
  String get greetingAfternoon => 'Good afternoon';

  @override
  String get greetingEvening => 'Good evening';

  @override
  String greetingWithName(String greeting, String name) {
    return '$greeting, $name';
  }

  @override
  String get daysLater => 'days';

  @override
  String reminderBirthdayAge(int age) {
    return 'Birthday · $age';
  }

  @override
  String reminderLunarBirthdayAge(int age) {
    return 'Lunar birthday · $age';
  }

  @override
  String get sectionFamily => 'Family';

  @override
  String get relationSon => 'Son';

  @override
  String get relationDaughter => 'Daughter';

  @override
  String relationOf(String name, String relation) {
    return '$name\'s $relation';
  }

  @override
  String get familyHint => 'Tap to open · long-press to change or unlink';

  @override
  String get actionViewPerson => 'View';

  @override
  String get actionReplaceLink => 'Replace with someone else';

  @override
  String get unlinkTitle => 'Unlink';

  @override
  String get unlinkHint => 'Only this link is removed; both people stay';

  @override
  String unlinkConfirmBody(String who, String owner, String relation) {
    return '$who will no longer be $owner\'s $relation. Both people stay and can be linked again later.';
  }

  @override
  String get lockEnable => 'App lock';

  @override
  String get lockEnableHint => 'Require a PIN to open the app';

  @override
  String get lockChangePin => 'Change PIN';

  @override
  String get lockBiometric => 'Fingerprint / face unlock';

  @override
  String get lockRelockAfter => 'Lock after leaving for';

  @override
  String get relockImmediately => 'Immediately';

  @override
  String relockMinutes(int n) {
    return '$n min';
  }

  @override
  String get lockNow => 'Lock now';

  @override
  String get lockForgetNote =>
      'The PIN is stored only on this device. If you forget it, it can\'t be recovered: you can only clear all data or restore from a backup.';

  @override
  String get lockOn => 'App lock is on';

  @override
  String get lockOff => 'App lock is off';

  @override
  String get lockPinChanged => 'PIN changed';

  @override
  String get statusOn => 'On';

  @override
  String get statusOff => 'Off';

  @override
  String get pinEnterToUnlock => 'Enter PIN to unlock';

  @override
  String get pinCreate => 'Set a 4-digit PIN';

  @override
  String get pinConfirm => 'Enter it again';

  @override
  String get pinMismatch => 'The PINs didn\'t match. Try again.';

  @override
  String get pinEnterCurrent => 'Enter your current PIN';

  @override
  String pinWrong(int left) {
    return 'Wrong PIN. $left tries left.';
  }

  @override
  String pinLockedOut(int seconds) {
    return 'Too many tries. Try again in ${seconds}s.';
  }

  @override
  String get pinForgot => 'Forgot PIN?';

  @override
  String get pinForgotBody =>
      'The PIN is stored only on this device and can\'t be recovered.\n\nYou can clear all data and turn off the app lock, then restore from a backup.';

  @override
  String get pinForgotClear => 'Clear data';

  @override
  String get pinForgotClearConfirm =>
      'Clear everything? All people and memories will be deleted. This can\'t be undone.';

  @override
  String get biometricUnlock => 'Use fingerprint';

  @override
  String get biometricFakeTitle => 'Simulated fingerprint';

  @override
  String get biometricFakeBody =>
      'This is a simulated check for the demo. It will be replaced by the system prompt once real fingerprint support is added.';

  @override
  String get biometricFakeOk => 'Succeed';

  @override
  String backupLast(String when) {
    return 'Last backup: $when';
  }

  @override
  String get backupNever => 'No backup yet';

  @override
  String get backupOverdue =>
      'It\'s been a while since your last backup. Without one, a lost phone or an accidental delete can\'t be undone.';

  @override
  String get backupNow => 'Back up now';

  @override
  String get backupDone => 'Backup created';

  @override
  String backupContents(int people, int events, int photos) {
    return '$people people · $events memories · $photos photos';
  }

  @override
  String get backupShare => 'Share…';

  @override
  String get backupSaveTo => 'Save to…';

  @override
  String get backupDemo =>
      'Demo: this opens the system sheet once storage is wired up';

  @override
  String get backupRestore => 'Restore from backup';

  @override
  String get backupRestoreTitle => 'Replace current data with this backup?';

  @override
  String backupRestoreBody(
    String when,
    String contents,
    int people,
    int events,
  ) {
    return 'Backed up: $when\nContents: $contents\n\nYour current $people people and $events memories will be replaced. This can\'t be undone. Consider backing up first.';
  }

  @override
  String get backupRestoreConfirm => 'Replace';

  @override
  String get backupRestoreDemo =>
      'Demo: nothing is restored until storage is wired up';

  @override
  String get backupAuto => 'Auto backup';

  @override
  String get backupAutoHint =>
      'Saves a copy to a folder you choose, keeping the latest 5';

  @override
  String get backupFrequency => 'Frequency';

  @override
  String get backupDaily => 'Daily';

  @override
  String get backupWeekly => 'Weekly';

  @override
  String get backupFolder => 'Location';

  @override
  String get backupFolderNone => 'Not set. Tap to choose a folder';

  @override
  String get backupFakeFolder => 'Download/Folks backups';

  @override
  String get backupNote =>
      'Backups contain all people, memories and photos and are not encrypted. Keep them somewhere safe.';

  @override
  String aboutVersion(String version) {
    return 'Version $version';
  }

  @override
  String get aboutTagline =>
      'Remember the people around you, keep track of how they\'re related, and hold on to the moments you share.';

  @override
  String get aboutPrivacyTitle => 'Privacy';

  @override
  String get aboutPrivacyLocal =>
      'Everything stays on this device and is never uploaded.';

  @override
  String get aboutLicenses => 'Open-source licenses';

  @override
  String get quickAddTitle => 'Quick add';

  @override
  String get quickAddMenu => 'Add several at once';

  @override
  String get quickAddMenuHint => 'Type several names and tag them together';

  @override
  String get addOneMenuHint => 'Fill in the full profile';

  @override
  String get quickAddNamesLabel => 'Names';

  @override
  String get quickAddNamesHint =>
      'Type or paste names, separated by spaces, commas or new lines';

  @override
  String get quickAddAllMale => 'All male';

  @override
  String get quickAddAllFemale => 'All female';

  @override
  String get quickAddSameName => 'Someone in your circle already has this name';

  @override
  String get quickAddTagsLabel => 'Tags (applied to everyone)';

  @override
  String quickAddSubmit(int n) {
    return 'Add $n';
  }

  @override
  String quickAddMissingGender(int n) {
    return '$n still need a gender';
  }

  @override
  String quickAddDone(int n) {
    return 'Added $n';
  }

  @override
  String get settingReminders => 'Reminders';

  @override
  String remindersSummary(int days, String notify) {
    return 'Home shows $days days · $notify';
  }

  @override
  String get remindersNoNotify => 'no notifications';

  @override
  String get remindersNotifySection => 'Notifications';

  @override
  String get remindersHomeSection => 'Home';

  @override
  String get remindersLunarSection => 'Lunar birthdays';

  @override
  String get remindersPermissionOff =>
      'Notifications are off, so you won\'t be reminded on the day';

  @override
  String get remindersPermissionTurnOn => 'Turn on';

  @override
  String get remindersPermissionOn => 'Notifications allowed';

  @override
  String get remindersTime => 'Time of day';

  @override
  String get remindersLeadDays => 'When to remind';

  @override
  String get remindersLeadHint =>
      'Pick any; pick none to only see them on Home';

  @override
  String get leadDay0 => 'On the day';

  @override
  String leadDayN(int n) {
    return '$n days before';
  }

  @override
  String get remindersHomeWindow => 'Home shows the next';

  @override
  String remindersDays(int n) {
    return '$n days';
  }

  @override
  String get remindersLunarDefault => 'Remind lunar birthdays for new people';

  @override
  String get remindersLunarDefaultHint =>
      'Change it per person in their profile';

  @override
  String get remindersDemoNote =>
      'Demo: the Home range applies right away; real notifications come once local notifications are wired up.';

  @override
  String get welcomeTitle => 'Welcome to Folks';

  @override
  String get welcomeTagline =>
      'Keep track of family and friends: what to call them, birthdays, the times you shared. Everything stays on this device.';

  @override
  String get welcomeStartWithYou => 'Start with yourself';

  @override
  String get welcomeWhy =>
      'The family tree and kinship terms are worked out from you, so we need your gender. Fill in the rest later.';

  @override
  String get welcomeNameLabel => 'Name (optional)';

  @override
  String get welcomeNameHint => 'Leave blank to be \"Me\"';

  @override
  String get welcomeStart => 'Start';

  @override
  String get welcomeOrSample => 'Not sure yet?';

  @override
  String get sampleBrowse => 'Browse a sample';

  @override
  String get sampleNote =>
      'Samples are kept apart from your data. Change anything; it resets when you leave.';

  @override
  String get sampleSmall => 'Small family';

  @override
  String get sampleSmallDesc =>
      'Three generations, a few friends and memories: everyday use';

  @override
  String get sampleLarge => 'Big family';

  @override
  String get sampleLargeDesc =>
      'Five generations, both sides, lots of friends: complex terms and trees';

  @override
  String sampleBanner(String name) {
    return 'Viewing sample \"$name\" · changes aren\'t kept';
  }

  @override
  String get sampleBack => 'Back to my data';

  @override
  String get startTitle => 'Start with family';

  @override
  String get startBody =>
      'Open your profile and add parents, partner and children under Family. Kinship terms and the tree follow.';

  @override
  String get startAddFamily => 'Add family';

  @override
  String lunarMonthDay(int month, int day) {
    return 'month $month, day $day';
  }

  @override
  String lunarLeapMonthDay(int month, int day) {
    return 'leap month $month, day $day';
  }
}
