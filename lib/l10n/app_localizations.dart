import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('zh'),
    Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Folks'**
  String get appTitle;

  /// No description provided for @tabFamily.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get tabFamily;

  /// No description provided for @tabCircle.
  ///
  /// In en, this message translates to:
  /// **'Circle'**
  String get tabCircle;

  /// No description provided for @tabMemory.
  ///
  /// In en, this message translates to:
  /// **'Memories'**
  String get tabMemory;

  /// No description provided for @tabMe.
  ///
  /// In en, this message translates to:
  /// **'Me'**
  String get tabMe;

  /// No description provided for @tabHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// No description provided for @tabPeople.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get tabPeople;

  /// No description provided for @homeNoReminders.
  ///
  /// In en, this message translates to:
  /// **'No birthdays or anniversaries in the next {days} days'**
  String homeNoReminders(int days);

  /// No description provided for @recentMemories.
  ///
  /// In en, this message translates to:
  /// **'Recent memories'**
  String get recentMemories;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @settingsSection.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsSection;

  /// No description provided for @settingLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingLanguage;

  /// No description provided for @optionSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get optionSystem;

  /// No description provided for @optionLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get optionLight;

  /// No description provided for @optionDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get optionDark;

  /// No description provided for @settingAppearance.
  ///
  /// In en, this message translates to:
  /// **'Dark mode'**
  String get settingAppearance;

  /// No description provided for @settingBackup.
  ///
  /// In en, this message translates to:
  /// **'Backup & export'**
  String get settingBackup;

  /// No description provided for @settingAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingAbout;

  /// No description provided for @clearData.
  ///
  /// In en, this message translates to:
  /// **'Clear all data'**
  String get clearData;

  /// No description provided for @clearDataConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete everyone and every memory? This can\'t be undone. A blank \"Me\" is kept.'**
  String get clearDataConfirm;

  /// No description provided for @actionClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get actionClear;

  /// No description provided for @clearDataDone.
  ///
  /// In en, this message translates to:
  /// **'All data cleared'**
  String get clearDataDone;

  /// No description provided for @meNoSelf.
  ///
  /// In en, this message translates to:
  /// **'No \"Me\" set yet. Open a family member and mark them as you.'**
  String get meNoSelf;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search people & memories'**
  String get searchHint;

  /// No description provided for @searchNoResults.
  ///
  /// In en, this message translates to:
  /// **'No matches'**
  String get searchNoResults;

  /// No description provided for @searchSectionPeople.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get searchSectionPeople;

  /// No description provided for @eventTagsHint.
  ///
  /// In en, this message translates to:
  /// **'Spring Festival  Trip'**
  String get eventTagsHint;

  /// No description provided for @actionSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get actionSave;

  /// No description provided for @actionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// No description provided for @actionDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get actionDelete;

  /// No description provided for @actionEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get actionEdit;

  /// No description provided for @actionAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get actionAdd;

  /// No description provided for @actionExport.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get actionExport;

  /// No description provided for @familyEmpty.
  ///
  /// In en, this message translates to:
  /// **'No family members yet.\nTap + to start from \"Me\".'**
  String get familyEmpty;

  /// No description provided for @addFamilyMember.
  ///
  /// In en, this message translates to:
  /// **'Add family member'**
  String get addFamilyMember;

  /// No description provided for @swapPrimary.
  ///
  /// In en, this message translates to:
  /// **'Swap main / partner'**
  String get swapPrimary;

  /// No description provided for @viewList.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get viewList;

  /// No description provided for @viewTree.
  ///
  /// In en, this message translates to:
  /// **'Tree'**
  String get viewTree;

  /// No description provided for @circleEmpty.
  ///
  /// In en, this message translates to:
  /// **'No friends yet.\nTap + to add and tag them.'**
  String get circleEmpty;

  /// No description provided for @addFriend.
  ///
  /// In en, this message translates to:
  /// **'Add friend'**
  String get addFriend;

  /// No description provided for @ungrouped.
  ///
  /// In en, this message translates to:
  /// **'Ungrouped'**
  String get ungrouped;

  /// No description provided for @memoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No memories yet.\nRecord a gift, a gathering or a milestone.'**
  String get memoryEmpty;

  /// No description provided for @recordEntry.
  ///
  /// In en, this message translates to:
  /// **'New entry'**
  String get recordEntry;

  /// No description provided for @editEntry.
  ///
  /// In en, this message translates to:
  /// **'Edit entry'**
  String get editEntry;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get filterMore;

  /// No description provided for @allTagsTitle.
  ///
  /// In en, this message translates to:
  /// **'All tags'**
  String get allTagsTitle;

  /// No description provided for @searchTagsHint.
  ///
  /// In en, this message translates to:
  /// **'Search tags'**
  String get searchTagsHint;

  /// No description provided for @filterUnlinked.
  ///
  /// In en, this message translates to:
  /// **'Unlinked ({count})'**
  String filterUnlinked(int count);

  /// No description provided for @monthHeader.
  ///
  /// In en, this message translates to:
  /// **'{month}/{year}'**
  String monthHeader(int year, int month);

  /// No description provided for @personGone.
  ///
  /// In en, this message translates to:
  /// **'This member no longer exists.'**
  String get personGone;

  /// No description provided for @relationFather.
  ///
  /// In en, this message translates to:
  /// **'Father'**
  String get relationFather;

  /// No description provided for @relationMother.
  ///
  /// In en, this message translates to:
  /// **'Mother'**
  String get relationMother;

  /// No description provided for @relationSpouse.
  ///
  /// In en, this message translates to:
  /// **'Spouse'**
  String get relationSpouse;

  /// No description provided for @sectionChildren.
  ///
  /// In en, this message translates to:
  /// **'Children'**
  String get sectionChildren;

  /// No description provided for @addChild.
  ///
  /// In en, this message translates to:
  /// **'Add child'**
  String get addChild;

  /// No description provided for @addFather.
  ///
  /// In en, this message translates to:
  /// **'Add father'**
  String get addFather;

  /// No description provided for @addMother.
  ///
  /// In en, this message translates to:
  /// **'Add mother'**
  String get addMother;

  /// No description provided for @addSpouse.
  ///
  /// In en, this message translates to:
  /// **'Add spouse'**
  String get addSpouse;

  /// No description provided for @chooseParentRole.
  ///
  /// In en, this message translates to:
  /// **'Is this parent the father or mother?'**
  String get chooseParentRole;

  /// No description provided for @exchangesTitle.
  ///
  /// In en, this message translates to:
  /// **'Exchanges'**
  String get exchangesTitle;

  /// No description provided for @youGave.
  ///
  /// In en, this message translates to:
  /// **'You gave'**
  String get youGave;

  /// No description provided for @youReceived.
  ///
  /// In en, this message translates to:
  /// **'You received'**
  String get youReceived;

  /// No description provided for @timelineTitle.
  ///
  /// In en, this message translates to:
  /// **'Exchanges & memories'**
  String get timelineTitle;

  /// No description provided for @noRecordsWith.
  ///
  /// In en, this message translates to:
  /// **'No records with {name} yet.'**
  String noRecordsWith(String name);

  /// No description provided for @deleteMemberTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete member'**
  String get deleteMemberTitle;

  /// No description provided for @deleteMemberBody.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"? Their family / spouse links will be removed, and they\'ll be unlinked from memories.'**
  String deleteMemberBody(String name);

  /// No description provided for @markAsSelf.
  ///
  /// In en, this message translates to:
  /// **'This is me'**
  String get markAsSelf;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfile;

  /// No description provided for @fieldDisplayName.
  ///
  /// In en, this message translates to:
  /// **'Display name *'**
  String get fieldDisplayName;

  /// No description provided for @fieldGender.
  ///
  /// In en, this message translates to:
  /// **'Gender *'**
  String get fieldGender;

  /// No description provided for @fieldRealName.
  ///
  /// In en, this message translates to:
  /// **'Full name (optional)'**
  String get fieldRealName;

  /// No description provided for @validateName.
  ///
  /// In en, this message translates to:
  /// **'Please enter a name'**
  String get validateName;

  /// No description provided for @fieldNickname.
  ///
  /// In en, this message translates to:
  /// **'Nickname'**
  String get fieldNickname;

  /// No description provided for @fieldAppellation.
  ///
  /// In en, this message translates to:
  /// **'Appellation (optional)'**
  String get fieldAppellation;

  /// No description provided for @fieldBirthday.
  ///
  /// In en, this message translates to:
  /// **'Birthday'**
  String get fieldBirthday;

  /// No description provided for @labelYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get labelYear;

  /// No description provided for @labelMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get labelMonth;

  /// No description provided for @labelDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get labelDay;

  /// No description provided for @fieldTags.
  ///
  /// In en, this message translates to:
  /// **'Tags (space or comma separated)'**
  String get fieldTags;

  /// No description provided for @fieldTagsHint.
  ///
  /// In en, this message translates to:
  /// **'college roommate  cycling buddy'**
  String get fieldTagsHint;

  /// No description provided for @fieldMemo.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get fieldMemo;

  /// No description provided for @genderMale.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get genderMale;

  /// No description provided for @genderFemale.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get genderFemale;

  /// No description provided for @genderUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get genderUnknown;

  /// No description provided for @genderLockedByParentRole.
  ///
  /// In en, this message translates to:
  /// **'Gender is fixed by the parent role'**
  String get genderLockedByParentRole;

  /// No description provided for @genderRequired.
  ///
  /// In en, this message translates to:
  /// **'Please select a gender'**
  String get genderRequired;

  /// No description provided for @ageYears.
  ///
  /// In en, this message translates to:
  /// **'{age} yo'**
  String ageYears(int age);

  /// No description provided for @fieldEventTitle.
  ///
  /// In en, this message translates to:
  /// **'Title *'**
  String get fieldEventTitle;

  /// No description provided for @fieldEventTitleHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Big Cousin\'s wedding gift'**
  String get fieldEventTitleHint;

  /// No description provided for @validateTitle.
  ///
  /// In en, this message translates to:
  /// **'Please enter a title'**
  String get validateTitle;

  /// No description provided for @fieldOccurDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get fieldOccurDate;

  /// No description provided for @dirExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get dirExpense;

  /// No description provided for @dirIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get dirIncome;

  /// No description provided for @giftGiven.
  ///
  /// In en, this message translates to:
  /// **'Gift given'**
  String get giftGiven;

  /// No description provided for @giftReceived.
  ///
  /// In en, this message translates to:
  /// **'Gift received'**
  String get giftReceived;

  /// No description provided for @fieldAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get fieldAmount;

  /// No description provided for @relatedPeople.
  ///
  /// In en, this message translates to:
  /// **'Linked people'**
  String get relatedPeople;

  /// No description provided for @relatedPeopleReq.
  ///
  /// In en, this message translates to:
  /// **'Linked people *'**
  String get relatedPeopleReq;

  /// No description provided for @relatedPeopleHint.
  ///
  /// In en, this message translates to:
  /// **'Multi-select; the entry appears on each person\'s timeline.'**
  String get relatedPeopleHint;

  /// No description provided for @atLeastOnePerson.
  ///
  /// In en, this message translates to:
  /// **'Please link at least one person.'**
  String get atLeastOnePerson;

  /// No description provided for @sectionPhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get sectionPhotos;

  /// No description provided for @photoOriginal.
  ///
  /// In en, this message translates to:
  /// **'Original'**
  String get photoOriginal;

  /// No description provided for @photoOriginalWithSize.
  ///
  /// In en, this message translates to:
  /// **'Original ({size})'**
  String photoOriginalWithSize(String size);

  /// No description provided for @fieldJournal.
  ///
  /// In en, this message translates to:
  /// **'Journal'**
  String get fieldJournal;

  /// No description provided for @noLinkedMembers.
  ///
  /// In en, this message translates to:
  /// **'No linked members'**
  String get noLinkedMembers;

  /// No description provided for @eventGone.
  ///
  /// In en, this message translates to:
  /// **'This entry no longer exists.'**
  String get eventGone;

  /// No description provided for @deleteEntryTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete entry'**
  String get deleteEntryTitle;

  /// No description provided for @deleteEntryBody.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{title}\"?'**
  String deleteEntryBody(String title);

  /// No description provided for @typeMaterial.
  ///
  /// In en, this message translates to:
  /// **'Gift / money'**
  String get typeMaterial;

  /// No description provided for @typeExperience.
  ///
  /// In en, this message translates to:
  /// **'Shared experience'**
  String get typeExperience;

  /// No description provided for @typeMilestone.
  ///
  /// In en, this message translates to:
  /// **'Milestone'**
  String get typeMilestone;

  /// No description provided for @cantOpenImage.
  ///
  /// In en, this message translates to:
  /// **'Can\'t open this image'**
  String get cantOpenImage;

  /// No description provided for @pageIndicator.
  ///
  /// In en, this message translates to:
  /// **'{index} / {total}'**
  String pageIndicator(int index, int total);

  /// No description provided for @dateToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get dateToday;

  /// No description provided for @dateYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get dateYesterday;

  /// No description provided for @daysAgo.
  ///
  /// In en, this message translates to:
  /// **'{n}d ago'**
  String daysAgo(int n);

  /// No description provided for @monthsAgo.
  ///
  /// In en, this message translates to:
  /// **'{n}mo ago'**
  String monthsAgo(int n);

  /// No description provided for @yearsAgo.
  ///
  /// In en, this message translates to:
  /// **'{n}y ago'**
  String yearsAgo(int n);

  /// No description provided for @sectionReminders.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get sectionReminders;

  /// No description provided for @labelBirthday.
  ///
  /// In en, this message translates to:
  /// **'Birthday'**
  String get labelBirthday;

  /// No description provided for @sectionDates.
  ///
  /// In en, this message translates to:
  /// **'Important dates'**
  String get sectionDates;

  /// No description provided for @discardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get discardTitle;

  /// No description provided for @actionDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get actionDiscard;

  /// No description provided for @tagSuggestions.
  ///
  /// In en, this message translates to:
  /// **'Existing tags'**
  String get tagSuggestions;

  /// No description provided for @anniversaryYears.
  ///
  /// In en, this message translates to:
  /// **'{n} yr'**
  String anniversaryYears(int n);

  /// No description provided for @remindSolarBirthday.
  ///
  /// In en, this message translates to:
  /// **'Remind on birthday'**
  String get remindSolarBirthday;

  /// No description provided for @remindLunarBirthday.
  ///
  /// In en, this message translates to:
  /// **'Remind on lunar birthday'**
  String get remindLunarBirthday;

  /// No description provided for @lunarDate.
  ///
  /// In en, this message translates to:
  /// **'Lunar {date}'**
  String lunarDate(String date);

  /// No description provided for @labelLunarBirthday.
  ///
  /// In en, this message translates to:
  /// **'Lunar birthday'**
  String get labelLunarBirthday;

  /// No description provided for @sectionAnniversaries.
  ///
  /// In en, this message translates to:
  /// **'Anniversaries'**
  String get sectionAnniversaries;

  /// No description provided for @addAnniversary.
  ///
  /// In en, this message translates to:
  /// **'Add anniversary'**
  String get addAnniversary;

  /// No description provided for @anniversaryLabelHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Wedding anniversary'**
  String get anniversaryLabelHint;

  /// No description provided for @sectionUpcomingBirthdays.
  ///
  /// In en, this message translates to:
  /// **'Upcoming birthdays'**
  String get sectionUpcomingBirthdays;

  /// No description provided for @birthdayToday.
  ///
  /// In en, this message translates to:
  /// **'Birthday today!'**
  String get birthdayToday;

  /// No description provided for @birthdayInDays.
  ///
  /// In en, this message translates to:
  /// **'in {n} days'**
  String birthdayInDays(int n);

  /// No description provided for @turnsAge.
  ///
  /// In en, this message translates to:
  /// **'turns {age}'**
  String turnsAge(int age);

  /// No description provided for @toastSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get toastSaved;

  /// No description provided for @toastDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get toastDeleted;

  /// No description provided for @kinYouCall.
  ///
  /// In en, this message translates to:
  /// **'You call them'**
  String get kinYouCall;

  /// No description provided for @kinCallsYou.
  ///
  /// In en, this message translates to:
  /// **'They call you'**
  String get kinCallsYou;

  /// No description provided for @viewpoint.
  ///
  /// In en, this message translates to:
  /// **'Viewing as: {name}'**
  String viewpoint(String name);

  /// No description provided for @viewAsThis.
  ///
  /// In en, this message translates to:
  /// **'View tree as this person'**
  String get viewAsThis;

  /// No description provided for @backToMe.
  ///
  /// In en, this message translates to:
  /// **'Back to me'**
  String get backToMe;

  /// No description provided for @chooseViewpoint.
  ///
  /// In en, this message translates to:
  /// **'View the family as…'**
  String get chooseViewpoint;

  /// No description provided for @viewpointSelf.
  ///
  /// In en, this message translates to:
  /// **'Viewer'**
  String get viewpointSelf;

  /// No description provided for @genGreatGrand.
  ///
  /// In en, this message translates to:
  /// **'Great-grandparents'**
  String get genGreatGrand;

  /// No description provided for @genGrand.
  ///
  /// In en, this message translates to:
  /// **'Grandparents'**
  String get genGrand;

  /// No description provided for @genParent.
  ///
  /// In en, this message translates to:
  /// **'Parents\' generation'**
  String get genParent;

  /// No description provided for @genSame.
  ///
  /// In en, this message translates to:
  /// **'Same generation'**
  String get genSame;

  /// No description provided for @genChild.
  ///
  /// In en, this message translates to:
  /// **'Children\'s generation'**
  String get genChild;

  /// No description provided for @genGrandchild.
  ///
  /// In en, this message translates to:
  /// **'Grandchildren'**
  String get genGrandchild;

  /// No description provided for @genGreatGrandchild.
  ///
  /// In en, this message translates to:
  /// **'Great-grandchildren'**
  String get genGreatGrandchild;

  /// No description provided for @genUnlinked.
  ///
  /// In en, this message translates to:
  /// **'Not linked'**
  String get genUnlinked;

  /// No description provided for @genGreatGreatGrand.
  ///
  /// In en, this message translates to:
  /// **'Great-great-grandparents'**
  String get genGreatGreatGrand;

  /// No description provided for @genGreatGreatGrandchild.
  ///
  /// In en, this message translates to:
  /// **'Great-great-grandchildren'**
  String get genGreatGreatGrandchild;

  /// No description provided for @appellationAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto: {title}. Fill in only to override.'**
  String appellationAuto(String title);

  /// No description provided for @appellationHelp.
  ///
  /// In en, this message translates to:
  /// **'Worked out from relationships; usually leave blank.'**
  String get appellationHelp;

  /// No description provided for @settingKinDialect.
  ///
  /// In en, this message translates to:
  /// **'Kinship terms'**
  String get settingKinDialect;

  /// No description provided for @greetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get greetingMorning;

  /// No description provided for @greetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get greetingAfternoon;

  /// No description provided for @greetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get greetingEvening;

  /// No description provided for @greetingWithName.
  ///
  /// In en, this message translates to:
  /// **'{greeting}, {name}'**
  String greetingWithName(String greeting, String name);

  /// No description provided for @daysLater.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get daysLater;

  /// No description provided for @reminderBirthdayAge.
  ///
  /// In en, this message translates to:
  /// **'Birthday · {age}'**
  String reminderBirthdayAge(int age);

  /// No description provided for @reminderLunarBirthdayAge.
  ///
  /// In en, this message translates to:
  /// **'Lunar birthday · {age}'**
  String reminderLunarBirthdayAge(int age);

  /// No description provided for @sectionFamily.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get sectionFamily;

  /// No description provided for @relationSon.
  ///
  /// In en, this message translates to:
  /// **'Son'**
  String get relationSon;

  /// No description provided for @relationDaughter.
  ///
  /// In en, this message translates to:
  /// **'Daughter'**
  String get relationDaughter;

  /// No description provided for @relationOf.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s {relation}'**
  String relationOf(String name, String relation);

  /// No description provided for @familyHint.
  ///
  /// In en, this message translates to:
  /// **'Tap to open · long-press to change or unlink'**
  String get familyHint;

  /// No description provided for @actionViewPerson.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get actionViewPerson;

  /// No description provided for @actionReplaceLink.
  ///
  /// In en, this message translates to:
  /// **'Replace with someone else'**
  String get actionReplaceLink;

  /// No description provided for @unlinkTitle.
  ///
  /// In en, this message translates to:
  /// **'Unlink'**
  String get unlinkTitle;

  /// No description provided for @unlinkHint.
  ///
  /// In en, this message translates to:
  /// **'Only this link is removed; both people stay'**
  String get unlinkHint;

  /// No description provided for @unlinkConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'{who} will no longer be {owner}\'s {relation}. Both people stay and can be linked again later.'**
  String unlinkConfirmBody(String who, String owner, String relation);

  /// No description provided for @statusOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get statusOn;

  /// No description provided for @statusOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get statusOff;

  /// No description provided for @backupLast.
  ///
  /// In en, this message translates to:
  /// **'Last backup: {when}'**
  String backupLast(String when);

  /// No description provided for @backupNever.
  ///
  /// In en, this message translates to:
  /// **'No backup yet'**
  String get backupNever;

  /// No description provided for @backupOverdue.
  ///
  /// In en, this message translates to:
  /// **'It\'s been a while since your last backup. Without one, a lost phone or an accidental delete can\'t be undone.'**
  String get backupOverdue;

  /// No description provided for @backupNow.
  ///
  /// In en, this message translates to:
  /// **'Back up now'**
  String get backupNow;

  /// No description provided for @backupDone.
  ///
  /// In en, this message translates to:
  /// **'Backup ready'**
  String get backupDone;

  /// No description provided for @backupContents.
  ///
  /// In en, this message translates to:
  /// **'{people} people · {events} memories · {photos} photos'**
  String backupContents(int people, int events, int photos);

  /// No description provided for @backupShare.
  ///
  /// In en, this message translates to:
  /// **'Share…'**
  String get backupShare;

  /// No description provided for @backupSaveTo.
  ///
  /// In en, this message translates to:
  /// **'Save to…'**
  String get backupSaveTo;

  /// No description provided for @backupRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore from backup'**
  String get backupRestore;

  /// No description provided for @backupRestoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace current data with this backup?'**
  String get backupRestoreTitle;

  /// No description provided for @backupRestoreBody.
  ///
  /// In en, this message translates to:
  /// **'Backed up: {when}\nContents: {contents}\n\nYour current {people} people and {events} memories will be replaced. This can\'t be undone. Consider backing up first.'**
  String backupRestoreBody(
    String when,
    String contents,
    int people,
    int events,
  );

  /// No description provided for @backupRestoreConfirm.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get backupRestoreConfirm;

  /// No description provided for @backupNote.
  ///
  /// In en, this message translates to:
  /// **'A backup is a zip: folks.json (all people and memories), the photos, and a README. It isn\'t encrypted, so keep it somewhere safe.'**
  String get backupNote;

  /// No description provided for @aboutVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String aboutVersion(String version);

  /// No description provided for @aboutTagline.
  ///
  /// In en, this message translates to:
  /// **'Remember the people around you, keep track of how they\'re related, and hold on to the moments you share.'**
  String get aboutTagline;

  /// No description provided for @aboutPrivacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get aboutPrivacyTitle;

  /// No description provided for @aboutPrivacyLocal.
  ///
  /// In en, this message translates to:
  /// **'Everything stays on this device and is never uploaded.'**
  String get aboutPrivacyLocal;

  /// No description provided for @aboutLicenses.
  ///
  /// In en, this message translates to:
  /// **'Open-source licenses'**
  String get aboutLicenses;

  /// No description provided for @quickAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick add'**
  String get quickAddTitle;

  /// No description provided for @quickAddMenu.
  ///
  /// In en, this message translates to:
  /// **'Add several at once'**
  String get quickAddMenu;

  /// No description provided for @quickAddMenuHint.
  ///
  /// In en, this message translates to:
  /// **'Type several names and tag them together'**
  String get quickAddMenuHint;

  /// No description provided for @addOneMenuHint.
  ///
  /// In en, this message translates to:
  /// **'Fill in the full profile'**
  String get addOneMenuHint;

  /// No description provided for @quickAddNamesLabel.
  ///
  /// In en, this message translates to:
  /// **'Names'**
  String get quickAddNamesLabel;

  /// No description provided for @quickAddNamesHint.
  ///
  /// In en, this message translates to:
  /// **'Type or paste names, separated by spaces, commas or new lines'**
  String get quickAddNamesHint;

  /// No description provided for @quickAddAllMale.
  ///
  /// In en, this message translates to:
  /// **'All male'**
  String get quickAddAllMale;

  /// No description provided for @quickAddAllFemale.
  ///
  /// In en, this message translates to:
  /// **'All female'**
  String get quickAddAllFemale;

  /// No description provided for @quickAddSameName.
  ///
  /// In en, this message translates to:
  /// **'Someone in your circle already has this name'**
  String get quickAddSameName;

  /// No description provided for @quickAddTagsLabel.
  ///
  /// In en, this message translates to:
  /// **'Tags (applied to everyone)'**
  String get quickAddTagsLabel;

  /// No description provided for @quickAddSubmit.
  ///
  /// In en, this message translates to:
  /// **'Add {n}'**
  String quickAddSubmit(int n);

  /// No description provided for @quickAddMissingGender.
  ///
  /// In en, this message translates to:
  /// **'{n} still need a gender'**
  String quickAddMissingGender(int n);

  /// No description provided for @quickAddDone.
  ///
  /// In en, this message translates to:
  /// **'Added {n}'**
  String quickAddDone(int n);

  /// No description provided for @settingReminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get settingReminders;

  /// No description provided for @remindersSummary.
  ///
  /// In en, this message translates to:
  /// **'Home shows {days} days · {notify}'**
  String remindersSummary(int days, String notify);

  /// No description provided for @remindersNoNotify.
  ///
  /// In en, this message translates to:
  /// **'no notifications'**
  String get remindersNoNotify;

  /// No description provided for @remindersNotifySection.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get remindersNotifySection;

  /// No description provided for @remindersHomeSection.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get remindersHomeSection;

  /// No description provided for @remindersLunarSection.
  ///
  /// In en, this message translates to:
  /// **'Lunar birthdays'**
  String get remindersLunarSection;

  /// No description provided for @remindersPermissionOff.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off, so you won\'t be reminded on the day'**
  String get remindersPermissionOff;

  /// No description provided for @remindersPermissionTurnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get remindersPermissionTurnOn;

  /// No description provided for @notifInDays.
  ///
  /// In en, this message translates to:
  /// **'in {n} days'**
  String notifInDays(int n);

  /// No description provided for @notifTitleMany.
  ///
  /// In en, this message translates to:
  /// **'{n} reminders'**
  String notifTitleMany(int n);

  /// No description provided for @notifChannelName.
  ///
  /// In en, this message translates to:
  /// **'Birthday and anniversary reminders'**
  String get notifChannelName;

  /// No description provided for @notifChannelDescription.
  ///
  /// In en, this message translates to:
  /// **'Reminds you of birthdays and anniversaries at the time set in Reminders'**
  String get notifChannelDescription;

  /// No description provided for @remindersPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Notifications are blocked. Turn them on in system settings.'**
  String get remindersPermissionDenied;

  /// No description provided for @remindersOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get remindersOpenSettings;

  /// No description provided for @remindersWebNote.
  ///
  /// In en, this message translates to:
  /// **'The web version can\'t send system notifications; reminders only show on the home page.'**
  String get remindersWebNote;

  /// No description provided for @remindersPermissionOn.
  ///
  /// In en, this message translates to:
  /// **'Notifications allowed'**
  String get remindersPermissionOn;

  /// No description provided for @remindersTime.
  ///
  /// In en, this message translates to:
  /// **'Time of day'**
  String get remindersTime;

  /// No description provided for @remindersLeadDays.
  ///
  /// In en, this message translates to:
  /// **'When to remind'**
  String get remindersLeadDays;

  /// No description provided for @remindersLeadHint.
  ///
  /// In en, this message translates to:
  /// **'Pick any; pick none to only see them on Home'**
  String get remindersLeadHint;

  /// No description provided for @leadDay0.
  ///
  /// In en, this message translates to:
  /// **'On the day'**
  String get leadDay0;

  /// No description provided for @leadDayN.
  ///
  /// In en, this message translates to:
  /// **'{n} days before'**
  String leadDayN(int n);

  /// No description provided for @remindersHomeWindow.
  ///
  /// In en, this message translates to:
  /// **'Home shows the next'**
  String get remindersHomeWindow;

  /// No description provided for @remindersDays.
  ///
  /// In en, this message translates to:
  /// **'{n} days'**
  String remindersDays(int n);

  /// No description provided for @remindersLunarDefault.
  ///
  /// In en, this message translates to:
  /// **'Remind lunar birthdays for new people'**
  String get remindersLunarDefault;

  /// No description provided for @remindersLunarDefaultHint.
  ///
  /// In en, this message translates to:
  /// **'Change it per person in their profile'**
  String get remindersLunarDefaultHint;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Folks'**
  String get welcomeTitle;

  /// No description provided for @welcomeTagline.
  ///
  /// In en, this message translates to:
  /// **'Keep track of family and friends: what to call them, birthdays, the times you shared. Everything stays on this device.'**
  String get welcomeTagline;

  /// No description provided for @welcomeStartWithYou.
  ///
  /// In en, this message translates to:
  /// **'Start with yourself'**
  String get welcomeStartWithYou;

  /// No description provided for @welcomeWhy.
  ///
  /// In en, this message translates to:
  /// **'The family tree and kinship terms are worked out from you, so we need your gender. Fill in the rest later.'**
  String get welcomeWhy;

  /// No description provided for @welcomeNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name (optional)'**
  String get welcomeNameLabel;

  /// No description provided for @welcomeNameHint.
  ///
  /// In en, this message translates to:
  /// **'Leave blank to be \"Me\"'**
  String get welcomeNameHint;

  /// No description provided for @welcomeStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get welcomeStart;

  /// No description provided for @welcomeOrSample.
  ///
  /// In en, this message translates to:
  /// **'Not sure yet?'**
  String get welcomeOrSample;

  /// No description provided for @sampleBrowse.
  ///
  /// In en, this message translates to:
  /// **'Browse a sample'**
  String get sampleBrowse;

  /// No description provided for @sampleNote.
  ///
  /// In en, this message translates to:
  /// **'Samples are kept apart from your data. Change anything; it resets when you leave.'**
  String get sampleNote;

  /// No description provided for @sampleSmall.
  ///
  /// In en, this message translates to:
  /// **'Small family'**
  String get sampleSmall;

  /// No description provided for @sampleSmallDesc.
  ///
  /// In en, this message translates to:
  /// **'Three generations, a few friends and memories: everyday use'**
  String get sampleSmallDesc;

  /// No description provided for @sampleLarge.
  ///
  /// In en, this message translates to:
  /// **'Big family'**
  String get sampleLarge;

  /// No description provided for @sampleLargeDesc.
  ///
  /// In en, this message translates to:
  /// **'Five generations, both sides, lots of friends: complex terms and trees'**
  String get sampleLargeDesc;

  /// No description provided for @sampleBanner.
  ///
  /// In en, this message translates to:
  /// **'Viewing sample \"{name}\" · changes aren\'t kept'**
  String sampleBanner(String name);

  /// No description provided for @sampleBack.
  ///
  /// In en, this message translates to:
  /// **'Back to my data'**
  String get sampleBack;

  /// No description provided for @startTitle.
  ///
  /// In en, this message translates to:
  /// **'Start with family'**
  String get startTitle;

  /// No description provided for @startBody.
  ///
  /// In en, this message translates to:
  /// **'Open your profile and add parents, partner and children under Family. Kinship terms and the tree follow.'**
  String get startBody;

  /// No description provided for @startAddFamily.
  ///
  /// In en, this message translates to:
  /// **'Add family'**
  String get startAddFamily;

  /// No description provided for @lunarMonthDay.
  ///
  /// In en, this message translates to:
  /// **'month {month}, day {day}'**
  String lunarMonthDay(int month, int day);

  /// No description provided for @lunarLeapMonthDay.
  ///
  /// In en, this message translates to:
  /// **'leap month {month}, day {day}'**
  String lunarLeapMonthDay(int month, int day);

  /// No description provided for @backupSaveHint.
  ///
  /// In en, this message translates to:
  /// **'Save it to a folder or share it to cloud storage to finish backing up.'**
  String get backupSaveHint;

  /// No description provided for @backupDownload.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get backupDownload;

  /// No description provided for @backupSaved.
  ///
  /// In en, this message translates to:
  /// **'Backup saved'**
  String get backupSaved;

  /// No description provided for @backupRestored.
  ///
  /// In en, this message translates to:
  /// **'Restored: {contents}'**
  String backupRestored(String contents);

  /// No description provided for @backupBadFile.
  ///
  /// In en, this message translates to:
  /// **'This file can\'t be restored'**
  String get backupBadFile;

  /// No description provided for @backupBadFileHint.
  ///
  /// In en, this message translates to:
  /// **'Nothing was changed. The problem:'**
  String get backupBadFileHint;

  /// No description provided for @backupTooNew.
  ///
  /// In en, this message translates to:
  /// **'This backup comes from a newer version of Folks. Update the app, then try again.'**
  String get backupTooNew;

  /// No description provided for @backupFailed.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong: {error}'**
  String backupFailed(String error);

  /// No description provided for @backupWhenUnknown.
  ///
  /// In en, this message translates to:
  /// **'unknown'**
  String get backupWhenUnknown;

  /// No description provided for @backupMineOnly.
  ///
  /// In en, this message translates to:
  /// **'You\'re viewing a sample. Backup and restore only cover your own data.'**
  String get backupMineOnly;

  /// No description provided for @candidateHasFather.
  ///
  /// In en, this message translates to:
  /// **'Has a father: {name}'**
  String candidateHasFather(String name);

  /// No description provided for @candidateHasMother.
  ///
  /// In en, this message translates to:
  /// **'Has a mother: {name}'**
  String candidateHasMother(String name);

  /// No description provided for @candidateHasSpouse.
  ///
  /// In en, this message translates to:
  /// **'Has a spouse: {name}'**
  String candidateHasSpouse(String name);

  /// No description provided for @listFamily.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get listFamily;

  /// No description provided for @listCircle.
  ///
  /// In en, this message translates to:
  /// **'Circle'**
  String get listCircle;

  /// No description provided for @fieldLists.
  ///
  /// In en, this message translates to:
  /// **'Show in (at least one)'**
  String get fieldLists;

  /// No description provided for @listNeedOne.
  ///
  /// In en, this message translates to:
  /// **'Pick at least one of Family and Circle'**
  String get listNeedOne;

  /// No description provided for @dropFamilyTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove from family?'**
  String get dropFamilyTitle;

  /// No description provided for @dropFamilyBody.
  ///
  /// In en, this message translates to:
  /// **'{name} is linked to {names} as family. Removing \"Family\" unlinks them and takes {name} off the family tree.'**
  String dropFamilyBody(String name, String names);

  /// No description provided for @dropFamilyConfirm.
  ///
  /// In en, this message translates to:
  /// **'Unlink and remove'**
  String get dropFamilyConfirm;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+script codes are specified.
  switch (locale.languageCode) {
    case 'zh':
      {
        switch (locale.scriptCode) {
          case 'Hant':
            return AppLocalizationsZhHant();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
