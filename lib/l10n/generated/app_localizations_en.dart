// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'UmiGo';

  @override
  String get tabDiscover => 'Discover';

  @override
  String get tabMoment => 'Moments';

  @override
  String get tabLive => 'Live';

  @override
  String get tabMessage => 'Messages';

  @override
  String get tabProfile => 'Profile';

  @override
  String get editProfile => 'Edit Profile';

  @override
  String get settings => 'Settings';

  @override
  String get accountSettings => 'Account Settings';

  @override
  String get privacySettings => 'Privacy';

  @override
  String get notificationSettings => 'Notifications';

  @override
  String get themeAppearance => 'Theme & Appearance';

  @override
  String get language => 'Language';

  @override
  String get blockedUsers => 'Blocked Users';

  @override
  String get aboutUs => 'About Us';

  @override
  String get logout => 'Log out';

  @override
  String get deleteAccount => 'Delete Account';

  @override
  String get nickname => 'Nickname';

  @override
  String get bio => 'Bio';

  @override
  String get birthday => 'Birthday';

  @override
  String get gender => 'Gender';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get phoneNumber => 'Phone Number';

  @override
  String get emailAddress => 'Email Address';

  @override
  String get password => 'Password';

  @override
  String get linkedAccounts => 'Linked Accounts';

  @override
  String get accountRegion => 'Region';

  @override
  String get darkMode => 'Dark Mode';

  @override
  String get lightMode => 'Light Mode';

  @override
  String get systemDefault => 'System Default';

  @override
  String get onlineStatus => 'Online Status';

  @override
  String get profileVisibility => 'Profile Visibility';

  @override
  String get allowVisitors => 'Allow Visitors';

  @override
  String get messageNotifications => 'Message Notifications';

  @override
  String get giftNotifications => 'Gift Notifications';

  @override
  String get liveNotifications => 'Live Notifications';

  @override
  String get searchBlocked => 'Search blocked accounts...';

  @override
  String get unblock => 'Unblock';

  @override
  String blockedDate(String date) {
    return 'Blocked on $date';
  }

  @override
  String get version => 'Version';

  @override
  String get termsOfService => 'Terms of Service';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get contactUs => 'Contact Us';

  @override
  String get levelHub => 'Level Hub';

  @override
  String get charmLevel => 'Charm Level';

  @override
  String get battleLevel => 'Battle Level';

  @override
  String get currentLevel => 'Current Level';

  @override
  String get nextLevel => 'Next Level';

  @override
  String levelProgress(int current, int total) {
    return '$current / $total XP';
  }

  @override
  String get followers => 'Followers';

  @override
  String get following => 'Following';

  @override
  String get likes => 'Likes';

  @override
  String get wallet => 'Wallet';

  @override
  String get level => 'Level';

  @override
  String get tasks => 'Tasks';

  @override
  String get store => 'Store';

  @override
  String get gifts => 'Gifts';

  @override
  String get medals => 'Medals';

  @override
  String get moments => 'Moments';

  @override
  String get hallOfFame => 'Hall of Fame';

  @override
  String get loadError => 'Error';

  @override
  String get voiceBio => 'Voice Bio';

  @override
  String get changeFrame => 'Change Frame';

  @override
  String get available => 'Available';

  @override
  String get uid => 'UID';

  @override
  String get copy => 'Copy';

  @override
  String get security => 'Security';

  @override
  String get spanish => 'Español';

  @override
  String get english => 'English';

  @override
  String get portuguese => 'Português';

  @override
  String get male => 'Male';

  @override
  String get female => 'Female';

  @override
  String get dangerZone => 'Danger Zone';

  @override
  String get twoFactorAuth => '2FA';

  @override
  String get welcome => 'Welcome';

  @override
  String get enterPhoneToStart => 'Enter your phone number to get started';

  @override
  String get continueButton => 'Continue';

  @override
  String get newHereCreateAccount => 'New here? Create account';

  @override
  String get verification => 'Verification';

  @override
  String enterCodeSentTo(String phone) {
    return 'Enter the code sent to $phone';
  }

  @override
  String get demoUse => '(Demo: use 123456)';

  @override
  String get verify => 'Verify';

  @override
  String resendIn(int seconds) {
    return 'Resend in ${seconds}s';
  }

  @override
  String get resendCode => 'Resend code';

  @override
  String get typeMessage => 'Type a message...';

  @override
  String get online => 'Online';

  @override
  String get placeholderNextModule =>
      'This section will be implemented in the next module';

  @override
  String get signUp => 'Sign Up';

  @override
  String get tagline => 'Connect. Talk. Have fun.';

  @override
  String get globalChat => 'Global Chat';

  @override
  String members(String count) {
    return '$count members';
  }

  @override
  String get family => 'Family';

  @override
  String onlineCount(String count) {
    return '$count online';
  }

  @override
  String get all => 'All';

  @override
  String get friends => 'Friends';

  @override
  String get official => 'Official';

  @override
  String get sendImage => 'Send image';

  @override
  String get withdraw => 'Withdraw';

  @override
  String get coins => 'Coins';

  @override
  String get diamonds => 'Diamonds';

  @override
  String get withdrawalMethod => 'Withdrawal Method';

  @override
  String get amount => 'Amount';

  @override
  String get confirm => 'Confirm';

  @override
  String get withdrawalSuccess => 'Withdrawal request submitted';

  @override
  String get dailyTasks => 'Daily Tasks';

  @override
  String get weeklyTasks => 'Weekly Tasks';

  @override
  String get claim => 'Claim';

  @override
  String get claimed => 'Claimed';

  @override
  String taskReward(int coins) {
    return '+$coins coins';
  }

  @override
  String get noTasks => 'No tasks available';

  @override
  String get noTransactions => 'No transactions';

  @override
  String get giftsReceived => 'Gifts Received';

  @override
  String fromSender(String sender) {
    return 'From $sender';
  }

  @override
  String get noGiftsYet => 'No gifts yet';

  @override
  String get noRankingsYet => 'No rankings yet';

  @override
  String get noMedalsYet => 'No medals yet';

  @override
  String get noMomentsYet => 'No moments yet';

  @override
  String get myMoments => 'My Moments';

  @override
  String likesCount(int count) {
    return '$count likes';
  }

  @override
  String commentsCount(int count) {
    return '$count comments';
  }

  @override
  String get visitorLog => 'Visitor Log';

  @override
  String get voiceMatchHistory => 'Voice Match History';

  @override
  String get newVisitor => 'New';

  @override
  String durationMinutes(int min) {
    return '$min min';
  }

  @override
  String get incoming => 'Incoming';

  @override
  String get outgoing => 'Outgoing';

  @override
  String get noVisitorsYet => 'No visitors yet';

  @override
  String get noHistoryYet => 'No history yet';

  @override
  String get justNow => 'Just now';

  @override
  String minutesAgo(int minutes) {
    return '${minutes}m ago';
  }

  @override
  String hoursAgo(int hours) {
    return '${hours}h ago';
  }

  @override
  String daysAgo(int days) {
    return '${days}d ago';
  }

  @override
  String get allMedals => 'All';

  @override
  String get unlocked => 'Unlocked';

  @override
  String get locked => 'Locked';

  @override
  String get medalLocked => 'Locked';

  @override
  String get charmRanking => 'Charm Ranking';

  @override
  String get battleRanking => 'Battle Ranking';

  @override
  String get rank => 'Rank';

  @override
  String get score => 'Score';

  @override
  String get paypal => 'PayPal';

  @override
  String get bankTransfer => 'Bank Transfer';

  @override
  String get crypto => 'Crypto';

  @override
  String get invalidAmount => 'Please enter a valid amount';

  @override
  String get amountMustBePositive => 'Amount must be greater than zero';
}
