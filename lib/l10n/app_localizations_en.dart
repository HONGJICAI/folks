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
  String get homeNoReminders =>
      'No birthdays or anniversaries in the next 30 days';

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
  String get settingImport => 'Import from contacts';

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
  String get comingSoon => 'Coming soon';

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
  String get fieldEmail => 'Email';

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
  String get remindBirthday => 'Remind on birthday';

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
}
