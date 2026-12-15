import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_cs.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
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
    Locale('cs'),
  ];

  /// No description provided for @dateHeaderToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get dateHeaderToday;

  /// No description provided for @dateHeaderYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get dateHeaderYesterday;

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'OwnTalk'**
  String get appTitle;

  /// No description provided for @onboardingTitle.
  ///
  /// In en, this message translates to:
  /// **'Your conversations, one app'**
  String get onboardingTitle;

  /// No description provided for @onboardingBody.
  ///
  /// In en, this message translates to:
  /// **'Connect any supported Nextcloud server. Accounts, their stored data and background work stay strictly separated.'**
  String get onboardingBody;

  /// No description provided for @multiServerTitle.
  ///
  /// In en, this message translates to:
  /// **'Built for multiple servers'**
  String get multiServerTitle;

  /// No description provided for @multiServerBody.
  ///
  /// In en, this message translates to:
  /// **'Add personal and work accounts without rebuilding the app or sharing their data.'**
  String get multiServerBody;

  /// No description provided for @secureTitle.
  ///
  /// In en, this message translates to:
  /// **'Credentials stay on this device'**
  String get secureTitle;

  /// No description provided for @secureBody.
  ///
  /// In en, this message translates to:
  /// **'App passwords are stored in the system Keychain or Keystore, never in the conversation database.'**
  String get secureBody;

  /// No description provided for @addServerTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a Nextcloud server'**
  String get addServerTitle;

  /// No description provided for @reauthenticateAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to this account again'**
  String get reauthenticateAccountTitle;

  /// No description provided for @serverAddressLabel.
  ///
  /// In en, this message translates to:
  /// **'Server address'**
  String get serverAddressLabel;

  /// No description provided for @serverAddressHint.
  ///
  /// In en, this message translates to:
  /// **'cloud.example.com'**
  String get serverAddressHint;

  /// No description provided for @connect.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get connect;

  /// No description provided for @reauthenticateAccountAction.
  ///
  /// In en, this message translates to:
  /// **'Sign in again'**
  String get reauthenticateAccountAction;

  /// No description provided for @checkingServer.
  ///
  /// In en, this message translates to:
  /// **'Checking the server…'**
  String get checkingServer;

  /// No description provided for @openingLogin.
  ///
  /// In en, this message translates to:
  /// **'Opening secure sign-in…'**
  String get openingLogin;

  /// No description provided for @waitingForLogin.
  ///
  /// In en, this message translates to:
  /// **'Finish signing in in your browser'**
  String get waitingForLogin;

  /// No description provided for @waitingForLoginBody.
  ///
  /// In en, this message translates to:
  /// **'This screen will continue automatically after Nextcloud approves the app.'**
  String get waitingForLoginBody;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @incomingShareTitle.
  ///
  /// In en, this message translates to:
  /// **'Share to a conversation'**
  String get incomingShareTitle;

  /// No description provided for @incomingShareAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get incomingShareAccount;

  /// No description provided for @incomingShareConversation.
  ///
  /// In en, this message translates to:
  /// **'Conversation'**
  String get incomingShareConversation;

  /// No description provided for @incomingShareNoFileTargets.
  ///
  /// In en, this message translates to:
  /// **'None of your accounts takes file attachments. Their servers have them turned off; text can still be shared.'**
  String get incomingShareNoFileTargets;

  /// No description provided for @incomingShareSearch.
  ///
  /// In en, this message translates to:
  /// **'Search conversations'**
  String get incomingShareSearch;

  /// No description provided for @incomingShareNoMatches.
  ///
  /// In en, this message translates to:
  /// **'No conversation matches that.'**
  String get incomingShareNoMatches;

  /// No description provided for @incomingShareFile.
  ///
  /// In en, this message translates to:
  /// **'Sharing a file'**
  String get incomingShareFile;

  /// No description provided for @incomingShareText.
  ///
  /// In en, this message translates to:
  /// **'Sharing text'**
  String get incomingShareText;

  /// No description provided for @incomingShareSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get incomingShareSend;

  /// No description provided for @incomingShareNoTargets.
  ///
  /// In en, this message translates to:
  /// **'No writable conversations are available.'**
  String get incomingShareNoTargets;

  /// No description provided for @incomingShareSendFailed.
  ///
  /// In en, this message translates to:
  /// **'The item could not be queued. Check the account and try again.'**
  String get incomingShareSendFailed;

  /// No description provided for @incomingShareCleanupFailed.
  ///
  /// In en, this message translates to:
  /// **'The shared item was sent, but its temporary copy could not be removed.'**
  String get incomingShareCleanupFailed;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @invalidServer.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid HTTPS Nextcloud address.'**
  String get invalidServer;

  /// No description provided for @serverUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The server could not be reached. Check the address and your connection.'**
  String get serverUnavailable;

  /// No description provided for @serverMaintenance.
  ///
  /// In en, this message translates to:
  /// **'This server is currently in maintenance mode.'**
  String get serverMaintenance;

  /// No description provided for @serverNotInstalled.
  ///
  /// In en, this message translates to:
  /// **'Nextcloud is not installed on this server yet.'**
  String get serverNotInstalled;

  /// No description provided for @serverUpgrade.
  ///
  /// In en, this message translates to:
  /// **'The server must finish its database upgrade first.'**
  String get serverUpgrade;

  /// No description provided for @invalidResponse.
  ///
  /// In en, this message translates to:
  /// **'The server returned a response this app cannot safely use.'**
  String get invalidResponse;

  /// No description provided for @browserUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The sign-in page could not be opened.'**
  String get browserUnavailable;

  /// No description provided for @loginTimedOut.
  ///
  /// In en, this message translates to:
  /// **'The sign-in request expired. Start it again.'**
  String get loginTimedOut;

  /// No description provided for @talkUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Nextcloud Talk is not available for this account.'**
  String get talkUnavailable;

  /// No description provided for @reauthenticateAccountMismatch.
  ///
  /// In en, this message translates to:
  /// **'Sign in with the same account. The stored account was not changed.'**
  String get reauthenticateAccountMismatch;

  /// No description provided for @localPersistenceFailed.
  ///
  /// In en, this message translates to:
  /// **'The account could not be stored securely on this device.'**
  String get localPersistenceFailed;

  /// No description provided for @pendingSignInCleanup.
  ///
  /// In en, this message translates to:
  /// **'Earlier sign-ins and removed accounts are still being cleaned up on this device. Try again later.'**
  String get pendingSignInCleanup;

  /// Button that opens the camera to scan a Nextcloud login QR code
  ///
  /// In en, this message translates to:
  /// **'Scan a login code'**
  String get scanLoginCode;

  /// No description provided for @scanLoginCodeHint.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at the QR code your server shows under Settings, Security, Create new app password.'**
  String get scanLoginCodeHint;

  /// No description provided for @scanLoginCodeCameraDenied.
  ///
  /// In en, this message translates to:
  /// **'Camera access is turned off. Allow it in system settings to scan a login code.'**
  String get scanLoginCodeCameraDenied;

  /// No description provided for @scanLoginCodeCameraUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This device has no camera that can read a login code.'**
  String get scanLoginCodeCameraUnavailable;

  /// No description provided for @scanLoginCodeUnreadable.
  ///
  /// In en, this message translates to:
  /// **'This is not a Nextcloud login code.'**
  String get scanLoginCodeUnreadable;

  /// No description provided for @scannedLoginRejected.
  ///
  /// In en, this message translates to:
  /// **'The scanned login code could not be used. Create a new one on the server.'**
  String get scannedLoginRejected;

  /// No description provided for @unexpectedError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. No account data was changed.'**
  String get unexpectedError;

  /// No description provided for @accounts.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get accounts;

  /// Tooltip for folding the conversation list away on a wide window
  ///
  /// In en, this message translates to:
  /// **'Hide the conversation list'**
  String get hideConversationList;

  /// Tooltip for bringing the folded conversation list back
  ///
  /// In en, this message translates to:
  /// **'Show the conversation list'**
  String get showConversationList;

  /// No description provided for @conversations.
  ///
  /// In en, this message translates to:
  /// **'Conversations'**
  String get conversations;

  /// No description provided for @addAccount.
  ///
  /// In en, this message translates to:
  /// **'Add account'**
  String get addAccount;

  /// No description provided for @switchAccount.
  ///
  /// In en, this message translates to:
  /// **'Switch account'**
  String get switchAccount;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @syncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing…'**
  String get syncing;

  /// No description provided for @cached.
  ///
  /// In en, this message translates to:
  /// **'Showing saved conversations'**
  String get cached;

  /// No description provided for @noConversations.
  ///
  /// In en, this message translates to:
  /// **'No conversations yet'**
  String get noConversations;

  /// No description provided for @noConversationsBody.
  ///
  /// In en, this message translates to:
  /// **'When a conversation appears on this Nextcloud account, it will be shown here.'**
  String get noConversationsBody;

  /// No description provided for @selectConversation.
  ///
  /// In en, this message translates to:
  /// **'Select a conversation'**
  String get selectConversation;

  /// No description provided for @selectConversationBody.
  ///
  /// In en, this message translates to:
  /// **'Choose a conversation to see its account-scoped details.'**
  String get selectConversationBody;

  /// No description provided for @conversationDetails.
  ///
  /// In en, this message translates to:
  /// **'Conversation details'**
  String get conversationDetails;

  /// No description provided for @server.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get server;

  /// No description provided for @signedInAs.
  ///
  /// In en, this message translates to:
  /// **'Signed in as'**
  String get signedInAs;

  /// No description provided for @unreadMessages.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No unread messages} =1{1 unread message} other{{count} unread messages}}'**
  String unreadMessages(num count);

  /// No description provided for @lastMessageUnavailable.
  ///
  /// In en, this message translates to:
  /// **'New activity'**
  String get lastMessageUnavailable;

  /// No description provided for @syncCredentialMissing.
  ///
  /// In en, this message translates to:
  /// **'This account must be signed in again.'**
  String get syncCredentialMissing;

  /// No description provided for @syncTalkUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Talk is no longer available on this server.'**
  String get syncTalkUnavailable;

  /// No description provided for @syncUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This server does not expose a supported conversation API.'**
  String get syncUnsupported;

  /// No description provided for @syncRateLimited.
  ///
  /// In en, this message translates to:
  /// **'The server asked the app to wait a moment. Syncing resumes on its own.'**
  String get syncRateLimited;

  /// No description provided for @syncUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Conversation sync is temporarily unavailable.'**
  String get syncUnavailable;

  /// No description provided for @syncUpgradeRequired.
  ///
  /// In en, this message translates to:
  /// **'The server must be upgraded before conversations can sync.'**
  String get syncUpgradeRequired;

  /// No description provided for @syncInvalidResponse.
  ///
  /// In en, this message translates to:
  /// **'Saved conversations are kept, but the latest server response was rejected.'**
  String get syncInvalidResponse;

  /// No description provided for @syncNetwork.
  ///
  /// In en, this message translates to:
  /// **'Offline. Saved conversations remain available.'**
  String get syncNetwork;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @chatEmpty.
  ///
  /// In en, this message translates to:
  /// **'No messages yet'**
  String get chatEmpty;

  /// No description provided for @chatEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Messages in this conversation will appear here.'**
  String get chatEmptyBody;

  /// No description provided for @messageHint.
  ///
  /// In en, this message translates to:
  /// **'Write a message'**
  String get messageHint;

  /// No description provided for @sendMessage.
  ///
  /// In en, this message translates to:
  /// **'Send message'**
  String get sendMessage;

  /// No description provided for @emojiAndGifs.
  ///
  /// In en, this message translates to:
  /// **'Emoji, GIFs and stickers'**
  String get emojiAndGifs;

  /// No description provided for @stickerMessageLabel.
  ///
  /// In en, this message translates to:
  /// **'Sticker'**
  String get stickerMessageLabel;

  /// No description provided for @stickerUseInMessage.
  ///
  /// In en, this message translates to:
  /// **'Use in message'**
  String get stickerUseInMessage;

  /// No description provided for @stickerCutoutStep.
  ///
  /// In en, this message translates to:
  /// **'Cutout'**
  String get stickerCutoutStep;

  /// No description provided for @stickerRemoveBackground.
  ///
  /// In en, this message translates to:
  /// **'Remove background'**
  String get stickerRemoveBackground;

  /// No description provided for @stickerFindingSubject.
  ///
  /// In en, this message translates to:
  /// **'Finding the subject…'**
  String get stickerFindingSubject;

  /// No description provided for @stickerManualCutoutHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the object or use a brush to cut it out.'**
  String get stickerManualCutoutHint;

  /// No description provided for @stickerContinueToEffects.
  ///
  /// In en, this message translates to:
  /// **'Continue to effects'**
  String get stickerContinueToEffects;

  /// No description provided for @stickerAddOwn.
  ///
  /// In en, this message translates to:
  /// **'Add a sticker'**
  String get stickerAddOwn;

  /// No description provided for @stickerImportFile.
  ///
  /// In en, this message translates to:
  /// **'Import a finished sticker'**
  String get stickerImportFile;

  /// No description provided for @stickerImportHint.
  ///
  /// In en, this message translates to:
  /// **'PNG, APNG, WebP or GIF'**
  String get stickerImportHint;

  /// No description provided for @stickerImportError.
  ///
  /// In en, this message translates to:
  /// **'Choose a PNG, WebP or GIF up to 24 MB.'**
  String get stickerImportError;

  /// No description provided for @stickerEditorTitle.
  ///
  /// In en, this message translates to:
  /// **'Create sticker'**
  String get stickerEditorTitle;

  /// No description provided for @stickerSelectObject.
  ///
  /// In en, this message translates to:
  /// **'Select object'**
  String get stickerSelectObject;

  /// No description provided for @stickerAddMask.
  ///
  /// In en, this message translates to:
  /// **'Brush in'**
  String get stickerAddMask;

  /// No description provided for @stickerRemoveMask.
  ///
  /// In en, this message translates to:
  /// **'Brush out'**
  String get stickerRemoveMask;

  /// No description provided for @stickerMotionLive.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get stickerMotionLive;

  /// No description provided for @stickerMotionStill.
  ///
  /// In en, this message translates to:
  /// **'Still photo'**
  String get stickerMotionStill;

  /// No description provided for @stickerMotionUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Motion is unavailable for this photo. You can still use the photo.'**
  String get stickerMotionUnavailable;

  /// No description provided for @stickerPickerDragHint.
  ///
  /// In en, this message translates to:
  /// **'Tap to add to your message. Drag onto a bubble to position the sticker.'**
  String get stickerPickerDragHint;

  /// No description provided for @stickerMouseWheelHint.
  ///
  /// In en, this message translates to:
  /// **'While dragging, scroll to resize. Hold Shift and scroll to rotate.'**
  String get stickerMouseWheelHint;

  /// No description provided for @stickerSeparateReplyHint.
  ///
  /// In en, this message translates to:
  /// **'This server cannot attach stickers to messages.'**
  String get stickerSeparateReplyHint;

  /// No description provided for @stickerSendAsReply.
  ///
  /// In en, this message translates to:
  /// **'Send as a separate reply'**
  String get stickerSendAsReply;

  /// No description provided for @stickerSyncFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not sync your stickers'**
  String get stickerSyncFailed;

  /// No description provided for @stickerEffectTitle.
  ///
  /// In en, this message translates to:
  /// **'Effect'**
  String get stickerEffectTitle;

  /// No description provided for @stickerEffectOriginal.
  ///
  /// In en, this message translates to:
  /// **'Original'**
  String get stickerEffectOriginal;

  /// No description provided for @stickerEffectComic.
  ///
  /// In en, this message translates to:
  /// **'Comic'**
  String get stickerEffectComic;

  /// No description provided for @stickerEffectPuffy.
  ///
  /// In en, this message translates to:
  /// **'Puffy'**
  String get stickerEffectPuffy;

  /// No description provided for @stickerEffectShiny.
  ///
  /// In en, this message translates to:
  /// **'Shiny'**
  String get stickerEffectShiny;

  /// No description provided for @stickerDetails.
  ///
  /// In en, this message translates to:
  /// **'Sticker details'**
  String get stickerDetails;

  /// No description provided for @stickerHideOnDevice.
  ///
  /// In en, this message translates to:
  /// **'Hide on this device'**
  String get stickerHideOnDevice;

  /// No description provided for @stickerShowHidden.
  ///
  /// In en, this message translates to:
  /// **'Show hidden stickers'**
  String get stickerShowHidden;

  /// No description provided for @stickerDetailsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Sender details unavailable'**
  String get stickerDetailsUnavailable;

  /// No description provided for @stickerLayerGone.
  ///
  /// In en, this message translates to:
  /// **'This sticker has been removed from the message.'**
  String get stickerLayerGone;

  /// No description provided for @stickerRemoveFromMessage.
  ///
  /// In en, this message translates to:
  /// **'Remove sticker from message'**
  String get stickerRemoveFromMessage;

  /// No description provided for @stickerMyPack.
  ///
  /// In en, this message translates to:
  /// **'My stickers'**
  String get stickerMyPack;

  /// No description provided for @stickerComposePreview.
  ///
  /// In en, this message translates to:
  /// **'Selected sticker'**
  String get stickerComposePreview;

  /// No description provided for @stickerCaptionUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Your text will stay in the composer. This server sends stickers without a caption.'**
  String get stickerCaptionUnsupported;

  /// No description provided for @stickerOutline.
  ///
  /// In en, this message translates to:
  /// **'White outline'**
  String get stickerOutline;

  /// No description provided for @stickerCaption.
  ///
  /// In en, this message translates to:
  /// **'Caption'**
  String get stickerCaption;

  /// No description provided for @stickerSelectHint.
  ///
  /// In en, this message translates to:
  /// **'Tap an object or drag a box around it. Use the brushes to adjust the selection.'**
  String get stickerSelectHint;

  /// No description provided for @stickerImageError.
  ///
  /// In en, this message translates to:
  /// **'This image could not be opened.'**
  String get stickerImageError;

  /// No description provided for @stickerUseSelection.
  ///
  /// In en, this message translates to:
  /// **'Use sticker'**
  String get stickerUseSelection;

  /// No description provided for @stickerUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get stickerUndo;

  /// No description provided for @stickerEditorPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview sticker'**
  String get stickerEditorPreview;

  /// No description provided for @stickerRemoveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not remove the sticker from the message.'**
  String get stickerRemoveFailed;

  /// No description provided for @stickerDragOnlyHint.
  ///
  /// In en, this message translates to:
  /// **'Drag a sticker onto a message.'**
  String get stickerDragOnlyHint;

  /// No description provided for @stickerRemovePlacement.
  ///
  /// In en, this message translates to:
  /// **'Remove from message'**
  String get stickerRemovePlacement;

  /// No description provided for @stickerTab.
  ///
  /// In en, this message translates to:
  /// **'Stickers'**
  String get stickerTab;

  /// No description provided for @stickerCreateFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Create from photo'**
  String get stickerCreateFromGallery;

  /// No description provided for @stickerMakeVariant.
  ///
  /// In en, this message translates to:
  /// **'Make a copy to edit'**
  String get stickerMakeVariant;

  /// No description provided for @stickerRemoveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove this sticker from your collection?'**
  String get stickerRemoveConfirm;

  /// No description provided for @stickerLibraryEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your stickers will appear here.'**
  String get stickerLibraryEmpty;

  /// No description provided for @stickerLibraryFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open your stickers.'**
  String get stickerLibraryFailed;

  /// No description provided for @stickerLibraryFull.
  ///
  /// In en, this message translates to:
  /// **'Your sticker collection is full. Remove a sticker to make room.'**
  String get stickerLibraryFull;

  /// No description provided for @stickerItemLabel.
  ///
  /// In en, this message translates to:
  /// **'Sticker {number}'**
  String stickerItemLabel(int number);

  /// No description provided for @stickerSave.
  ///
  /// In en, this message translates to:
  /// **'Save to my stickers'**
  String get stickerSave;

  /// No description provided for @stickerSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved to your stickers'**
  String get stickerSaved;

  /// No description provided for @stickerPlace.
  ///
  /// In en, this message translates to:
  /// **'Place a sticker'**
  String get stickerPlace;

  /// No description provided for @stickerPlaceConfirm.
  ///
  /// In en, this message translates to:
  /// **'Place on message'**
  String get stickerPlaceConfirm;

  /// No description provided for @stickerSize.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get stickerSize;

  /// No description provided for @stickerAngle.
  ///
  /// In en, this message translates to:
  /// **'Rotation'**
  String get stickerAngle;

  /// No description provided for @stickerPlaceHint.
  ///
  /// In en, this message translates to:
  /// **'Drag to move. Pinch with two fingers or drag the round handle to rotate and resize.'**
  String get stickerPlaceHint;

  /// No description provided for @stickerPlacementFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not place the sticker.'**
  String get stickerPlacementFailed;

  /// No description provided for @stickerSendFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not send sticker'**
  String get stickerSendFailed;

  /// No description provided for @stickerShowAgain.
  ///
  /// In en, this message translates to:
  /// **'Show stickers again'**
  String get stickerShowAgain;

  /// No description provided for @stickerEditPlacement.
  ///
  /// In en, this message translates to:
  /// **'Adjust sticker placement'**
  String get stickerEditPlacement;

  /// No description provided for @stickerReveal.
  ///
  /// In en, this message translates to:
  /// **'Read the message under the sticker'**
  String get stickerReveal;

  /// No description provided for @gifTab.
  ///
  /// In en, this message translates to:
  /// **'GIFs'**
  String get gifTab;

  /// No description provided for @clipboardImageOfferTitle.
  ///
  /// In en, this message translates to:
  /// **'Paste image from clipboard'**
  String get clipboardImageOfferTitle;

  /// No description provided for @clipboardImageLabel.
  ///
  /// In en, this message translates to:
  /// **'Image from clipboard'**
  String get clipboardImageLabel;

  /// No description provided for @clipboardAddToMessage.
  ///
  /// In en, this message translates to:
  /// **'Add to message'**
  String get clipboardAddToMessage;

  /// No description provided for @clipboardImageOfferAttach.
  ///
  /// In en, this message translates to:
  /// **'Add the image to the message'**
  String get clipboardImageOfferAttach;

  /// No description provided for @clipboardImageOfferDismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss the clipboard image'**
  String get clipboardImageOfferDismiss;

  /// No description provided for @clipboardImageOfferSend.
  ///
  /// In en, this message translates to:
  /// **'Send the image'**
  String get clipboardImageOfferSend;

  /// No description provided for @pastedTextAttachFailed.
  ///
  /// In en, this message translates to:
  /// **'The long text could not be attached as a file.'**
  String get pastedTextAttachFailed;

  /// No description provided for @formatMenuTooltip.
  ///
  /// In en, this message translates to:
  /// **'Text formatting'**
  String get formatMenuTooltip;

  /// No description provided for @formatBold.
  ///
  /// In en, this message translates to:
  /// **'Bold'**
  String get formatBold;

  /// No description provided for @formatItalic.
  ///
  /// In en, this message translates to:
  /// **'Italic'**
  String get formatItalic;

  /// No description provided for @formatStrikethrough.
  ///
  /// In en, this message translates to:
  /// **'Strikethrough'**
  String get formatStrikethrough;

  /// No description provided for @formatInlineCode.
  ///
  /// In en, this message translates to:
  /// **'Inline code'**
  String get formatInlineCode;

  /// No description provided for @formatCodeBlock.
  ///
  /// In en, this message translates to:
  /// **'Code block'**
  String get formatCodeBlock;

  /// No description provided for @emojiPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Emoji'**
  String get emojiPickerTitle;

  /// No description provided for @emojiPickerCloseTooltip.
  ///
  /// In en, this message translates to:
  /// **'Close emoji picker'**
  String get emojiPickerCloseTooltip;

  /// No description provided for @emojiManageFavorites.
  ///
  /// In en, this message translates to:
  /// **'Manage favourites'**
  String get emojiManageFavorites;

  /// No description provided for @emojiFinishManagingFavorites.
  ///
  /// In en, this message translates to:
  /// **'Finish managing favourites'**
  String get emojiFinishManagingFavorites;

  /// No description provided for @emojiFavoriteModeHint.
  ///
  /// In en, this message translates to:
  /// **'Tap emoji to add or remove favourites'**
  String get emojiFavoriteModeHint;

  /// No description provided for @emojiAddFavoriteLabel.
  ///
  /// In en, this message translates to:
  /// **'Add to favourites'**
  String get emojiAddFavoriteLabel;

  /// No description provided for @emojiRemoveFavoriteLabel.
  ///
  /// In en, this message translates to:
  /// **'Remove from favourites'**
  String get emojiRemoveFavoriteLabel;

  /// No description provided for @emojiSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search emoji'**
  String get emojiSearchHint;

  /// No description provided for @emojiNoResults.
  ///
  /// In en, this message translates to:
  /// **'No emoji found'**
  String get emojiNoResults;

  /// No description provided for @emojiNoRecents.
  ///
  /// In en, this message translates to:
  /// **'No recently used emoji'**
  String get emojiNoRecents;

  /// No description provided for @emojiNoFavorites.
  ///
  /// In en, this message translates to:
  /// **'No favourite emoji'**
  String get emojiNoFavorites;

  /// No description provided for @emojiComposerCategories.
  ///
  /// In en, this message translates to:
  /// **'Emoji categories'**
  String get emojiComposerCategories;

  /// No description provided for @emojiComposerDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get emojiComposerDone;

  /// No description provided for @emojiComposerFavoriteError.
  ///
  /// In en, this message translates to:
  /// **'Could not save favourites.'**
  String get emojiComposerFavoriteError;

  /// No description provided for @emojiComposerSearchFavorites.
  ///
  /// In en, this message translates to:
  /// **'Search favourites'**
  String get emojiComposerSearchFavorites;

  /// No description provided for @emojiCategoryFavorites.
  ///
  /// In en, this message translates to:
  /// **'Favourites'**
  String get emojiCategoryFavorites;

  /// No description provided for @emojiCategoryRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get emojiCategoryRecent;

  /// No description provided for @emojiCategorySmileys.
  ///
  /// In en, this message translates to:
  /// **'Smileys'**
  String get emojiCategorySmileys;

  /// No description provided for @emojiCategoryPeople.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get emojiCategoryPeople;

  /// No description provided for @emojiCategoryAnimals.
  ///
  /// In en, this message translates to:
  /// **'Animals'**
  String get emojiCategoryAnimals;

  /// No description provided for @emojiCategoryFood.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get emojiCategoryFood;

  /// No description provided for @emojiCategoryActivities.
  ///
  /// In en, this message translates to:
  /// **'Activities'**
  String get emojiCategoryActivities;

  /// No description provided for @emojiCategoryTravel.
  ///
  /// In en, this message translates to:
  /// **'Travel'**
  String get emojiCategoryTravel;

  /// No description provided for @emojiCategoryObjects.
  ///
  /// In en, this message translates to:
  /// **'Objects'**
  String get emojiCategoryObjects;

  /// No description provided for @emojiCategorySymbols.
  ///
  /// In en, this message translates to:
  /// **'Symbols'**
  String get emojiCategorySymbols;

  /// No description provided for @emojiCategoryFlags.
  ///
  /// In en, this message translates to:
  /// **'Flags'**
  String get emojiCategoryFlags;

  /// No description provided for @mentionSuggestionsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No matches'**
  String get mentionSuggestionsEmpty;

  /// No description provided for @mentionSuggestionsError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load suggestions'**
  String get mentionSuggestionsError;

  /// No description provided for @giphyChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking GIF availability…'**
  String get giphyChecking;

  /// No description provided for @giphyRetry.
  ///
  /// In en, this message translates to:
  /// **'Try GIF integration again'**
  String get giphyRetry;

  /// No description provided for @giphyUnavailable.
  ///
  /// In en, this message translates to:
  /// **'GIFs are not available on this server.'**
  String get giphyUnavailable;

  /// No description provided for @giphySearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search GIFs'**
  String get giphySearchHint;

  /// No description provided for @giphyNoResults.
  ///
  /// In en, this message translates to:
  /// **'No GIFs found'**
  String get giphyNoResults;

  /// No description provided for @giphyLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get giphyLoadMore;

  /// No description provided for @giphyPoweredBy.
  ///
  /// In en, this message translates to:
  /// **'Powered by GIPHY'**
  String get giphyPoweredBy;

  /// No description provided for @messageTooLong.
  ///
  /// In en, this message translates to:
  /// **'The message is too long.'**
  String get messageTooLong;

  /// No description provided for @loadOlderMessages.
  ///
  /// In en, this message translates to:
  /// **'Load older messages'**
  String get loadOlderMessages;

  /// No description provided for @loadingOlderMessages.
  ///
  /// In en, this message translates to:
  /// **'Loading older messages…'**
  String get loadingOlderMessages;

  /// No description provided for @jumpToNewestMessages.
  ///
  /// In en, this message translates to:
  /// **'Jump to newest messages'**
  String get jumpToNewestMessages;

  /// No description provided for @silentSendOff.
  ///
  /// In en, this message translates to:
  /// **'Send without notification'**
  String get silentSendOff;

  /// No description provided for @silentSendOn.
  ///
  /// In en, this message translates to:
  /// **'Sending without notification'**
  String get silentSendOn;

  /// No description provided for @chatHistoryGapNotice.
  ///
  /// In en, this message translates to:
  /// **'Some messages are missing here'**
  String get chatHistoryGapNotice;

  /// No description provided for @readOnlyConversation.
  ///
  /// In en, this message translates to:
  /// **'This conversation is read-only.'**
  String get readOnlyConversation;

  /// No description provided for @noChatPermissionConversation.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to post in this conversation.'**
  String get noChatPermissionConversation;

  /// No description provided for @lobbyConversation.
  ///
  /// In en, this message translates to:
  /// **'The conversation has not started yet. You can post once a moderator opens it.'**
  String get lobbyConversation;

  /// No description provided for @deletedMessage.
  ///
  /// In en, this message translates to:
  /// **'Message deleted'**
  String get deletedMessage;

  /// No description provided for @outboxQueued.
  ///
  /// In en, this message translates to:
  /// **'Waiting to send'**
  String get outboxQueued;

  /// No description provided for @outboxSending.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get outboxSending;

  /// No description provided for @outboxRetryable.
  ///
  /// In en, this message translates to:
  /// **'Waiting for a connection'**
  String get outboxRetryable;

  /// No description provided for @inboxMessages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get inboxMessages;

  /// No description provided for @composerTools.
  ///
  /// In en, this message translates to:
  /// **'Message tools'**
  String get composerTools;

  /// No description provided for @inboxAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get inboxAll;

  /// No description provided for @inboxNoActiveCalls.
  ///
  /// In en, this message translates to:
  /// **'No active calls'**
  String get inboxNoActiveCalls;

  /// No description provided for @inboxThreadRooms.
  ///
  /// In en, this message translates to:
  /// **'Choose a conversation to view its threads'**
  String get inboxThreadRooms;

  /// No description provided for @replyInThread.
  ///
  /// In en, this message translates to:
  /// **'Reply in thread'**
  String get replyInThread;

  /// No description provided for @outboxAwaitingConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Awaiting confirmation'**
  String get outboxAwaitingConfirmation;

  /// No description provided for @outboxConfirmationMissing.
  ///
  /// In en, this message translates to:
  /// **'No confirmation received'**
  String get outboxConfirmationMissing;

  /// No description provided for @outboxSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip message'**
  String get outboxSkip;

  /// No description provided for @outboxSkipDescription.
  ///
  /// In en, this message translates to:
  /// **'This message will disappear from the queue so later messages can send. If the server confirms it later, it will appear in the conversation.'**
  String get outboxSkipDescription;

  /// No description provided for @outboxSkipFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t skip the message.'**
  String get outboxSkipFailed;

  /// No description provided for @outboxFailed.
  ///
  /// In en, this message translates to:
  /// **'Message could not be sent'**
  String get outboxFailed;

  /// No description provided for @messageSent.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get messageSent;

  /// No description provided for @messageRead.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get messageRead;

  /// No description provided for @retrySend.
  ///
  /// In en, this message translates to:
  /// **'Retry sending'**
  String get retrySend;

  /// No description provided for @resendMessage.
  ///
  /// In en, this message translates to:
  /// **'Resend message'**
  String get resendMessage;

  /// No description provided for @duplicateRiskTitle.
  ///
  /// In en, this message translates to:
  /// **'Send this message again?'**
  String get duplicateRiskTitle;

  /// No description provided for @duplicateRiskBody.
  ///
  /// In en, this message translates to:
  /// **'The first attempt may have reached the server. Sending again can create a duplicate message.'**
  String get duplicateRiskBody;

  /// No description provided for @confirmResend.
  ///
  /// In en, this message translates to:
  /// **'Send again'**
  String get confirmResend;

  /// No description provided for @chatUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This server does not expose a supported chat API.'**
  String get chatUnsupported;

  /// No description provided for @chatUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Chat is temporarily unavailable. Saved messages remain visible.'**
  String get chatUnavailable;

  /// No description provided for @chatInvalidResponse.
  ///
  /// In en, this message translates to:
  /// **'Saved messages are kept, but the latest chat response was rejected.'**
  String get chatInvalidResponse;

  /// No description provided for @thread.
  ///
  /// In en, this message translates to:
  /// **'Thread'**
  String get thread;

  /// No description provided for @threadReplies.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 reply} other{{count} replies}}'**
  String threadReplies(num count);

  /// No description provided for @threadNoReplies.
  ///
  /// In en, this message translates to:
  /// **'No replies yet'**
  String get threadNoReplies;

  /// No description provided for @openThread.
  ///
  /// In en, this message translates to:
  /// **'Open thread'**
  String get openThread;

  /// No description provided for @threadManagementTitle.
  ///
  /// In en, this message translates to:
  /// **'Threads'**
  String get threadManagementTitle;

  /// No description provided for @threadManagementOpenTooltip.
  ///
  /// In en, this message translates to:
  /// **'Manage threads'**
  String get threadManagementOpenTooltip;

  /// No description provided for @threadManagementRecentTab.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get threadManagementRecentTab;

  /// No description provided for @threadManagementSubscribedTab.
  ///
  /// In en, this message translates to:
  /// **'Subscribed'**
  String get threadManagementSubscribedTab;

  /// No description provided for @threadManagementRecentEmpty.
  ///
  /// In en, this message translates to:
  /// **'No recent threads'**
  String get threadManagementRecentEmpty;

  /// No description provided for @threadManagementRecentEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Replying to a message does not start a thread. One appears here once you start it from a message.'**
  String get threadManagementRecentEmptyBody;

  /// No description provided for @threadManagementSubscribedEmpty.
  ///
  /// In en, this message translates to:
  /// **'No subscribed threads'**
  String get threadManagementSubscribedEmpty;

  /// No description provided for @threadManagementSubscribedEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Threads you follow across this account appear here, including ones from other conversations.'**
  String get threadManagementSubscribedEmptyBody;

  /// No description provided for @threadManagementConversationMissing.
  ///
  /// In en, this message translates to:
  /// **'This conversation is not available on this device yet.'**
  String get threadManagementConversationMissing;

  /// No description provided for @threadManagementDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Thread details'**
  String get threadManagementDetailTitle;

  /// No description provided for @threadManagementRenameDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Rename thread'**
  String get threadManagementRenameDialogTitle;

  /// No description provided for @threadManagementRenameAction.
  ///
  /// In en, this message translates to:
  /// **'Rename thread'**
  String get threadManagementRenameAction;

  /// No description provided for @threadManagementNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Thread name'**
  String get threadManagementNameLabel;

  /// No description provided for @threadManagementNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a thread name.'**
  String get threadManagementNameRequired;

  /// No description provided for @threadManagementActionsNeedConnection.
  ///
  /// In en, this message translates to:
  /// **'Connect to the server to check which thread actions are available.'**
  String get threadManagementActionsNeedConnection;

  /// No description provided for @threadManagementUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This server does not support thread management.'**
  String get threadManagementUnsupported;

  /// No description provided for @threadManagementPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to change this thread.'**
  String get threadManagementPermissionDenied;

  /// No description provided for @threadManagementNotFound.
  ///
  /// In en, this message translates to:
  /// **'The thread is no longer available on the server.'**
  String get threadManagementNotFound;

  /// No description provided for @threadManagementAmbiguous.
  ///
  /// In en, this message translates to:
  /// **'The server may have applied the change. Refresh the thread before trying again.'**
  String get threadManagementAmbiguous;

  /// No description provided for @threadManagementOpenUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The thread could not be opened from the validated server response.'**
  String get threadManagementOpenUnavailable;

  /// No description provided for @edited.
  ///
  /// In en, this message translates to:
  /// **'edited'**
  String get edited;

  /// No description provided for @attachment.
  ///
  /// In en, this message translates to:
  /// **'Attachment'**
  String get attachment;

  /// No description provided for @attachmentPreviewAction.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get attachmentPreviewAction;

  /// No description provided for @attachmentOpenAction.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get attachmentOpenAction;

  /// No description provided for @attachmentSaveAction.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get attachmentSaveAction;

  /// No description provided for @attachmentShareAction.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get attachmentShareAction;

  /// No description provided for @previewAttachment.
  ///
  /// In en, this message translates to:
  /// **'Preview attachment'**
  String get previewAttachment;

  /// No description provided for @openAttachment.
  ///
  /// In en, this message translates to:
  /// **'Open attachment'**
  String get openAttachment;

  /// No description provided for @openLocation.
  ///
  /// In en, this message translates to:
  /// **'Open location: {name}'**
  String openLocation(String name);

  /// No description provided for @shareLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get shareLocation;

  /// No description provided for @sharedLocationDefaultName.
  ///
  /// In en, this message translates to:
  /// **'Shared location'**
  String get sharedLocationDefaultName;

  /// No description provided for @locationConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Share current location?'**
  String get locationConfirmTitle;

  /// No description provided for @locationCoordinates.
  ///
  /// In en, this message translates to:
  /// **'{latitude}, {longitude}'**
  String locationCoordinates(String latitude, String longitude);

  /// No description provided for @locationPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Location access was denied.'**
  String get locationPermissionDenied;

  /// No description provided for @locationPermissionDeniedForever.
  ///
  /// In en, this message translates to:
  /// **'Location access is disabled in system settings.'**
  String get locationPermissionDeniedForever;

  /// No description provided for @openAppSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get openAppSettings;

  /// No description provided for @openAppSettingsFailed.
  ///
  /// In en, this message translates to:
  /// **'The system settings could not be opened.'**
  String get openAppSettingsFailed;

  /// No description provided for @locationServicesDisabled.
  ///
  /// In en, this message translates to:
  /// **'Turn on location services and try again.'**
  String get locationServicesDisabled;

  /// No description provided for @locationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The current location could not be determined.'**
  String get locationUnavailable;

  /// No description provided for @locationShareFailed.
  ///
  /// In en, this message translates to:
  /// **'The location could not be shared.'**
  String get locationShareFailed;

  /// No description provided for @locationShareAmbiguous.
  ///
  /// In en, this message translates to:
  /// **'The server may have received the location. Check the chat before trying again.'**
  String get locationShareAmbiguous;

  /// No description provided for @locationShared.
  ///
  /// In en, this message translates to:
  /// **'Location shared.'**
  String get locationShared;

  /// No description provided for @locationPickerMenuAction.
  ///
  /// In en, this message translates to:
  /// **'Location on a map'**
  String get locationPickerMenuAction;

  /// No description provided for @locationPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a location'**
  String get locationPickerTitle;

  /// No description provided for @locationPickerUse.
  ///
  /// In en, this message translates to:
  /// **'Use this location'**
  String get locationPickerUse;

  /// No description provided for @locationPickerName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get locationPickerName;

  /// No description provided for @locationPickerLatitude.
  ///
  /// In en, this message translates to:
  /// **'Latitude'**
  String get locationPickerLatitude;

  /// No description provided for @locationPickerLongitude.
  ///
  /// In en, this message translates to:
  /// **'Longitude'**
  String get locationPickerLongitude;

  /// No description provided for @locationPickerCoordinatesInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a latitude from -90 to 90 and a longitude from -180 to 180.'**
  String get locationPickerCoordinatesInvalid;

  /// No description provided for @locationPickerCoordinatesZero.
  ///
  /// In en, this message translates to:
  /// **'0, 0 is a point in the ocean, not a place. Choose where you mean first.'**
  String get locationPickerCoordinatesZero;

  /// No description provided for @locationPickerCurrent.
  ///
  /// In en, this message translates to:
  /// **'Use current location'**
  String get locationPickerCurrent;

  /// No description provided for @locationPickerZoomIn.
  ///
  /// In en, this message translates to:
  /// **'Zoom in'**
  String get locationPickerZoomIn;

  /// No description provided for @locationPickerZoomOut.
  ///
  /// In en, this message translates to:
  /// **'Zoom out'**
  String get locationPickerZoomOut;

  /// No description provided for @locationPickerLoadMap.
  ///
  /// In en, this message translates to:
  /// **'Load the OpenStreetMap background (sends the coordinates shown)'**
  String get locationPickerLoadMap;

  /// No description provided for @locationSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search for a place'**
  String get locationSearchHint;

  /// No description provided for @locationSearchSubmit.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get locationSearchSubmit;

  /// No description provided for @locationSearchUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The place search is unavailable. Enter coordinates instead.'**
  String get locationSearchUnavailable;

  /// No description provided for @locationSearchNoResults.
  ///
  /// In en, this message translates to:
  /// **'No place matches that name.'**
  String get locationSearchNoResults;

  /// No description provided for @locationSearchTooFast.
  ///
  /// In en, this message translates to:
  /// **'Wait a second before searching again.'**
  String get locationSearchTooFast;

  /// No description provided for @outOfOffice.
  ///
  /// In en, this message translates to:
  /// **'{user} is out of office and might not respond.'**
  String outOfOffice(String user);

  /// No description provided for @absencePeriod.
  ///
  /// In en, this message translates to:
  /// **'Absence period: {startDate} – {endDate}'**
  String absencePeriod(String startDate, String endDate);

  /// No description provided for @absenceReplacement.
  ///
  /// In en, this message translates to:
  /// **'Replacement: {name}'**
  String absenceReplacement(String name);

  /// No description provided for @upcomingEventDefaultTitle.
  ///
  /// In en, this message translates to:
  /// **'Upcoming event'**
  String get upcomingEventDefaultTitle;

  /// No description provided for @dismissUpcomingEvent.
  ///
  /// In en, this message translates to:
  /// **'Dismiss upcoming event'**
  String get dismissUpcomingEvent;

  /// No description provided for @contactAttachment.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get contactAttachment;

  /// No description provided for @openContact.
  ///
  /// In en, this message translates to:
  /// **'Open contact: {name}'**
  String openContact(String name);

  /// No description provided for @imageAttachment.
  ///
  /// In en, this message translates to:
  /// **'Image attachment'**
  String get imageAttachment;

  /// No description provided for @openImage.
  ///
  /// In en, this message translates to:
  /// **'Open image'**
  String get openImage;

  /// No description provided for @loadingImage.
  ///
  /// In en, this message translates to:
  /// **'Loading image…'**
  String get loadingImage;

  /// No description provided for @imageLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'The image could not be loaded.'**
  String get imageLoadFailed;

  /// Shown in place of a picture when the server has no preview and the original is too large to show inline.
  ///
  /// In en, this message translates to:
  /// **'No preview is available. Tap to open the file.'**
  String get imagePreviewUnavailable;

  /// No description provided for @zoomOut.
  ///
  /// In en, this message translates to:
  /// **'Zoom out'**
  String get zoomOut;

  /// No description provided for @resetZoom.
  ///
  /// In en, this message translates to:
  /// **'Reset zoom'**
  String get resetZoom;

  /// No description provided for @zoomIn.
  ///
  /// In en, this message translates to:
  /// **'Zoom in'**
  String get zoomIn;

  /// No description provided for @attachImage.
  ///
  /// In en, this message translates to:
  /// **'Attach image'**
  String get attachImage;

  /// No description provided for @preparingImage.
  ///
  /// In en, this message translates to:
  /// **'Preparing attachment…'**
  String get preparingImage;

  /// No description provided for @imageUploadQueued.
  ///
  /// In en, this message translates to:
  /// **'Waiting to upload'**
  String get imageUploadQueued;

  /// No description provided for @attachmentReadyToSend.
  ///
  /// In en, this message translates to:
  /// **'Ready to send with your message'**
  String get attachmentReadyToSend;

  /// No description provided for @attachmentBatchTitle.
  ///
  /// In en, this message translates to:
  /// **'{count} attachments'**
  String attachmentBatchTitle(int count);

  /// No description provided for @attachmentBatchProgress.
  ///
  /// In en, this message translates to:
  /// **'{sent} of {total} sent'**
  String attachmentBatchProgress(int sent, int total);

  /// No description provided for @attachmentBatchSending.
  ///
  /// In en, this message translates to:
  /// **'Sending attachments…'**
  String get attachmentBatchSending;

  /// No description provided for @attachmentBatchDetails.
  ///
  /// In en, this message translates to:
  /// **'Attachment details'**
  String get attachmentBatchDetails;

  /// No description provided for @settingsUpdateCheckNow.
  ///
  /// In en, this message translates to:
  /// **'Check now'**
  String get settingsUpdateCheckNow;

  /// No description provided for @previousAttachments.
  ///
  /// In en, this message translates to:
  /// **'Previous attachments'**
  String get previousAttachments;

  /// No description provided for @nextAttachments.
  ///
  /// In en, this message translates to:
  /// **'Next attachments'**
  String get nextAttachments;

  /// No description provided for @dropAttachmentsHere.
  ///
  /// In en, this message translates to:
  /// **'Drop files to add attachments'**
  String get dropAttachmentsHere;

  /// No description provided for @preparingAttachments.
  ///
  /// In en, this message translates to:
  /// **'Preparing attachments ({count})…'**
  String preparingAttachments(int count);

  /// No description provided for @attachmentActionFailed.
  ///
  /// In en, this message translates to:
  /// **'The attachment changed while processing the action. Please try again.'**
  String get attachmentActionFailed;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @uploadingImage.
  ///
  /// In en, this message translates to:
  /// **'Uploading… {percent}%'**
  String uploadingImage(int percent);

  /// No description provided for @confirmingAttachment.
  ///
  /// In en, this message translates to:
  /// **'Confirming the attachment…'**
  String get confirmingAttachment;

  /// No description provided for @cancellingUpload.
  ///
  /// In en, this message translates to:
  /// **'Cancelling upload…'**
  String get cancellingUpload;

  /// No description provided for @imageSent.
  ///
  /// In en, this message translates to:
  /// **'Attachment sent'**
  String get imageSent;

  /// No description provided for @imageUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'The attachment could not be sent.'**
  String get imageUploadFailed;

  /// No description provided for @imageUploadFailedQuota.
  ///
  /// In en, this message translates to:
  /// **'The attachment could not be sent: storage quota exceeded.'**
  String get imageUploadFailedQuota;

  /// No description provided for @imageUploadFailedTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The attachment could not be sent: the server refuses uploads of this size.'**
  String get imageUploadFailedTooLarge;

  /// No description provided for @imageUploadFailedPermission.
  ///
  /// In en, this message translates to:
  /// **'The attachment could not be sent: you do not have permission to upload files here.'**
  String get imageUploadFailedPermission;

  /// No description provided for @uploadCancelled.
  ///
  /// In en, this message translates to:
  /// **'Upload cancelled'**
  String get uploadCancelled;

  /// No description provided for @participantAvatarGuest.
  ///
  /// In en, this message translates to:
  /// **'Guest'**
  String get participantAvatarGuest;

  /// No description provided for @participantAvatarBot.
  ///
  /// In en, this message translates to:
  /// **'Bot'**
  String get participantAvatarBot;

  /// No description provided for @participantAvatarBridge.
  ///
  /// In en, this message translates to:
  /// **'Bridge participant'**
  String get participantAvatarBridge;

  /// No description provided for @participantAvatarSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get participantAvatarSystem;

  /// No description provided for @participantAvatarUnknown.
  ///
  /// In en, this message translates to:
  /// **'Participant'**
  String get participantAvatarUnknown;

  /// No description provided for @cancelReply.
  ///
  /// In en, this message translates to:
  /// **'Cancel reply'**
  String get cancelReply;

  /// No description provided for @replyingTo.
  ///
  /// In en, this message translates to:
  /// **'Replying to {name}'**
  String replyingTo(Object name);

  /// No description provided for @mediaCapabilityChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking attachment support…'**
  String get mediaCapabilityChecking;

  /// No description provided for @mediaCapabilityUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Attachments are temporarily unavailable.'**
  String get mediaCapabilityUnavailable;

  /// No description provided for @retryMediaCapabilities.
  ///
  /// In en, this message translates to:
  /// **'Try attachments again'**
  String get retryMediaCapabilities;

  /// No description provided for @recordVoiceMessage.
  ///
  /// In en, this message translates to:
  /// **'Record voice message'**
  String get recordVoiceMessage;

  /// No description provided for @stopVoiceRecording.
  ///
  /// In en, this message translates to:
  /// **'Stop recording'**
  String get stopVoiceRecording;

  /// No description provided for @playVoiceMessage.
  ///
  /// In en, this message translates to:
  /// **'Play voice message'**
  String get playVoiceMessage;

  /// No description provided for @stopVoiceMessage.
  ///
  /// In en, this message translates to:
  /// **'Stop voice message'**
  String get stopVoiceMessage;

  /// No description provided for @playVoicePreview.
  ///
  /// In en, this message translates to:
  /// **'Play voice message preview'**
  String get playVoicePreview;

  /// No description provided for @cancelVoiceMessage.
  ///
  /// In en, this message translates to:
  /// **'Cancel voice message'**
  String get cancelVoiceMessage;

  /// No description provided for @sendVoiceMessage.
  ///
  /// In en, this message translates to:
  /// **'Send voice message'**
  String get sendVoiceMessage;

  /// No description provided for @voiceMessageQueued.
  ///
  /// In en, this message translates to:
  /// **'Voice message waiting to send'**
  String get voiceMessageQueued;

  /// No description provided for @voiceUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Voice messages are not supported in this conversation.'**
  String get voiceUnsupported;

  /// No description provided for @voicePermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Microphone access was denied.'**
  String get voicePermissionDenied;

  /// No description provided for @voicePermissionPermanentlyDenied.
  ///
  /// In en, this message translates to:
  /// **'Allow microphone access in system settings.'**
  String get voicePermissionPermanentlyDenied;

  /// No description provided for @voicePermissionRequestFailed.
  ///
  /// In en, this message translates to:
  /// **'Microphone access could not be checked.'**
  String get voicePermissionRequestFailed;

  /// No description provided for @voiceRecordingFailed.
  ///
  /// In en, this message translates to:
  /// **'The voice message could not be recorded.'**
  String get voiceRecordingFailed;

  /// No description provided for @voiceInvalidRecording.
  ///
  /// In en, this message translates to:
  /// **'The recording is empty or unsupported.'**
  String get voiceInvalidRecording;

  /// No description provided for @voicePlaybackFailed.
  ///
  /// In en, this message translates to:
  /// **'The recording preview could not be played.'**
  String get voicePlaybackFailed;

  /// No description provided for @voiceMessagePlaybackFailed.
  ///
  /// In en, this message translates to:
  /// **'The voice message could not be played.'**
  String get voiceMessagePlaybackFailed;

  /// No description provided for @voicePlaybackPosition.
  ///
  /// In en, this message translates to:
  /// **'{position} of {duration}'**
  String voicePlaybackPosition(Object duration, Object position);

  /// No description provided for @voiceSendFailed.
  ///
  /// In en, this message translates to:
  /// **'The voice message could not be queued.'**
  String get voiceSendFailed;

  /// No description provided for @voiceCleanupFailed.
  ///
  /// In en, this message translates to:
  /// **'The recording could not be removed safely.'**
  String get voiceCleanupFailed;

  /// No description provided for @transcribeVoiceMessage.
  ///
  /// In en, this message translates to:
  /// **'Transcribe'**
  String get transcribeVoiceMessage;

  /// No description provided for @cancelVoiceTranscription.
  ///
  /// In en, this message translates to:
  /// **'Cancel transcription'**
  String get cancelVoiceTranscription;

  /// No description provided for @voiceTranscriptionRunning.
  ///
  /// In en, this message translates to:
  /// **'Transcribing the voice message…'**
  String get voiceTranscriptionRunning;

  /// No description provided for @copyVoiceTranscript.
  ///
  /// In en, this message translates to:
  /// **'Copy transcription'**
  String get copyVoiceTranscript;

  /// No description provided for @voiceTranscriptCopied.
  ///
  /// In en, this message translates to:
  /// **'Transcription copied to clipboard'**
  String get voiceTranscriptCopied;

  /// No description provided for @voiceTranscriptionDenied.
  ///
  /// In en, this message translates to:
  /// **'Speech recognition permission was denied.'**
  String get voiceTranscriptionDenied;

  /// No description provided for @voiceTranscriptionRestricted.
  ///
  /// In en, this message translates to:
  /// **'Speech recognition is restricted on this device.'**
  String get voiceTranscriptionRestricted;

  /// No description provided for @voiceTranscriptionUnavailable.
  ///
  /// In en, this message translates to:
  /// **'On-device speech recognition is unavailable.'**
  String get voiceTranscriptionUnavailable;

  /// No description provided for @voiceTranscriptionInvalidFile.
  ///
  /// In en, this message translates to:
  /// **'This voice message cannot be transcribed.'**
  String get voiceTranscriptionInvalidFile;

  /// No description provided for @voiceTranscriptionFailed.
  ///
  /// In en, this message translates to:
  /// **'The voice message could not be transcribed.'**
  String get voiceTranscriptionFailed;

  /// No description provided for @presenceOnline.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get presenceOnline;

  /// No description provided for @presenceAway.
  ///
  /// In en, this message translates to:
  /// **'Away'**
  String get presenceAway;

  /// No description provided for @presenceBusy.
  ///
  /// In en, this message translates to:
  /// **'Busy'**
  String get presenceBusy;

  /// No description provided for @presenceDoNotDisturb.
  ///
  /// In en, this message translates to:
  /// **'Do not disturb'**
  String get presenceDoNotDisturb;

  /// No description provided for @roomDetailsOpenTooltip.
  ///
  /// In en, this message translates to:
  /// **'Conversation details'**
  String get roomDetailsOpenTooltip;

  /// No description provided for @roomDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Conversation details'**
  String get roomDetailsTitle;

  /// No description provided for @roomDetailsDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get roomDetailsDescriptionLabel;

  /// No description provided for @roomDetailsTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get roomDetailsTypeLabel;

  /// No description provided for @roomDetailsTypeOneToOne.
  ///
  /// In en, this message translates to:
  /// **'One-to-one conversation'**
  String get roomDetailsTypeOneToOne;

  /// No description provided for @roomDetailsTypeGroup.
  ///
  /// In en, this message translates to:
  /// **'Group conversation'**
  String get roomDetailsTypeGroup;

  /// No description provided for @roomDetailsTypePublic.
  ///
  /// In en, this message translates to:
  /// **'Public channel'**
  String get roomDetailsTypePublic;

  /// No description provided for @roomDetailsTypeChangelog.
  ///
  /// In en, this message translates to:
  /// **'Changelog'**
  String get roomDetailsTypeChangelog;

  /// No description provided for @roomDetailsTypeFormerOneToOne.
  ///
  /// In en, this message translates to:
  /// **'Former one-to-one conversation'**
  String get roomDetailsTypeFormerOneToOne;

  /// No description provided for @roomDetailsTypeNoteToSelf.
  ///
  /// In en, this message translates to:
  /// **'Note to self'**
  String get roomDetailsTypeNoteToSelf;

  /// No description provided for @roomDetailsTypeUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get roomDetailsTypeUnknown;

  /// No description provided for @roomDetailsReadOnlyLabel.
  ///
  /// In en, this message translates to:
  /// **'Read-only'**
  String get roomDetailsReadOnlyLabel;

  /// No description provided for @roomDetailsReadOnlyYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get roomDetailsReadOnlyYes;

  /// No description provided for @roomDetailsReadOnlyNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get roomDetailsReadOnlyNo;

  /// No description provided for @roomDetailsNotificationLabel.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get roomDetailsNotificationLabel;

  /// No description provided for @roomDetailsNotificationDefault.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get roomDetailsNotificationDefault;

  /// No description provided for @roomDetailsNotificationAlways.
  ///
  /// In en, this message translates to:
  /// **'All messages'**
  String get roomDetailsNotificationAlways;

  /// No description provided for @roomDetailsNotificationMention.
  ///
  /// In en, this message translates to:
  /// **'Mentions only'**
  String get roomDetailsNotificationMention;

  /// No description provided for @roomDetailsNotificationNever.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get roomDetailsNotificationNever;

  /// No description provided for @roomDetailsNotificationUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get roomDetailsNotificationUnknown;

  /// No description provided for @roomDetailsCallNotificationsLabel.
  ///
  /// In en, this message translates to:
  /// **'Call notifications'**
  String get roomDetailsCallNotificationsLabel;

  /// No description provided for @roomDetailsCallNotificationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Notify me when a call starts'**
  String get roomDetailsCallNotificationsSubtitle;

  /// No description provided for @roomDetailsMessageExpirationLabel.
  ///
  /// In en, this message translates to:
  /// **'Message expiration'**
  String get roomDetailsMessageExpirationLabel;

  /// No description provided for @roomDetailsMessageExpirationDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Set message expiration'**
  String get roomDetailsMessageExpirationDialogTitle;

  /// No description provided for @roomDetailsMessageExpirationHint.
  ///
  /// In en, this message translates to:
  /// **'Shared files will no longer be shared in this conversation, but the owner\'s files will not be deleted.'**
  String get roomDetailsMessageExpirationHint;

  /// No description provided for @roomDetailsMessageExpirationOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get roomDetailsMessageExpirationOff;

  /// No description provided for @roomDetailsMessageExpirationOneHour.
  ///
  /// In en, this message translates to:
  /// **'1 hour'**
  String get roomDetailsMessageExpirationOneHour;

  /// No description provided for @roomDetailsMessageExpirationEightHours.
  ///
  /// In en, this message translates to:
  /// **'8 hours'**
  String get roomDetailsMessageExpirationEightHours;

  /// No description provided for @roomDetailsMessageExpirationOneDay.
  ///
  /// In en, this message translates to:
  /// **'1 day'**
  String get roomDetailsMessageExpirationOneDay;

  /// No description provided for @roomDetailsMessageExpirationOneWeek.
  ///
  /// In en, this message translates to:
  /// **'1 week'**
  String get roomDetailsMessageExpirationOneWeek;

  /// No description provided for @roomDetailsMessageExpirationFourWeeks.
  ///
  /// In en, this message translates to:
  /// **'4 weeks'**
  String get roomDetailsMessageExpirationFourWeeks;

  /// No description provided for @roomDetailsMessageExpirationCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom ({seconds} seconds)'**
  String roomDetailsMessageExpirationCustom(int seconds);

  /// No description provided for @roomDetailsMessageExpirationRejected.
  ///
  /// In en, this message translates to:
  /// **'The server rejected this expiration setting.'**
  String get roomDetailsMessageExpirationRejected;

  /// No description provided for @roomDetailsParticipantsHeader.
  ///
  /// In en, this message translates to:
  /// **'Participants'**
  String get roomDetailsParticipantsHeader;

  /// No description provided for @roomDetailsAddParticipant.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get roomDetailsAddParticipant;

  /// No description provided for @roomDetailsAddParticipantTitle.
  ///
  /// In en, this message translates to:
  /// **'Add to the conversation'**
  String get roomDetailsAddParticipantTitle;

  /// No description provided for @roomDetailsAddParticipantSearch.
  ///
  /// In en, this message translates to:
  /// **'Search for people and groups'**
  String get roomDetailsAddParticipantSearch;

  /// No description provided for @roomDetailsAddParticipantEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nobody matches'**
  String get roomDetailsAddParticipantEmpty;

  /// No description provided for @roomDetailsAddParticipantAdded.
  ///
  /// In en, this message translates to:
  /// **'{name} was added'**
  String roomDetailsAddParticipantAdded(String name);

  /// No description provided for @roomDetailsParticipantsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 participant} other{{count} participants}}'**
  String roomDetailsParticipantsCount(int count);

  /// No description provided for @roomDetailsParticipantsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No participants found.'**
  String get roomDetailsParticipantsEmpty;

  /// No description provided for @roomDetailsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Participants could not be loaded.'**
  String get roomDetailsLoadError;

  /// No description provided for @roomDetailsRoleOwner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get roomDetailsRoleOwner;

  /// No description provided for @roomDetailsRoleModerator.
  ///
  /// In en, this message translates to:
  /// **'Moderator'**
  String get roomDetailsRoleModerator;

  /// No description provided for @roomDetailsRoleUser.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get roomDetailsRoleUser;

  /// No description provided for @roomDetailsRoleGuest.
  ///
  /// In en, this message translates to:
  /// **'Guest'**
  String get roomDetailsRoleGuest;

  /// No description provided for @roomDetailsRoleGuestModerator.
  ///
  /// In en, this message translates to:
  /// **'Guest moderator'**
  String get roomDetailsRoleGuestModerator;

  /// No description provided for @roomDetailsRoleUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown role'**
  String get roomDetailsRoleUnknown;

  /// No description provided for @roomDetailsActionsHeader.
  ///
  /// In en, this message translates to:
  /// **'Conversation settings'**
  String get roomDetailsActionsHeader;

  /// No description provided for @roomDetailsRenameAction.
  ///
  /// In en, this message translates to:
  /// **'Rename conversation'**
  String get roomDetailsRenameAction;

  /// No description provided for @roomDetailsRenameDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Rename conversation'**
  String get roomDetailsRenameDialogTitle;

  /// No description provided for @roomDetailsRenameFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get roomDetailsRenameFieldLabel;

  /// No description provided for @roomDetailsDescriptionEditAction.
  ///
  /// In en, this message translates to:
  /// **'Edit description'**
  String get roomDetailsDescriptionEditAction;

  /// No description provided for @roomDetailsDescriptionDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit description'**
  String get roomDetailsDescriptionDialogTitle;

  /// No description provided for @roomDetailsDescriptionFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get roomDetailsDescriptionFieldLabel;

  /// No description provided for @roomDetailsSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get roomDetailsSave;

  /// No description provided for @roomDetailsNotificationDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Notification level'**
  String get roomDetailsNotificationDialogTitle;

  /// No description provided for @roomDetailsFavoriteLabel.
  ///
  /// In en, this message translates to:
  /// **'Favourite conversation'**
  String get roomDetailsFavoriteLabel;

  /// No description provided for @roomDetailsImportantLabel.
  ///
  /// In en, this message translates to:
  /// **'Important conversation'**
  String get roomDetailsImportantLabel;

  /// No description provided for @roomDetailsImportantSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Notify me even while Do Not Disturb is active'**
  String get roomDetailsImportantSubtitle;

  /// No description provided for @roomDetailsSensitiveLabel.
  ///
  /// In en, this message translates to:
  /// **'Sensitive conversation'**
  String get roomDetailsSensitiveLabel;

  /// No description provided for @roomDetailsSensitiveSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Hide the last message and notification previews'**
  String get roomDetailsSensitiveSubtitle;

  /// No description provided for @roomDetailsSensitiveClassifiedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Required for classified conversations'**
  String get roomDetailsSensitiveClassifiedSubtitle;

  /// No description provided for @roomDetailsSensitiveRejected.
  ///
  /// In en, this message translates to:
  /// **'This conversation must keep message previews hidden.'**
  String get roomDetailsSensitiveRejected;

  /// No description provided for @roomDetailsLeaveAction.
  ///
  /// In en, this message translates to:
  /// **'Leave conversation'**
  String get roomDetailsLeaveAction;

  /// No description provided for @roomDetailsLeaveDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave conversation?'**
  String get roomDetailsLeaveDialogTitle;

  /// No description provided for @roomDetailsLeaveDialogMessage.
  ///
  /// In en, this message translates to:
  /// **'You will stop receiving new messages from this conversation until someone invites you back.'**
  String get roomDetailsLeaveDialogMessage;

  /// No description provided for @roomDetailsLeaveDialogConfirm.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get roomDetailsLeaveDialogConfirm;

  /// No description provided for @roomDetailsActionErrorGeneric.
  ///
  /// In en, this message translates to:
  /// **'The change could not be saved. Please try again.'**
  String get roomDetailsActionErrorGeneric;

  /// No description provided for @roomDetailsActionErrorReauth.
  ///
  /// In en, this message translates to:
  /// **'Please sign in again to make this change.'**
  String get roomDetailsActionErrorReauth;

  /// No description provided for @roomDetailsActionErrorForbidden.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have permission to do this.'**
  String get roomDetailsActionErrorForbidden;

  /// No description provided for @roomDetailsActionErrorRoomMissing.
  ///
  /// In en, this message translates to:
  /// **'This conversation no longer exists.'**
  String get roomDetailsActionErrorRoomMissing;

  /// No description provided for @roomDetailsLeaveRejected.
  ///
  /// In en, this message translates to:
  /// **'You can\'t leave until another moderator is promoted.'**
  String get roomDetailsLeaveRejected;

  /// No description provided for @roomDetailsBotsTitle.
  ///
  /// In en, this message translates to:
  /// **'Bots'**
  String get roomDetailsBotsTitle;

  /// No description provided for @roomDetailsBotsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No bots are available for this conversation.'**
  String get roomDetailsBotsEmpty;

  /// No description provided for @roomDetailsBotEnabled.
  ///
  /// In en, this message translates to:
  /// **'Enabled'**
  String get roomDetailsBotEnabled;

  /// No description provided for @roomDetailsBotDisabled.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get roomDetailsBotDisabled;

  /// No description provided for @roomDetailsBotEnable.
  ///
  /// In en, this message translates to:
  /// **'Enable bot'**
  String get roomDetailsBotEnable;

  /// No description provided for @roomDetailsBotDisable.
  ///
  /// In en, this message translates to:
  /// **'Disable bot'**
  String get roomDetailsBotDisable;

  /// No description provided for @roomDetailsBotUpdating.
  ///
  /// In en, this message translates to:
  /// **'Updating bot…'**
  String get roomDetailsBotUpdating;

  /// No description provided for @roomDetailsBotsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Bots could not be loaded.'**
  String get roomDetailsBotsLoadFailed;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsAccountsSection.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get settingsAccountsSection;

  /// No description provided for @settingsAccountSelected.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get settingsAccountSelected;

  /// No description provided for @settingsAccountsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Accounts could not be loaded.'**
  String get settingsAccountsLoadFailed;

  /// No description provided for @settingsAddAccount.
  ///
  /// In en, this message translates to:
  /// **'Add account'**
  String get settingsAddAccount;

  /// No description provided for @settingsProfileSection.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get settingsProfileSection;

  /// No description provided for @settingsOpenProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile and status'**
  String get settingsOpenProfile;

  /// No description provided for @settingsOpenProfileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'View your profile and manage your availability'**
  String get settingsOpenProfileSubtitle;

  /// No description provided for @settingsRepliesSection.
  ///
  /// In en, this message translates to:
  /// **'Replies'**
  String get settingsRepliesSection;

  /// No description provided for @settingsCallsSection.
  ///
  /// In en, this message translates to:
  /// **'Calls'**
  String get settingsCallsSection;

  /// No description provided for @settingsCallRelayOnly.
  ///
  /// In en, this message translates to:
  /// **'Always use a relay server'**
  String get settingsCallRelayOnly;

  /// No description provided for @settingsCallRelayOnlyDescription.
  ///
  /// In en, this message translates to:
  /// **'Send calls through the relay server your Nextcloud administrator set up instead of connecting directly. Slower, but it gets through a network that blocks direct connections. Applies to the next call.'**
  String get settingsCallRelayOnlyDescription;

  /// No description provided for @settingsReplyLayoutInline.
  ///
  /// In en, this message translates to:
  /// **'In the conversation'**
  String get settingsReplyLayoutInline;

  /// No description provided for @settingsReplyLayoutInlineDescription.
  ///
  /// In en, this message translates to:
  /// **'A reply stays in the conversation under a quote of the message it answers.'**
  String get settingsReplyLayoutInlineDescription;

  /// No description provided for @settingsReplyLayoutThread.
  ///
  /// In en, this message translates to:
  /// **'In a thread'**
  String get settingsReplyLayoutThread;

  /// No description provided for @settingsReplyLayoutThreadDescription.
  ///
  /// In en, this message translates to:
  /// **'Replies leave the conversation and open in a separate thread.'**
  String get settingsReplyLayoutThreadDescription;

  /// No description provided for @settingsThemeSection.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsThemeSection;

  /// No description provided for @settingsSecuritySection.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get settingsSecuritySection;

  /// No description provided for @settingsAppLock.
  ///
  /// In en, this message translates to:
  /// **'App lock'**
  String get settingsAppLock;

  /// No description provided for @settingsAppLockSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Require device authentication before showing your conversations.'**
  String get settingsAppLockSubtitle;

  /// No description provided for @settingsAppLockChangeFailed.
  ///
  /// In en, this message translates to:
  /// **'The app lock setting could not be changed.'**
  String get settingsAppLockChangeFailed;

  /// No description provided for @appLockAuthenticationReason.
  ///
  /// In en, this message translates to:
  /// **'Unlock your OwnTalk conversations'**
  String get appLockAuthenticationReason;

  /// No description provided for @appLockAuthenticationCancelled.
  ///
  /// In en, this message translates to:
  /// **'Device authentication was cancelled.'**
  String get appLockAuthenticationCancelled;

  /// No description provided for @appLockLockedTitle.
  ///
  /// In en, this message translates to:
  /// **'OwnTalk is locked'**
  String get appLockLockedTitle;

  /// No description provided for @appLockLockedMessage.
  ///
  /// In en, this message translates to:
  /// **'Authenticate with your device to continue.'**
  String get appLockLockedMessage;

  /// No description provided for @appLockLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'The app lock setting could not be read safely. Try again to continue.'**
  String get appLockLoadFailed;

  /// No description provided for @appLockUnlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get appLockUnlock;

  /// No description provided for @settingsThemeSystem.
  ///
  /// In en, this message translates to:
  /// **'Match system'**
  String get settingsThemeSystem;

  /// No description provided for @settingsThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeDark;

  /// No description provided for @settingsDesktopSection.
  ///
  /// In en, this message translates to:
  /// **'Desktop'**
  String get settingsDesktopSection;

  /// No description provided for @settingsDesktopAutostart.
  ///
  /// In en, this message translates to:
  /// **'Open OwnTalk when I sign in'**
  String get settingsDesktopAutostart;

  /// No description provided for @settingsDesktopAutostartChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking the system startup setting…'**
  String get settingsDesktopAutostartChecking;

  /// No description provided for @settingsDesktopAutostartOnSubtitle.
  ///
  /// In en, this message translates to:
  /// **'OwnTalk opens automatically after you sign in.'**
  String get settingsDesktopAutostartOnSubtitle;

  /// No description provided for @settingsDesktopAutostartOffSubtitle.
  ///
  /// In en, this message translates to:
  /// **'OwnTalk stays closed until you open it.'**
  String get settingsDesktopAutostartOffSubtitle;

  /// No description provided for @settingsDesktopAutostartFailed.
  ///
  /// In en, this message translates to:
  /// **'The system startup setting could not be changed.'**
  String get settingsDesktopAutostartFailed;

  /// No description provided for @settingsUpdatesSection.
  ///
  /// In en, this message translates to:
  /// **'Updates'**
  String get settingsUpdatesSection;

  /// No description provided for @settingsUpdateCheck.
  ///
  /// In en, this message translates to:
  /// **'Look for newer builds'**
  String get settingsUpdateCheck;

  /// Spoken for the mark on the way into settings when a newer build is published.
  ///
  /// In en, this message translates to:
  /// **'A newer build is waiting'**
  String get settingsUpdateMark;

  /// No description provided for @settingsUpdateCheckSubtitle.
  ///
  /// In en, this message translates to:
  /// **'New versions are checked automatically. The app offers updates directly; one click downloads, verifies and installs the update, then restarts OwnTalk.'**
  String get settingsUpdateCheckSubtitle;

  /// No description provided for @settingsUpdateCheckCurrentBuild.
  ///
  /// In en, this message translates to:
  /// **'This build is {build}'**
  String settingsUpdateCheckCurrentBuild(Object build);

  /// No description provided for @settingsUpdateCheckChecking.
  ///
  /// In en, this message translates to:
  /// **'Asking GitHub…'**
  String get settingsUpdateCheckChecking;

  /// No description provided for @settingsUpdateCheckUpToDate.
  ///
  /// In en, this message translates to:
  /// **'Nothing newer has been published.'**
  String get settingsUpdateCheckUpToDate;

  /// No description provided for @settingsUpdateCheckAvailable.
  ///
  /// In en, this message translates to:
  /// **'Build {build} is out: {name}'**
  String settingsUpdateCheckAvailable(Object build, Object name);

  /// No description provided for @settingsUpdateCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'GitHub could not be asked. Try again later.'**
  String get settingsUpdateCheckFailed;

  /// No description provided for @settingsUpdateOfferTitle.
  ///
  /// In en, this message translates to:
  /// **'{name} is available'**
  String settingsUpdateOfferTitle(String name);

  /// No description provided for @settingsUpdateCheckOpen.
  ///
  /// In en, this message translates to:
  /// **'Release notes'**
  String get settingsUpdateCheckOpen;

  /// No description provided for @settingsUpdateManualDownload.
  ///
  /// In en, this message translates to:
  /// **'Download manually'**
  String get settingsUpdateManualDownload;

  /// No description provided for @settingsUpdateCheckOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'The release page could not be opened.'**
  String get settingsUpdateCheckOpenFailed;

  /// No description provided for @settingsUpdateCheckDownloadInstall.
  ///
  /// In en, this message translates to:
  /// **'Install update'**
  String get settingsUpdateCheckDownloadInstall;

  /// No description provided for @settingsUpdateCheckDownloadConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Download the new build?'**
  String get settingsUpdateCheckDownloadConfirmTitle;

  /// No description provided for @settingsUpdateCheckDownloadConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This downloads the new build from GitHub into a temporary folder and checks it against the checksum GitHub published for it. Nothing is installed yet.'**
  String get settingsUpdateCheckDownloadConfirmBody;

  /// No description provided for @settingsUpdateCheckDownloadConfirmAction.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get settingsUpdateCheckDownloadConfirmAction;

  /// No description provided for @settingsUpdateCheckDownloadDismiss.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get settingsUpdateCheckDownloadDismiss;

  /// No description provided for @settingsUpdateCheckDownloadingProgress.
  ///
  /// In en, this message translates to:
  /// **'Downloading… {percent}%'**
  String settingsUpdateCheckDownloadingProgress(Object percent);

  /// No description provided for @settingsUpdateCheckDownloadingUnknown.
  ///
  /// In en, this message translates to:
  /// **'Downloading…'**
  String get settingsUpdateCheckDownloadingUnknown;

  /// No description provided for @settingsUpdateCheckDownloadCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel download'**
  String get settingsUpdateCheckDownloadCancel;

  /// No description provided for @settingsUpdateCheckDownloadCancelled.
  ///
  /// In en, this message translates to:
  /// **'Download cancelled.'**
  String get settingsUpdateCheckDownloadCancelled;

  /// No description provided for @settingsUpdateCheckDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'The new build could not be downloaded. Try again later.'**
  String get settingsUpdateCheckDownloadFailed;

  /// No description provided for @settingsUpdateCheckVerificationFailed.
  ///
  /// In en, this message translates to:
  /// **'The download did not match the checksum GitHub published for it, so it was refused and deleted.'**
  String get settingsUpdateCheckVerificationFailed;

  /// No description provided for @settingsUpdateCheckInstallNow.
  ///
  /// In en, this message translates to:
  /// **'Install now'**
  String get settingsUpdateCheckInstallNow;

  /// No description provided for @settingsUpdateCheckInstallConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Install now?'**
  String get settingsUpdateCheckInstallConfirmTitle;

  /// No description provided for @settingsUpdateCheckInstallConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'The installer will restart OwnTalk. Your conversations and accounts will be kept.'**
  String get settingsUpdateCheckInstallConfirmBody;

  /// No description provided for @settingsUpdateCheckInstallConfirmAction.
  ///
  /// In en, this message translates to:
  /// **'Install'**
  String get settingsUpdateCheckInstallConfirmAction;

  /// No description provided for @settingsUpdateCheckInstallDismiss.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get settingsUpdateCheckInstallDismiss;

  /// No description provided for @settingsUpdateCheckInstallStarted.
  ///
  /// In en, this message translates to:
  /// **'Installing. OwnTalk will close and open again.'**
  String get settingsUpdateCheckInstallStarted;

  /// No description provided for @settingsUpdateCheckInstallStartFailed.
  ///
  /// In en, this message translates to:
  /// **'The new build could not be installed.'**
  String get settingsUpdateCheckInstallStartFailed;

  /// No description provided for @settingsPushSection.
  ///
  /// In en, this message translates to:
  /// **'Push notifications'**
  String get settingsPushSection;

  /// No description provided for @settingsNotificationPermission.
  ///
  /// In en, this message translates to:
  /// **'System notification permission'**
  String get settingsNotificationPermission;

  /// No description provided for @settingsNotificationPermissionGranted.
  ///
  /// In en, this message translates to:
  /// **'Granted'**
  String get settingsNotificationPermissionGranted;

  /// No description provided for @settingsNotificationPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Denied'**
  String get settingsNotificationPermissionDenied;

  /// No description provided for @settingsNotificationPermissionNotDetermined.
  ///
  /// In en, this message translates to:
  /// **'Not requested yet'**
  String get settingsNotificationPermissionNotDetermined;

  /// No description provided for @settingsNotificationPermissionChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking…'**
  String get settingsNotificationPermissionChecking;

  /// No description provided for @settingsNotificationPermissionRequest.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get settingsNotificationPermissionRequest;

  /// No description provided for @settingsNotificationPermissionFailed.
  ///
  /// In en, this message translates to:
  /// **'Notification permission could not be requested.'**
  String get settingsNotificationPermissionFailed;

  /// No description provided for @settingsPushTransportProxy.
  ///
  /// In en, this message translates to:
  /// **'Our own proxy'**
  String get settingsPushTransportProxy;

  /// No description provided for @settingsPushTransportProxySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications take the same path as on iOS, through this application\'s own notification service.'**
  String get settingsPushTransportProxySubtitle;

  /// No description provided for @settingsPushTransportWebPush.
  ///
  /// In en, this message translates to:
  /// **'Web Push (fallback)'**
  String get settingsPushTransportWebPush;

  /// No description provided for @settingsPushTransportWebPushSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Routes through the public UnifiedPush gateway. Use this if the proxy gives trouble.'**
  String get settingsPushTransportWebPushSubtitle;

  /// No description provided for @settingsPushTransportSwitchFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not switch. The previous registration is still in place.'**
  String get settingsPushTransportSwitchFailed;

  /// No description provided for @settingsDiagnosticsSection.
  ///
  /// In en, this message translates to:
  /// **'Diagnostics'**
  String get settingsDiagnosticsSection;

  /// No description provided for @settingsOpenDiagnostics.
  ///
  /// In en, this message translates to:
  /// **'Local diagnostics'**
  String get settingsOpenDiagnostics;

  /// No description provided for @settingsOpenDiagnosticsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Local state of the active account'**
  String get settingsOpenDiagnosticsSubtitle;

  /// No description provided for @diagnosticsTitle.
  ///
  /// In en, this message translates to:
  /// **'Local diagnostics'**
  String get diagnosticsTitle;

  /// No description provided for @diagnosticsRefresh.
  ///
  /// In en, this message translates to:
  /// **'Read again'**
  String get diagnosticsRefresh;

  /// Shown while the diagnostics screen reads local state.
  ///
  /// In en, this message translates to:
  /// **'Reading what is stored on this device…'**
  String get diagnosticsLoading;

  /// No description provided for @diagnosticsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'The local state could not be read.'**
  String get diagnosticsLoadFailed;

  /// No description provided for @diagnosticsAppSection.
  ///
  /// In en, this message translates to:
  /// **'Application'**
  String get diagnosticsAppSection;

  /// No description provided for @diagnosticsLicenses.
  ///
  /// In en, this message translates to:
  /// **'Open source licences'**
  String get diagnosticsLicenses;

  /// No description provided for @diagnosticsLicensesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Licences of the libraries this app is built from'**
  String get diagnosticsLicensesSubtitle;

  /// No description provided for @diagnosticsLicensesLegalese.
  ///
  /// In en, this message translates to:
  /// **'OwnTalk is free software under the GNU GPL-3.0-or-later. It ships the UnifiedPush embedded FCM distributor (LGPL-2.1) as part of this GPL work under LGPL section 3. The complete corresponding source of this build is available to every recipient on request from whoever distributed it to you.'**
  String get diagnosticsLicensesLegalese;

  /// No description provided for @diagnosticsAppVersion.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get diagnosticsAppVersion;

  /// No description provided for @diagnosticsAppBuild.
  ///
  /// In en, this message translates to:
  /// **'Build'**
  String get diagnosticsAppBuild;

  /// No description provided for @diagnosticsPlatform.
  ///
  /// In en, this message translates to:
  /// **'Platform'**
  String get diagnosticsPlatform;

  /// No description provided for @diagnosticsDatabaseSection.
  ///
  /// In en, this message translates to:
  /// **'Database'**
  String get diagnosticsDatabaseSection;

  /// No description provided for @diagnosticsSchemaVersion.
  ///
  /// In en, this message translates to:
  /// **'Stored schema version'**
  String get diagnosticsSchemaVersion;

  /// No description provided for @diagnosticsExpectedSchemaVersion.
  ///
  /// In en, this message translates to:
  /// **'Expected schema version'**
  String get diagnosticsExpectedSchemaVersion;

  /// No description provided for @diagnosticsMigrationState.
  ///
  /// In en, this message translates to:
  /// **'Migration state'**
  String get diagnosticsMigrationState;

  /// No description provided for @diagnosticsMigrationUpToDate.
  ///
  /// In en, this message translates to:
  /// **'Up to date'**
  String get diagnosticsMigrationUpToDate;

  /// No description provided for @diagnosticsMigrationUpgradeRequired.
  ///
  /// In en, this message translates to:
  /// **'Upgrade required'**
  String get diagnosticsMigrationUpgradeRequired;

  /// No description provided for @diagnosticsMigrationNewerThanApp.
  ///
  /// In en, this message translates to:
  /// **'Newer than this app'**
  String get diagnosticsMigrationNewerThanApp;

  /// No description provided for @diagnosticsForeignKeyViolations.
  ///
  /// In en, this message translates to:
  /// **'Foreign-key violations'**
  String get diagnosticsForeignKeyViolations;

  /// No description provided for @diagnosticsConversationRows.
  ///
  /// In en, this message translates to:
  /// **'Cached conversations'**
  String get diagnosticsConversationRows;

  /// No description provided for @diagnosticsMessageRows.
  ///
  /// In en, this message translates to:
  /// **'Cached messages'**
  String get diagnosticsMessageRows;

  /// No description provided for @diagnosticsThreadRows.
  ///
  /// In en, this message translates to:
  /// **'Cached threads'**
  String get diagnosticsThreadRows;

  /// No description provided for @diagnosticsTextOutboxRows.
  ///
  /// In en, this message translates to:
  /// **'Text outbox entries'**
  String get diagnosticsTextOutboxRows;

  /// No description provided for @diagnosticsAttachmentOutboxRows.
  ///
  /// In en, this message translates to:
  /// **'Attachment outbox entries'**
  String get diagnosticsAttachmentOutboxRows;

  /// No description provided for @diagnosticsOutboxSection.
  ///
  /// In en, this message translates to:
  /// **'Outbox'**
  String get diagnosticsOutboxSection;

  /// No description provided for @diagnosticsOutboxTextTitle.
  ///
  /// In en, this message translates to:
  /// **'Text messages'**
  String get diagnosticsOutboxTextTitle;

  /// No description provided for @diagnosticsOutboxAttachmentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Attachments'**
  String get diagnosticsOutboxAttachmentsTitle;

  /// No description provided for @diagnosticsStalledAttachmentsSection.
  ///
  /// In en, this message translates to:
  /// **'Unfinished attachments'**
  String get diagnosticsStalledAttachmentsSection;

  /// No description provided for @diagnosticsStalledAttachmentsNone.
  ///
  /// In en, this message translates to:
  /// **'No unfinished attachment'**
  String get diagnosticsStalledAttachmentsNone;

  /// No description provided for @diagnosticsStalledAttachmentKindVoice.
  ///
  /// In en, this message translates to:
  /// **'Voice message'**
  String get diagnosticsStalledAttachmentKindVoice;

  /// No description provided for @diagnosticsStalledAttachmentKindFile.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get diagnosticsStalledAttachmentKindFile;

  /// No description provided for @diagnosticsStalledAttachmentAttempts.
  ///
  /// In en, this message translates to:
  /// **'Attempts'**
  String get diagnosticsStalledAttachmentAttempts;

  /// No description provided for @diagnosticsStalledAttachmentAge.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get diagnosticsStalledAttachmentAge;

  /// No description provided for @diagnosticsStalledAttachmentCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel upload'**
  String get diagnosticsStalledAttachmentCancel;

  /// No description provided for @diagnosticsStalledAttachmentCancelTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel this upload?'**
  String get diagnosticsStalledAttachmentCancelTitle;

  /// No description provided for @diagnosticsStalledAttachmentCancelBody.
  ///
  /// In en, this message translates to:
  /// **'The attachment will not be sent and its local copy is removed. This cannot be undone.'**
  String get diagnosticsStalledAttachmentCancelBody;

  /// No description provided for @diagnosticsStalledAttachmentCancelConfirm.
  ///
  /// In en, this message translates to:
  /// **'Cancel upload'**
  String get diagnosticsStalledAttachmentCancelConfirm;

  /// No description provided for @diagnosticsStalledAttachmentCancelDismiss.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get diagnosticsStalledAttachmentCancelDismiss;

  /// No description provided for @diagnosticsStalledAttachmentCancelFailed.
  ///
  /// In en, this message translates to:
  /// **'The upload could not be cancelled.'**
  String get diagnosticsStalledAttachmentCancelFailed;

  /// No description provided for @diagnosticsStalledAttachmentLocked.
  ///
  /// In en, this message translates to:
  /// **'Already handed to the server, cannot be cancelled'**
  String get diagnosticsStalledAttachmentLocked;

  /// No description provided for @diagnosticsOutboxPending.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get diagnosticsOutboxPending;

  /// No description provided for @diagnosticsOutboxFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get diagnosticsOutboxFailed;

  /// No description provided for @diagnosticsOutboxLastError.
  ///
  /// In en, this message translates to:
  /// **'Last error'**
  String get diagnosticsOutboxLastError;

  /// No description provided for @diagnosticsSyncSection.
  ///
  /// In en, this message translates to:
  /// **'Synchronisation'**
  String get diagnosticsSyncSection;

  /// No description provided for @diagnosticsSyncLastSuccess.
  ///
  /// In en, this message translates to:
  /// **'Last successful sync'**
  String get diagnosticsSyncLastSuccess;

  /// No description provided for @diagnosticsSyncLastError.
  ///
  /// In en, this message translates to:
  /// **'Last error'**
  String get diagnosticsSyncLastError;

  /// No description provided for @diagnosticsPushSection.
  ///
  /// In en, this message translates to:
  /// **'Push'**
  String get diagnosticsPushSection;

  /// No description provided for @diagnosticsPushTransport.
  ///
  /// In en, this message translates to:
  /// **'Push path'**
  String get diagnosticsPushTransport;

  /// No description provided for @diagnosticsPushTransportProxy.
  ///
  /// In en, this message translates to:
  /// **'Proxy'**
  String get diagnosticsPushTransportProxy;

  /// No description provided for @diagnosticsPushTransportWebPush.
  ///
  /// In en, this message translates to:
  /// **'Web Push'**
  String get diagnosticsPushTransportWebPush;

  /// No description provided for @diagnosticsPushRetryPhase.
  ///
  /// In en, this message translates to:
  /// **'Retrying towards'**
  String get diagnosticsPushRetryPhase;

  /// No description provided for @diagnosticsPushErrorClass.
  ///
  /// In en, this message translates to:
  /// **'Last error'**
  String get diagnosticsPushErrorClass;

  /// No description provided for @diagnosticsPushProviderToken.
  ///
  /// In en, this message translates to:
  /// **'Device token'**
  String get diagnosticsPushProviderToken;

  /// No description provided for @diagnosticsPushProviderTokenPresent.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get diagnosticsPushProviderTokenPresent;

  /// No description provided for @diagnosticsPushProviderTokenAbsent.
  ///
  /// In en, this message translates to:
  /// **'Not received'**
  String get diagnosticsPushProviderTokenAbsent;

  /// No description provided for @diagnosticsPushRegistrationRevision.
  ///
  /// In en, this message translates to:
  /// **'Registration revision'**
  String get diagnosticsPushRegistrationRevision;

  /// No description provided for @diagnosticsPushEffectPending.
  ///
  /// In en, this message translates to:
  /// **'Step in flight'**
  String get diagnosticsPushEffectPending;

  /// No description provided for @diagnosticsPushEffectRunning.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get diagnosticsPushEffectRunning;

  /// No description provided for @diagnosticsPushProxyNotRunning.
  ///
  /// In en, this message translates to:
  /// **'Proxy selected, but nothing is registering on this build'**
  String get diagnosticsPushProxyNotRunning;

  /// No description provided for @diagnosticsPushPhase.
  ///
  /// In en, this message translates to:
  /// **'Phase'**
  String get diagnosticsPushPhase;

  /// No description provided for @diagnosticsPushGeneration.
  ///
  /// In en, this message translates to:
  /// **'Generation'**
  String get diagnosticsPushGeneration;

  /// No description provided for @diagnosticsPushNextGeneration.
  ///
  /// In en, this message translates to:
  /// **'Next generation'**
  String get diagnosticsPushNextGeneration;

  /// No description provided for @diagnosticsPushPendingEvents.
  ///
  /// In en, this message translates to:
  /// **'Queued events'**
  String get diagnosticsPushPendingEvents;

  /// No description provided for @diagnosticsPushLastReceived.
  ///
  /// In en, this message translates to:
  /// **'Transport last received'**
  String get diagnosticsPushLastReceived;

  /// No description provided for @diagnosticsPushLastDecrypted.
  ///
  /// In en, this message translates to:
  /// **'Account last decrypted'**
  String get diagnosticsPushLastDecrypted;

  /// No description provided for @diagnosticsPushDisplayResult.
  ///
  /// In en, this message translates to:
  /// **'Account notification result'**
  String get diagnosticsPushDisplayResult;

  /// No description provided for @diagnosticsPushTransportError.
  ///
  /// In en, this message translates to:
  /// **'Transport delivery error'**
  String get diagnosticsPushTransportError;

  /// No description provided for @diagnosticsPushAccountError.
  ///
  /// In en, this message translates to:
  /// **'Account delivery error'**
  String get diagnosticsPushAccountError;

  /// No description provided for @diagnosticsPushValueAt.
  ///
  /// In en, this message translates to:
  /// **'{value} at {time}'**
  String diagnosticsPushValueAt(String value, String time);

  /// No description provided for @diagnosticsPushPlatformUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Not available on this platform.'**
  String get diagnosticsPushPlatformUnsupported;

  /// No description provided for @diagnosticsPushReadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not be read ({code}).'**
  String diagnosticsPushReadFailed(String code);

  /// No description provided for @diagnosticsCapabilitiesSection.
  ///
  /// In en, this message translates to:
  /// **'Talk capabilities'**
  String get diagnosticsCapabilitiesSection;

  /// No description provided for @diagnosticsTalkFeatureCount.
  ///
  /// In en, this message translates to:
  /// **'Reported features'**
  String get diagnosticsTalkFeatureCount;

  /// No description provided for @diagnosticsValueNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get diagnosticsValueNone;

  /// No description provided for @diagnosticsValueNever.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get diagnosticsValueNever;

  /// No description provided for @diagnosticsValueYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get diagnosticsValueYes;

  /// No description provided for @diagnosticsValueNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get diagnosticsValueNo;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile and status'**
  String get profileTitle;

  /// No description provided for @profileUserIdLabel.
  ///
  /// In en, this message translates to:
  /// **'User ID'**
  String get profileUserIdLabel;

  /// No description provided for @profileEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get profileEmailLabel;

  /// No description provided for @profileServerLabel.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get profileServerLabel;

  /// No description provided for @profileStatusSection.
  ///
  /// In en, this message translates to:
  /// **'Availability'**
  String get profileStatusSection;

  /// No description provided for @profileStatusUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This server does not advertise compatible user status support.'**
  String get profileStatusUnavailable;

  /// No description provided for @profileStatusOnline.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get profileStatusOnline;

  /// No description provided for @profileStatusAway.
  ///
  /// In en, this message translates to:
  /// **'Away'**
  String get profileStatusAway;

  /// No description provided for @profileStatusBusy.
  ///
  /// In en, this message translates to:
  /// **'Busy'**
  String get profileStatusBusy;

  /// No description provided for @profileStatusDoNotDisturb.
  ///
  /// In en, this message translates to:
  /// **'Do not disturb'**
  String get profileStatusDoNotDisturb;

  /// No description provided for @profileStatusInvisible.
  ///
  /// In en, this message translates to:
  /// **'Invisible'**
  String get profileStatusInvisible;

  /// No description provided for @profileStatusOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get profileStatusOffline;

  /// No description provided for @profileStatusIconLabel.
  ///
  /// In en, this message translates to:
  /// **'Status emoji'**
  String get profileStatusIconLabel;

  /// No description provided for @profileStatusIconHelp.
  ///
  /// In en, this message translates to:
  /// **'Use a single emoji supported by your server.'**
  String get profileStatusIconHelp;

  /// No description provided for @profileStatusMessageLabel.
  ///
  /// In en, this message translates to:
  /// **'Status message'**
  String get profileStatusMessageLabel;

  /// No description provided for @textAttachmentTruncated.
  ///
  /// In en, this message translates to:
  /// **'Only the beginning is shown. Open the file to read the rest.'**
  String get textAttachmentTruncated;

  /// No description provided for @messagePinUntilTitle.
  ///
  /// In en, this message translates to:
  /// **'Pin until'**
  String get messagePinUntilTitle;

  /// No description provided for @messagePinUntilForever.
  ///
  /// In en, this message translates to:
  /// **'Until someone unpins it'**
  String get messagePinUntilForever;

  /// No description provided for @messagePinUntilHour.
  ///
  /// In en, this message translates to:
  /// **'For an hour'**
  String get messagePinUntilHour;

  /// No description provided for @messagePinUntilTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Until tomorrow morning'**
  String get messagePinUntilTomorrow;

  /// No description provided for @messagePinUntilWeek.
  ///
  /// In en, this message translates to:
  /// **'For a week'**
  String get messagePinUntilWeek;

  /// No description provided for @messagePinExpiryInThePast.
  ///
  /// In en, this message translates to:
  /// **'That moment has already passed.'**
  String get messagePinExpiryInThePast;

  /// Asks the launcher to keep a shortcut to this conversation.
  ///
  /// In en, this message translates to:
  /// **'Pin to the home screen'**
  String get pinConversationToLauncher;

  /// No description provided for @pinConversationRequested.
  ///
  /// In en, this message translates to:
  /// **'The launcher was asked to pin it.'**
  String get pinConversationRequested;

  /// No description provided for @pinConversationRefused.
  ///
  /// In en, this message translates to:
  /// **'This launcher did not take the shortcut.'**
  String get pinConversationRefused;

  /// No description provided for @profileAbsenceTitle.
  ///
  /// In en, this message translates to:
  /// **'Absence'**
  String get profileAbsenceTitle;

  /// No description provided for @profileAbsenceNone.
  ///
  /// In en, this message translates to:
  /// **'No absence is set.'**
  String get profileAbsenceNone;

  /// Both days of an absence, inclusive.
  ///
  /// In en, this message translates to:
  /// **'{first} to {last}'**
  String profileAbsenceRange(String first, String last);

  /// No description provided for @profileAbsenceReplacement.
  ///
  /// In en, this message translates to:
  /// **'Standing in: {name}'**
  String profileAbsenceReplacement(String name);

  /// No description provided for @profileAbsenceSet.
  ///
  /// In en, this message translates to:
  /// **'Set absence'**
  String get profileAbsenceSet;

  /// No description provided for @profileAbsenceEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit absence'**
  String get profileAbsenceEdit;

  /// No description provided for @profileAbsenceClear.
  ///
  /// In en, this message translates to:
  /// **'Clear absence'**
  String get profileAbsenceClear;

  /// No description provided for @profileAbsenceDays.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get profileAbsenceDays;

  /// No description provided for @profileAbsenceStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Short status'**
  String get profileAbsenceStatusLabel;

  /// No description provided for @profileAbsenceMessageLabel.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get profileAbsenceMessageLabel;

  /// No description provided for @profileAbsenceReplacementLabel.
  ///
  /// In en, this message translates to:
  /// **'Colleague standing in (account name)'**
  String get profileAbsenceReplacementLabel;

  /// No description provided for @profileAbsenceInvalidRange.
  ///
  /// In en, this message translates to:
  /// **'The last day cannot be before the first.'**
  String get profileAbsenceInvalidRange;

  /// No description provided for @profileStatusSave.
  ///
  /// In en, this message translates to:
  /// **'Save status'**
  String get profileStatusSave;

  /// No description provided for @profileStatusClear.
  ///
  /// In en, this message translates to:
  /// **'Clear message'**
  String get profileStatusClear;

  /// No description provided for @profileStatusExpiryLabel.
  ///
  /// In en, this message translates to:
  /// **'Clear status'**
  String get profileStatusExpiryLabel;

  /// No description provided for @profileStatusExpiryNever.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get profileStatusExpiryNever;

  /// No description provided for @profileStatusExpiryHalfHour.
  ///
  /// In en, this message translates to:
  /// **'In 30 minutes'**
  String get profileStatusExpiryHalfHour;

  /// No description provided for @profileStatusExpiryHour.
  ///
  /// In en, this message translates to:
  /// **'In an hour'**
  String get profileStatusExpiryHour;

  /// No description provided for @profileStatusExpiryFourHours.
  ///
  /// In en, this message translates to:
  /// **'In 4 hours'**
  String get profileStatusExpiryFourHours;

  /// No description provided for @profileStatusExpiryToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get profileStatusExpiryToday;

  /// No description provided for @profileStatusExpiryWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get profileStatusExpiryWeek;

  /// No description provided for @profileStatusSaved.
  ///
  /// In en, this message translates to:
  /// **'Status updated.'**
  String get profileStatusSaved;

  /// No description provided for @profileErrorAccountMissing.
  ///
  /// In en, this message translates to:
  /// **'This account is no longer available.'**
  String get profileErrorAccountMissing;

  /// No description provided for @profileErrorReauth.
  ///
  /// In en, this message translates to:
  /// **'Sign in again to open or change your profile.'**
  String get profileErrorReauth;

  /// No description provided for @profileErrorForbidden.
  ///
  /// In en, this message translates to:
  /// **'The server did not permit this profile action.'**
  String get profileErrorForbidden;

  /// No description provided for @profileErrorRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many requests. Try again soon.'**
  String get profileErrorRateLimited;

  /// No description provided for @profileErrorUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The profile service is temporarily unavailable.'**
  String get profileErrorUnavailable;

  /// No description provided for @profileErrorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the server.'**
  String get profileErrorNetwork;

  /// No description provided for @profileErrorInvalidInput.
  ///
  /// In en, this message translates to:
  /// **'Use at most 80 message characters and one status emoji.'**
  String get profileErrorInvalidInput;

  /// No description provided for @profileErrorInvalidResponse.
  ///
  /// In en, this message translates to:
  /// **'The server sent an unexpected profile response.'**
  String get profileErrorInvalidResponse;

  /// No description provided for @conversationActionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Conversation actions'**
  String get conversationActionsTitle;

  /// No description provided for @conversationActionMarkUnread.
  ///
  /// In en, this message translates to:
  /// **'Mark as unread'**
  String get conversationActionMarkUnread;

  /// No description provided for @conversationActionArchive.
  ///
  /// In en, this message translates to:
  /// **'Archive conversation'**
  String get conversationActionArchive;

  /// No description provided for @conversationActionUnarchive.
  ///
  /// In en, this message translates to:
  /// **'Unarchive conversation'**
  String get conversationActionUnarchive;

  /// No description provided for @conversationFiltersLabel.
  ///
  /// In en, this message translates to:
  /// **'Conversation filters'**
  String get conversationFiltersLabel;

  /// No description provided for @conversationFilterUnread.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get conversationFilterUnread;

  /// No description provided for @conversationFilterMentions.
  ///
  /// In en, this message translates to:
  /// **'Mentions'**
  String get conversationFilterMentions;

  /// No description provided for @conversationFilterArchived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get conversationFilterArchived;

  /// No description provided for @conversationFilterNoResults.
  ///
  /// In en, this message translates to:
  /// **'No matching conversations'**
  String get conversationFilterNoResults;

  /// No description provided for @conversationFilterNoResultsBody.
  ///
  /// In en, this message translates to:
  /// **'Change or clear a filter to show more conversations.'**
  String get conversationFilterNoResultsBody;

  /// No description provided for @conversationArchivedSectionShow.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Archived (1)} other{Archived ({count})}}'**
  String conversationArchivedSectionShow(int count);

  /// No description provided for @conversationArchivedSectionHide.
  ///
  /// In en, this message translates to:
  /// **'Back to conversations'**
  String get conversationArchivedSectionHide;

  /// No description provided for @conversationActionErrorGeneric.
  ///
  /// In en, this message translates to:
  /// **'The action could not be completed. Please try again.'**
  String get conversationActionErrorGeneric;

  /// No description provided for @conversationActionErrorReauth.
  ///
  /// In en, this message translates to:
  /// **'Please sign in again to make this change.'**
  String get conversationActionErrorReauth;

  /// No description provided for @messageActionReply.
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get messageActionReply;

  /// No description provided for @messageActionCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy text'**
  String get messageActionCopy;

  /// No description provided for @messageActionEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get messageActionEdit;

  /// No description provided for @messageActionDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get messageActionDelete;

  /// No description provided for @messageActionReact.
  ///
  /// In en, this message translates to:
  /// **'React'**
  String get messageActionReact;

  /// Right-click menu command that copies the text selected with the mouse in a conversation.
  ///
  /// In en, this message translates to:
  /// **'Copy selection'**
  String get copySelection;

  /// Right-click menu command over a link in a message.
  ///
  /// In en, this message translates to:
  /// **'Open link'**
  String get openLink;

  /// Right-click menu command that copies the address of a link in a message.
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get copyLink;

  /// Right-click menu command over a picture that opens the attached file in the system app.
  ///
  /// In en, this message translates to:
  /// **'Open file'**
  String get openAttachmentFile;

  /// No description provided for @messageCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get messageCopied;

  /// No description provided for @editMessageTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit message'**
  String get editMessageTitle;

  /// No description provided for @editMessageSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get editMessageSave;

  /// No description provided for @deleteMessageConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this message?'**
  String get deleteMessageConfirmTitle;

  /// No description provided for @deleteMessageConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This cannot be undone.'**
  String get deleteMessageConfirmBody;

  /// No description provided for @reactionPickerMore.
  ///
  /// In en, this message translates to:
  /// **'More emoji…'**
  String get reactionPickerMore;

  /// No description provided for @messageActionUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This action isn\'t available here.'**
  String get messageActionUnsupported;

  /// No description provided for @messageActionMessageMissing.
  ///
  /// In en, this message translates to:
  /// **'This message is no longer available.'**
  String get messageActionMessageMissing;

  /// No description provided for @searchMessagesTooltip.
  ///
  /// In en, this message translates to:
  /// **'Search messages'**
  String get searchMessagesTooltip;

  /// No description provided for @searchMessagesClear.
  ///
  /// In en, this message translates to:
  /// **'Clear the search'**
  String get searchMessagesClear;

  /// No description provided for @searchMessagesTitle.
  ///
  /// In en, this message translates to:
  /// **'Search messages'**
  String get searchMessagesTitle;

  /// No description provided for @searchMessagesInConversation.
  ///
  /// In en, this message translates to:
  /// **'Search in {conversation}'**
  String searchMessagesInConversation(String conversation);

  /// No description provided for @searchInConversation.
  ///
  /// In en, this message translates to:
  /// **'Search in conversation'**
  String get searchInConversation;

  /// No description provided for @searchMessagesHint.
  ///
  /// In en, this message translates to:
  /// **'Search messages'**
  String get searchMessagesHint;

  /// No description provided for @searchMessagesPrompt.
  ///
  /// In en, this message translates to:
  /// **'Type to search messages'**
  String get searchMessagesPrompt;

  /// No description provided for @searchMessagesNoResults.
  ///
  /// In en, this message translates to:
  /// **'No messages found'**
  String get searchMessagesNoResults;

  /// No description provided for @searchMessagesError.
  ///
  /// In en, this message translates to:
  /// **'Search failed. Try again.'**
  String get searchMessagesError;

  /// No description provided for @newConversationTitle.
  ///
  /// In en, this message translates to:
  /// **'New conversation'**
  String get newConversationTitle;

  /// No description provided for @newConversationSearchLabel.
  ///
  /// In en, this message translates to:
  /// **'Search people and groups'**
  String get newConversationSearchLabel;

  /// No description provided for @newConversationIdle.
  ///
  /// In en, this message translates to:
  /// **'Type a name to find someone to chat with.'**
  String get newConversationIdle;

  /// No description provided for @newConversationEmpty.
  ///
  /// In en, this message translates to:
  /// **'No people or groups found.'**
  String get newConversationEmpty;

  /// No description provided for @newConversationNameDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Name this group conversation'**
  String get newConversationNameDialogTitle;

  /// No description provided for @newConversationPublicNameDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Name this public conversation'**
  String get newConversationPublicNameDialogTitle;

  /// No description provided for @newConversationNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Conversation name'**
  String get newConversationNameLabel;

  /// No description provided for @newConversationCreate.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get newConversationCreate;

  /// No description provided for @newConversationCreateGroupAction.
  ///
  /// In en, this message translates to:
  /// **'Create group conversation'**
  String get newConversationCreateGroupAction;

  /// No description provided for @newConversationCreatePublicAction.
  ///
  /// In en, this message translates to:
  /// **'Create public conversation'**
  String get newConversationCreatePublicAction;

  /// No description provided for @newConversationPresetLabel.
  ///
  /// In en, this message translates to:
  /// **'Conversation preset'**
  String get newConversationPresetLabel;

  /// No description provided for @roomDetailsPublicPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Allow guests'**
  String get roomDetailsPublicPasswordTitle;

  /// No description provided for @roomDetailsPublicPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Set a password before allowing guests. This server requires one.'**
  String get roomDetailsPublicPasswordRequired;

  /// No description provided for @roomDetailsPublicPasswordOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional. Leave empty to allow guests without a password.'**
  String get roomDetailsPublicPasswordOptional;

  /// No description provided for @roomDetailsPublicPasswordRetained.
  ///
  /// In en, this message translates to:
  /// **'The previous password is still stored. Leave empty to keep it, or enter a new password.'**
  String get roomDetailsPublicPasswordRetained;

  /// No description provided for @roomDetailsPublicChangeUncertain.
  ///
  /// In en, this message translates to:
  /// **'The server did not confirm this change. Refresh the conversation settings before trying again.'**
  String get roomDetailsPublicChangeUncertain;

  /// No description provided for @newConversationPresetDefault.
  ///
  /// In en, this message translates to:
  /// **'Server defaults'**
  String get newConversationPresetDefault;

  /// No description provided for @newConversationSettingsSummary.
  ///
  /// In en, this message translates to:
  /// **'Conversation settings'**
  String get newConversationSettingsSummary;

  /// No description provided for @newConversationForcedSetting.
  ///
  /// In en, this message translates to:
  /// **'{setting} (set by the server)'**
  String newConversationForcedSetting(String setting);

  /// No description provided for @newConversationTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Conversation type'**
  String get newConversationTypeLabel;

  /// No description provided for @newConversationTypeGroup.
  ///
  /// In en, this message translates to:
  /// **'Private group'**
  String get newConversationTypeGroup;

  /// No description provided for @newConversationTypePublic.
  ///
  /// In en, this message translates to:
  /// **'Public conversation'**
  String get newConversationTypePublic;

  /// No description provided for @newConversationPasswordOptional.
  ///
  /// In en, this message translates to:
  /// **'Password (optional)'**
  String get newConversationPasswordOptional;

  /// No description provided for @newConversationPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Password (required)'**
  String get newConversationPasswordRequired;

  /// No description provided for @newConversationPasswordMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter a password for this public conversation.'**
  String get newConversationPasswordMissing;

  /// No description provided for @newConversationPartialInvitations.
  ///
  /// In en, this message translates to:
  /// **'The conversation was created, but {count} invitations failed.'**
  String newConversationPartialInvitations(int count);

  /// No description provided for @newConversationCreationUncertain.
  ///
  /// In en, this message translates to:
  /// **'The server did not confirm whether the conversation was created. Check the conversation list before trying again.'**
  String get newConversationCreationUncertain;

  /// No description provided for @newConversationPolicyChanged.
  ///
  /// In en, this message translates to:
  /// **'The server settings changed. Review the updated settings before creating the conversation.'**
  String get newConversationPolicyChanged;

  /// No description provided for @newConversationPermissionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Participant permissions'**
  String get newConversationPermissionsLabel;

  /// No description provided for @newConversationMentionPermissionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Who can mention everyone'**
  String get newConversationMentionPermissionsLabel;

  /// No description provided for @newConversationRecordingConsentLabel.
  ///
  /// In en, this message translates to:
  /// **'Recording consent'**
  String get newConversationRecordingConsentLabel;

  /// No description provided for @newConversationRecordingConsentOptional.
  ///
  /// In en, this message translates to:
  /// **'Not required'**
  String get newConversationRecordingConsentOptional;

  /// No description provided for @newConversationRecordingConsentRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get newConversationRecordingConsentRequired;

  /// No description provided for @newConversationModeratorsOnly.
  ///
  /// In en, this message translates to:
  /// **'Moderators only'**
  String get newConversationModeratorsOnly;

  /// No description provided for @newConversationPermissionStartCalls.
  ///
  /// In en, this message translates to:
  /// **'Start calls'**
  String get newConversationPermissionStartCalls;

  /// No description provided for @newConversationPermissionJoinCalls.
  ///
  /// In en, this message translates to:
  /// **'Join calls'**
  String get newConversationPermissionJoinCalls;

  /// No description provided for @newConversationPermissionIgnoreLobby.
  ///
  /// In en, this message translates to:
  /// **'Bypass the lobby'**
  String get newConversationPermissionIgnoreLobby;

  /// No description provided for @newConversationPermissionAudio.
  ///
  /// In en, this message translates to:
  /// **'Microphone'**
  String get newConversationPermissionAudio;

  /// No description provided for @newConversationPermissionVideo.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get newConversationPermissionVideo;

  /// No description provided for @newConversationPermissionScreen.
  ///
  /// In en, this message translates to:
  /// **'Screen sharing'**
  String get newConversationPermissionScreen;

  /// No description provided for @newConversationPermissionChat.
  ///
  /// In en, this message translates to:
  /// **'Send messages'**
  String get newConversationPermissionChat;

  /// No description provided for @newConversationPermissionReact.
  ///
  /// In en, this message translates to:
  /// **'React to messages'**
  String get newConversationPermissionReact;

  /// No description provided for @newConversationPermissionsNone.
  ///
  /// In en, this message translates to:
  /// **'No participant permissions'**
  String get newConversationPermissionsNone;

  /// No description provided for @newConversationDiscoveryLabel.
  ///
  /// In en, this message translates to:
  /// **'Conversation discovery'**
  String get newConversationDiscoveryLabel;

  /// No description provided for @newConversationDiscoveryParticipants.
  ///
  /// In en, this message translates to:
  /// **'Participants only'**
  String get newConversationDiscoveryParticipants;

  /// No description provided for @newConversationDiscoveryUsers.
  ///
  /// In en, this message translates to:
  /// **'Server users'**
  String get newConversationDiscoveryUsers;

  /// No description provided for @newConversationDiscoveryEveryone.
  ///
  /// In en, this message translates to:
  /// **'Everyone'**
  String get newConversationDiscoveryEveryone;

  /// No description provided for @newConversationErrorAccountMissing.
  ///
  /// In en, this message translates to:
  /// **'This account is no longer available.'**
  String get newConversationErrorAccountMissing;

  /// No description provided for @newConversationErrorCredentialMissing.
  ///
  /// In en, this message translates to:
  /// **'Sign in again to search for people and groups.'**
  String get newConversationErrorCredentialMissing;

  /// No description provided for @newConversationErrorInvalidSearchTerm.
  ///
  /// In en, this message translates to:
  /// **'Enter a search term.'**
  String get newConversationErrorInvalidSearchTerm;

  /// No description provided for @newConversationErrorRoomNameRequired.
  ///
  /// In en, this message translates to:
  /// **'The conversation needs a name.'**
  String get newConversationErrorRoomNameRequired;

  /// No description provided for @newConversationErrorReauthenticationRequired.
  ///
  /// In en, this message translates to:
  /// **'Sign in again to continue.'**
  String get newConversationErrorReauthenticationRequired;

  /// No description provided for @newConversationErrorOcsFailure.
  ///
  /// In en, this message translates to:
  /// **'The server rejected the request.'**
  String get newConversationErrorOcsFailure;

  /// No description provided for @newConversationErrorRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many requests. Try again soon.'**
  String get newConversationErrorRateLimited;

  /// No description provided for @newConversationErrorServiceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The server is temporarily unavailable.'**
  String get newConversationErrorServiceUnavailable;

  /// No description provided for @newConversationErrorInvalidResponse.
  ///
  /// In en, this message translates to:
  /// **'The server sent an unexpected response.'**
  String get newConversationErrorInvalidResponse;

  /// No description provided for @newConversationErrorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the server.'**
  String get newConversationErrorNetwork;

  /// No description provided for @roomDetailsParticipantActionsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Participant actions'**
  String get roomDetailsParticipantActionsTooltip;

  /// No description provided for @roomDetailsPromoteModerator.
  ///
  /// In en, this message translates to:
  /// **'Promote to moderator'**
  String get roomDetailsPromoteModerator;

  /// No description provided for @roomDetailsDemoteModerator.
  ///
  /// In en, this message translates to:
  /// **'Remove moderator rights'**
  String get roomDetailsDemoteModerator;

  /// No description provided for @roomDetailsRemoveParticipant.
  ///
  /// In en, this message translates to:
  /// **'Remove from conversation'**
  String get roomDetailsRemoveParticipant;

  /// No description provided for @roomDetailsRemoveDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove participant?'**
  String get roomDetailsRemoveDialogTitle;

  /// No description provided for @roomDetailsRemoveDialogMessage.
  ///
  /// In en, this message translates to:
  /// **'{name} will lose access to this conversation until someone invites them back.'**
  String roomDetailsRemoveDialogMessage(String name);

  /// No description provided for @roomDetailsRemoveDialogConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get roomDetailsRemoveDialogConfirm;

  /// No description provided for @roomDetailsParticipantActionRejected.
  ///
  /// In en, this message translates to:
  /// **'The server refused this change for this participant.'**
  String get roomDetailsParticipantActionRejected;

  /// No description provided for @roomDetailsDefaultPermissionsAction.
  ///
  /// In en, this message translates to:
  /// **'Default participant permissions'**
  String get roomDetailsDefaultPermissionsAction;

  /// No description provided for @roomDetailsDefaultPermissionsHint.
  ///
  /// In en, this message translates to:
  /// **'Choose what participants may do unless they have an individual setting.'**
  String get roomDetailsDefaultPermissionsHint;

  /// No description provided for @roomDetailsMentionPermissionsAction.
  ///
  /// In en, this message translates to:
  /// **'Who can mention everyone'**
  String get roomDetailsMentionPermissionsAction;

  /// No description provided for @roomDetailsMentionEveryone.
  ///
  /// In en, this message translates to:
  /// **'All participants'**
  String get roomDetailsMentionEveryone;

  /// No description provided for @roomDetailsMentionModerators.
  ///
  /// In en, this message translates to:
  /// **'Moderators only'**
  String get roomDetailsMentionModerators;

  /// No description provided for @roomDetailsEditPermissions.
  ///
  /// In en, this message translates to:
  /// **'Edit permissions'**
  String get roomDetailsEditPermissions;

  /// No description provided for @roomDetailsParticipantPermissionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Permissions for {name}'**
  String roomDetailsParticipantPermissionsTitle(String name);

  /// No description provided for @roomDetailsPermissionInherit.
  ///
  /// In en, this message translates to:
  /// **'Use conversation defaults'**
  String get roomDetailsPermissionInherit;

  /// No description provided for @roomDetailsPermissionCustom.
  ///
  /// In en, this message translates to:
  /// **'Use individual permissions'**
  String get roomDetailsPermissionCustom;

  /// No description provided for @roomDetailsPermissionManaged.
  ///
  /// In en, this message translates to:
  /// **'Managed by the server'**
  String get roomDetailsPermissionManaged;

  /// No description provided for @roomDetailsPermissionCallsDisabled.
  ///
  /// In en, this message translates to:
  /// **'Calls are disabled by the server. Stored call permissions are kept.'**
  String get roomDetailsPermissionCallsDisabled;

  /// No description provided for @roomDetailsPermissionResetTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset individual permissions?'**
  String get roomDetailsPermissionResetTitle;

  /// No description provided for @roomDetailsPermissionResetMessage.
  ///
  /// In en, this message translates to:
  /// **'Saving conversation defaults removes every participant\'s individual permission setting.'**
  String get roomDetailsPermissionResetMessage;

  /// No description provided for @roomDetailsPermissionResetConfirm.
  ///
  /// In en, this message translates to:
  /// **'Save and reset'**
  String get roomDetailsPermissionResetConfirm;

  /// No description provided for @roomDetailsPermissionMembershipTitle.
  ///
  /// In en, this message translates to:
  /// **'Make this person a regular member?'**
  String get roomDetailsPermissionMembershipTitle;

  /// No description provided for @roomDetailsPermissionMembershipMessage.
  ///
  /// In en, this message translates to:
  /// **'Saving changes this self-joined participant into a regular member. Closing guest access will not remove them.'**
  String get roomDetailsPermissionMembershipMessage;

  /// No description provided for @roomDetailsPermissionMembershipConfirm.
  ///
  /// In en, this message translates to:
  /// **'Save and keep member'**
  String get roomDetailsPermissionMembershipConfirm;

  /// No description provided for @roomDetailsPermissionChangeRejected.
  ///
  /// In en, this message translates to:
  /// **'The server refused this permission change.'**
  String get roomDetailsPermissionChangeRejected;

  /// No description provided for @roomDetailsPermissionPolicyChanged.
  ///
  /// In en, this message translates to:
  /// **'The permission settings changed while this editor was open. Review them again.'**
  String get roomDetailsPermissionPolicyChanged;

  /// No description provided for @callBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Call in progress'**
  String get callBannerTitle;

  /// No description provided for @callBannerRunningFor.
  ///
  /// In en, this message translates to:
  /// **'Running for {duration}'**
  String callBannerRunningFor(String duration);

  /// No description provided for @callBannerJoin.
  ///
  /// In en, this message translates to:
  /// **'Join call'**
  String get callBannerJoin;

  /// No description provided for @callStartAudio.
  ///
  /// In en, this message translates to:
  /// **'Start a call'**
  String get callStartAudio;

  /// No description provided for @callStartVideo.
  ///
  /// In en, this message translates to:
  /// **'Start a call with video'**
  String get callStartVideo;

  /// No description provided for @callBannerLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave call'**
  String get callBannerLeave;

  /// No description provided for @callBannerMute.
  ///
  /// In en, this message translates to:
  /// **'Mute microphone'**
  String get callBannerMute;

  /// No description provided for @callBannerUnmute.
  ///
  /// In en, this message translates to:
  /// **'Unmute microphone'**
  String get callBannerUnmute;

  /// No description provided for @callBannerSpeakerOn.
  ///
  /// In en, this message translates to:
  /// **'Switch to speaker'**
  String get callBannerSpeakerOn;

  /// No description provided for @callBannerSpeakerOff.
  ///
  /// In en, this message translates to:
  /// **'Switch to earpiece'**
  String get callBannerSpeakerOff;

  /// No description provided for @callBannerAudioRoute.
  ///
  /// In en, this message translates to:
  /// **'Audio output'**
  String get callBannerAudioRoute;

  /// No description provided for @callAudioRouteSpeaker.
  ///
  /// In en, this message translates to:
  /// **'Speaker'**
  String get callAudioRouteSpeaker;

  /// No description provided for @callAudioRouteEarpiece.
  ///
  /// In en, this message translates to:
  /// **'Earpiece'**
  String get callAudioRouteEarpiece;

  /// No description provided for @callAudioRouteBluetooth.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth'**
  String get callAudioRouteBluetooth;

  /// No description provided for @callAudioRouteWiredHeadset.
  ///
  /// In en, this message translates to:
  /// **'Wired headset'**
  String get callAudioRouteWiredHeadset;

  /// No description provided for @callBannerRaiseHand.
  ///
  /// In en, this message translates to:
  /// **'Raise hand'**
  String get callBannerRaiseHand;

  /// No description provided for @callBannerLowerHand.
  ///
  /// In en, this message translates to:
  /// **'Lower hand'**
  String get callBannerLowerHand;

  /// No description provided for @callBannerReact.
  ///
  /// In en, this message translates to:
  /// **'Send a reaction'**
  String get callBannerReact;

  /// No description provided for @callBannerOpenCallView.
  ///
  /// In en, this message translates to:
  /// **'Open the call view'**
  String get callBannerOpenCallView;

  /// No description provided for @callScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Call ({count})'**
  String callScreenTitle(int count);

  /// No description provided for @callScreenEnded.
  ///
  /// In en, this message translates to:
  /// **'Call ended.'**
  String get callScreenEnded;

  /// Tooltip of the button that opens one call tile full size.
  ///
  /// In en, this message translates to:
  /// **'Expand {name}\'s video'**
  String callScreenExpand(String name);

  /// Tooltip of the button that returns an expanded call tile to the grid.
  ///
  /// In en, this message translates to:
  /// **'Exit full screen'**
  String get callScreenCollapse;

  /// No description provided for @callBannerCameraOn.
  ///
  /// In en, this message translates to:
  /// **'Turn camera on'**
  String get callBannerCameraOn;

  /// No description provided for @callBannerCameraOff.
  ///
  /// In en, this message translates to:
  /// **'Turn camera off'**
  String get callBannerCameraOff;

  /// No description provided for @callBannerCameraDenied.
  ///
  /// In en, this message translates to:
  /// **'Camera access was not granted. The call continues without video.'**
  String get callBannerCameraDenied;

  /// No description provided for @callBannerCameraUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The camera could not be started. The call continues without video.'**
  String get callBannerCameraUnavailable;

  /// No description provided for @callRingAbsentTitle.
  ///
  /// In en, this message translates to:
  /// **'Not in the call'**
  String get callRingAbsentTitle;

  /// No description provided for @callRingAction.
  ///
  /// In en, this message translates to:
  /// **'Ring'**
  String get callRingAction;

  /// No description provided for @callRingSent.
  ///
  /// In en, this message translates to:
  /// **'{name} was rung'**
  String callRingSent(String name);

  /// No description provided for @callRingNoCall.
  ///
  /// In en, this message translates to:
  /// **'The call has ended.'**
  String get callRingNoCall;

  /// No description provided for @callRingFailed.
  ///
  /// In en, this message translates to:
  /// **'{name} could not be rung.'**
  String callRingFailed(String name);

  /// No description provided for @callParticipantsTitle.
  ///
  /// In en, this message translates to:
  /// **'In the call ({count})'**
  String callParticipantsTitle(int count);

  /// No description provided for @callParticipantsYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get callParticipantsYou;

  /// No description provided for @callScreenSharedBy.
  ///
  /// In en, this message translates to:
  /// **'{name} is sharing their screen'**
  String callScreenSharedBy(String name);

  /// No description provided for @callBannerShareScreen.
  ///
  /// In en, this message translates to:
  /// **'Share your screen'**
  String get callBannerShareScreen;

  /// No description provided for @callBannerStopSharing.
  ///
  /// In en, this message translates to:
  /// **'Stop sharing your screen'**
  String get callBannerStopSharing;

  /// No description provided for @callAttendanceExportAction.
  ///
  /// In en, this message translates to:
  /// **'Export attendance'**
  String get callAttendanceExportAction;

  /// No description provided for @callAttendanceExportHint.
  ///
  /// In en, this message translates to:
  /// **'Everyone the server recorded in this call, including those who already left.'**
  String get callAttendanceExportHint;

  /// No description provided for @callAttendanceExportSaved.
  ///
  /// In en, this message translates to:
  /// **'Attendance saved'**
  String get callAttendanceExportSaved;

  /// No description provided for @callAttendanceExportNoCall.
  ///
  /// In en, this message translates to:
  /// **'No call is running in this conversation.'**
  String get callAttendanceExportNoCall;

  /// No description provided for @callAttendanceExportForbidden.
  ///
  /// In en, this message translates to:
  /// **'Only a moderator can export attendance.'**
  String get callAttendanceExportForbidden;

  /// No description provided for @callAttendanceExportFailed.
  ///
  /// In en, this message translates to:
  /// **'The attendance could not be exported.'**
  String get callAttendanceExportFailed;

  /// No description provided for @callBannerStartRecording.
  ///
  /// In en, this message translates to:
  /// **'Start recording'**
  String get callBannerStartRecording;

  /// No description provided for @callBannerStopRecording.
  ///
  /// In en, this message translates to:
  /// **'Stop recording'**
  String get callBannerStopRecording;

  /// No description provided for @callParticipantConnected.
  ///
  /// In en, this message translates to:
  /// **'Audio connected'**
  String get callParticipantConnected;

  /// No description provided for @callParticipantConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting…'**
  String get callParticipantConnecting;

  /// No description provided for @callParticipantMuted.
  ///
  /// In en, this message translates to:
  /// **'Muted'**
  String get callParticipantMuted;

  /// No description provided for @callParticipantHandRaised.
  ///
  /// In en, this message translates to:
  /// **'Hand raised'**
  String get callParticipantHandRaised;

  /// No description provided for @callParticipantNotResponding.
  ///
  /// In en, this message translates to:
  /// **'Not responding'**
  String get callParticipantNotResponding;

  /// No description provided for @callBannerJoining.
  ///
  /// In en, this message translates to:
  /// **'Joining the call…'**
  String get callBannerJoining;

  /// No description provided for @callBannerTransportReady.
  ///
  /// In en, this message translates to:
  /// **'The call runs through {transport}.'**
  String callBannerTransportReady(String transport);

  /// No description provided for @callBannerAudioNegotiating.
  ///
  /// In en, this message translates to:
  /// **'Connecting audio…'**
  String get callBannerAudioNegotiating;

  /// No description provided for @callBannerAudioConnected.
  ///
  /// In en, this message translates to:
  /// **'Audio connected'**
  String get callBannerAudioConnected;

  /// No description provided for @callBannerAudioWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the other participants…'**
  String get callBannerAudioWaiting;

  /// No description provided for @callBannerMicrophoneDenied.
  ///
  /// In en, this message translates to:
  /// **'The microphone was refused. Allow it in the system settings and join again.'**
  String get callBannerMicrophoneDenied;

  /// No description provided for @callBannerMicrophoneUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The microphone could not be opened.'**
  String get callBannerMicrophoneUnavailable;

  /// No description provided for @callBannerAudioFailed.
  ///
  /// In en, this message translates to:
  /// **'The call audio could not be established.'**
  String get callBannerAudioFailed;

  /// No description provided for @callBannerAudioSignalingLost.
  ///
  /// In en, this message translates to:
  /// **'The connection to the call server dropped, so the audio stopped.'**
  String get callBannerAudioSignalingLost;

  /// No description provided for @callBannerMcuUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This server routes calls through a central media server, which this app cannot join yet.'**
  String get callBannerMcuUnsupported;

  /// No description provided for @callBannerJoinFailed.
  ///
  /// In en, this message translates to:
  /// **'Joining the call failed.'**
  String get callBannerJoinFailed;

  /// No description provided for @callBannerEncryptionUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This app does not support end-to-end encrypted calls yet.'**
  String get callBannerEncryptionUnsupported;

  /// No description provided for @callBannerSignalingUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The server has not opened a call in this conversation, so it cannot be joined.'**
  String get callBannerSignalingUnavailable;

  /// No description provided for @callBannerTransportChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking where this call goes…'**
  String get callBannerTransportChecking;

  /// No description provided for @callBannerTransportUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This call cannot be joined right now. Try again in a moment.'**
  String get callBannerTransportUnavailable;

  /// No description provided for @callBannerTransportReauth.
  ///
  /// In en, this message translates to:
  /// **'Sign in again before you can join the call.'**
  String get callBannerTransportReauth;

  /// No description provided for @callBannerTransportRoomUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This conversation is no longer available on the server.'**
  String get callBannerTransportRoomUnavailable;

  /// No description provided for @callTransportInternal.
  ///
  /// In en, this message translates to:
  /// **'this Nextcloud'**
  String get callTransportInternal;

  /// No description provided for @callTransportExternalHpb.
  ///
  /// In en, this message translates to:
  /// **'a separate call server'**
  String get callTransportExternalHpb;

  /// No description provided for @messageActionNoteToSelf.
  ///
  /// In en, this message translates to:
  /// **'Send to Note to self'**
  String get messageActionNoteToSelf;

  /// No description provided for @messageActionForward.
  ///
  /// In en, this message translates to:
  /// **'Forward'**
  String get messageActionForward;

  /// No description provided for @messageActionPrivateReply.
  ///
  /// In en, this message translates to:
  /// **'Reply privately'**
  String get messageActionPrivateReply;

  /// No description provided for @privateReplyTitle.
  ///
  /// In en, this message translates to:
  /// **'Private reply'**
  String get privateReplyTitle;

  /// No description provided for @privateReplyHint.
  ///
  /// In en, this message translates to:
  /// **'Write your reply'**
  String get privateReplyHint;

  /// No description provided for @privateReplyExplanation.
  ///
  /// In en, this message translates to:
  /// **'The reply goes to your private conversation with the author, not here.'**
  String get privateReplyExplanation;

  /// No description provided for @privateReplySend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get privateReplySend;

  /// No description provided for @privateReplySent.
  ///
  /// In en, this message translates to:
  /// **'Reply sent to your private conversation with {author}'**
  String privateReplySent(String author);

  /// No description provided for @privateReplyFailed.
  ///
  /// In en, this message translates to:
  /// **'The private reply could not be sent.'**
  String get privateReplyFailed;

  /// No description provided for @privateReplyUnsupported.
  ///
  /// In en, this message translates to:
  /// **'The server does not support private replies.'**
  String get privateReplyUnsupported;

  /// No description provided for @forwardMessageTitle.
  ///
  /// In en, this message translates to:
  /// **'Forward to conversation'**
  String get forwardMessageTitle;

  /// No description provided for @forwardNoConversations.
  ///
  /// In en, this message translates to:
  /// **'No other conversation is available.'**
  String get forwardNoConversations;

  /// No description provided for @messageForwarded.
  ///
  /// In en, this message translates to:
  /// **'Message forwarded to {conversation}'**
  String messageForwarded(String conversation);

  /// No description provided for @messageForwardFailed.
  ///
  /// In en, this message translates to:
  /// **'The message could not be forwarded.'**
  String get messageForwardFailed;

  /// No description provided for @cancelSend.
  ///
  /// In en, this message translates to:
  /// **'Cancel sending'**
  String get cancelSend;

  /// No description provided for @outboxCancelAmbiguous.
  ///
  /// In en, this message translates to:
  /// **'This message may already have reached the server, so it can no longer be cancelled.'**
  String get outboxCancelAmbiguous;

  /// No description provided for @draftMemoryOnly.
  ///
  /// In en, this message translates to:
  /// **'This message could not be saved on this device. Retry before closing the app.'**
  String get draftMemoryOnly;

  /// No description provided for @roomDetailsDeleteAction.
  ///
  /// In en, this message translates to:
  /// **'Delete conversation'**
  String get roomDetailsDeleteAction;

  /// No description provided for @roomDetailsDeleteDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete conversation?'**
  String get roomDetailsDeleteDialogTitle;

  /// No description provided for @roomDetailsDeleteDialogMessage.
  ///
  /// In en, this message translates to:
  /// **'The conversation and all of its messages are removed for everyone. This cannot be undone.'**
  String get roomDetailsDeleteDialogMessage;

  /// No description provided for @roomDetailsDeleteDialogConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get roomDetailsDeleteDialogConfirm;

  /// No description provided for @roomDetailsDeleteRejected.
  ///
  /// In en, this message translates to:
  /// **'This conversation cannot be deleted. You can only leave a one-to-one conversation.'**
  String get roomDetailsDeleteRejected;

  /// No description provided for @saveImage.
  ///
  /// In en, this message translates to:
  /// **'Save image'**
  String get saveImage;

  /// No description provided for @shareImage.
  ///
  /// In en, this message translates to:
  /// **'Share image'**
  String get shareImage;

  /// No description provided for @copyImage.
  ///
  /// In en, this message translates to:
  /// **'Copy image'**
  String get copyImage;

  /// No description provided for @imageCopying.
  ///
  /// In en, this message translates to:
  /// **'Copying image…'**
  String get imageCopying;

  /// No description provided for @imageCopied.
  ///
  /// In en, this message translates to:
  /// **'Image copied to clipboard.'**
  String get imageCopied;

  /// No description provided for @imageCopyFailed.
  ///
  /// In en, this message translates to:
  /// **'The image could not be copied to clipboard.'**
  String get imageCopyFailed;

  /// No description provided for @imageSavedToGallery.
  ///
  /// In en, this message translates to:
  /// **'Image saved to your gallery.'**
  String get imageSavedToGallery;

  /// No description provided for @imageSavePermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Saving needs access to your gallery. Grant it in the system settings and try again.'**
  String get imageSavePermissionDenied;

  /// No description provided for @imageSaveOutOfSpace.
  ///
  /// In en, this message translates to:
  /// **'There is not enough free space to save the image.'**
  String get imageSaveOutOfSpace;

  /// No description provided for @imageSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'The image could not be saved.'**
  String get imageSaveFailed;

  /// No description provided for @imageShareFailed.
  ///
  /// In en, this message translates to:
  /// **'The image could not be shared.'**
  String get imageShareFailed;

  /// No description provided for @saveAttachment.
  ///
  /// In en, this message translates to:
  /// **'Save attachment'**
  String get saveAttachment;

  /// No description provided for @shareAttachment.
  ///
  /// In en, this message translates to:
  /// **'Share attachment'**
  String get shareAttachment;

  /// No description provided for @attachmentSaved.
  ///
  /// In en, this message translates to:
  /// **'Attachment saved.'**
  String get attachmentSaved;

  /// No description provided for @attachmentSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'The attachment could not be saved.'**
  String get attachmentSaveFailed;

  /// No description provided for @attachmentShareFailed.
  ///
  /// In en, this message translates to:
  /// **'The attachment could not be shared.'**
  String get attachmentShareFailed;

  /// No description provided for @attachmentSaveCancelled.
  ///
  /// In en, this message translates to:
  /// **'Saving cancelled.'**
  String get attachmentSaveCancelled;

  /// No description provided for @attachmentDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading the attachment…'**
  String get attachmentDownloading;

  /// No description provided for @attachmentDownloadingPercent.
  ///
  /// In en, this message translates to:
  /// **'Downloading the attachment… {percent}%'**
  String attachmentDownloadingPercent(Object percent);

  /// No description provided for @attachmentDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'The attachment could not be downloaded.'**
  String get attachmentDownloadFailed;

  /// No description provided for @attachmentReauthenticationRequired.
  ///
  /// In en, this message translates to:
  /// **'Sign in again to download this attachment.'**
  String get attachmentReauthenticationRequired;

  /// No description provided for @attachmentTooLarge.
  ///
  /// In en, this message translates to:
  /// **'This attachment is too large to export.'**
  String get attachmentTooLarge;

  /// No description provided for @attachmentInvalid.
  ///
  /// In en, this message translates to:
  /// **'This attachment is no longer valid.'**
  String get attachmentInvalid;

  /// No description provided for @attachmentPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'The selected location does not allow this file to be saved.'**
  String get attachmentPermissionDenied;

  /// No description provided for @attachmentStorageFailed.
  ///
  /// In en, this message translates to:
  /// **'The attachment could not be written to the selected location.'**
  String get attachmentStorageFailed;

  /// No description provided for @jumpToOriginalMessage.
  ///
  /// In en, this message translates to:
  /// **'Show the original message'**
  String get jumpToOriginalMessage;

  /// No description provided for @jumpToMessageNotFound.
  ///
  /// In en, this message translates to:
  /// **'That message is no longer available in this conversation.'**
  String get jumpToMessageNotFound;

  /// No description provided for @jumpToMessageConversationMissing.
  ///
  /// In en, this message translates to:
  /// **'That conversation is not available on this device.'**
  String get jumpToMessageConversationMissing;

  /// No description provided for @searchMessagesErrorAccountMissing.
  ///
  /// In en, this message translates to:
  /// **'This account is no longer available.'**
  String get searchMessagesErrorAccountMissing;

  /// No description provided for @searchMessagesErrorCredentialMissing.
  ///
  /// In en, this message translates to:
  /// **'Sign in again to search messages.'**
  String get searchMessagesErrorCredentialMissing;

  /// No description provided for @searchMessagesErrorReauthentication.
  ///
  /// In en, this message translates to:
  /// **'Your session expired. Sign in again.'**
  String get searchMessagesErrorReauthentication;

  /// No description provided for @searchMessagesErrorProviderMissing.
  ///
  /// In en, this message translates to:
  /// **'This server does not offer message search.'**
  String get searchMessagesErrorProviderMissing;

  /// No description provided for @searchMessagesErrorTransient.
  ///
  /// In en, this message translates to:
  /// **'The server is busy. Try again in a moment.'**
  String get searchMessagesErrorTransient;

  /// No description provided for @searchMessagesErrorServer.
  ///
  /// In en, this message translates to:
  /// **'The server rejected the search.'**
  String get searchMessagesErrorServer;

  /// No description provided for @searchMessagesErrorInvalidResponse.
  ///
  /// In en, this message translates to:
  /// **'The server sent a search response this app could not read.'**
  String get searchMessagesErrorInvalidResponse;

  /// No description provided for @searchMessagesErrorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the server.'**
  String get searchMessagesErrorNetwork;

  /// No description provided for @addAttachment.
  ///
  /// In en, this message translates to:
  /// **'Add attachment'**
  String get addAttachment;

  /// No description provided for @attachFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose a picture'**
  String get attachFromGallery;

  /// No description provided for @attachFromCamera.
  ///
  /// In en, this message translates to:
  /// **'Take a picture'**
  String get attachFromCamera;

  /// No description provided for @attachFromFile.
  ///
  /// In en, this message translates to:
  /// **'Choose a file'**
  String get attachFromFile;

  /// No description provided for @attachmentCameraDenied.
  ///
  /// In en, this message translates to:
  /// **'Taking a picture needs camera access. Grant it in the system settings and try again.'**
  String get attachmentCameraDenied;

  /// No description provided for @attachmentCameraUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No camera is available on this device.'**
  String get attachmentCameraUnavailable;

  /// No description provided for @attachmentGalleryDenied.
  ///
  /// In en, this message translates to:
  /// **'Choosing a photo needs gallery access. Grant it in the system settings and try again.'**
  String get attachmentGalleryDenied;

  /// No description provided for @attachmentGalleryUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The photo library is unavailable on this device.'**
  String get attachmentGalleryUnavailable;

  /// No description provided for @attachmentTypeUnsupported.
  ///
  /// In en, this message translates to:
  /// **'That file type cannot be attached here.'**
  String get attachmentTypeUnsupported;

  /// No description provided for @pauseVoiceRecording.
  ///
  /// In en, this message translates to:
  /// **'Pause recording'**
  String get pauseVoiceRecording;

  /// No description provided for @resumeVoiceRecording.
  ///
  /// In en, this message translates to:
  /// **'Resume recording'**
  String get resumeVoiceRecording;

  /// No description provided for @voiceRecordingLevel.
  ///
  /// In en, this message translates to:
  /// **'Recording level'**
  String get voiceRecordingLevel;

  /// No description provided for @voicePauseFailed.
  ///
  /// In en, this message translates to:
  /// **'The recording could not be paused.'**
  String get voicePauseFailed;

  /// No description provided for @pauseVoiceMessage.
  ///
  /// In en, this message translates to:
  /// **'Pause voice message'**
  String get pauseVoiceMessage;

  /// No description provided for @voiceMessagePosition.
  ///
  /// In en, this message translates to:
  /// **'Playback position'**
  String get voiceMessagePosition;

  /// No description provided for @voiceMessageProgress.
  ///
  /// In en, this message translates to:
  /// **'{position} of {duration}'**
  String voiceMessageProgress(String position, String duration);

  /// No description provided for @settingsRemoveAccount.
  ///
  /// In en, this message translates to:
  /// **'Remove account'**
  String get settingsRemoveAccount;

  /// No description provided for @settingsRemoveAccountDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove this account?'**
  String get settingsRemoveAccountDialogTitle;

  /// No description provided for @settingsRemoveAccountDialogMessage.
  ///
  /// In en, this message translates to:
  /// **'{loginName} on {serverUrl} will be removed from this device. Its conversations, messages, drafts, queued uploads, cached pictures and voice messages, and its stored password are deleted, and the app password is revoked on the server.'**
  String settingsRemoveAccountDialogMessage(Object loginName, Object serverUrl);

  /// No description provided for @settingsRemoveAccountDialogConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get settingsRemoveAccountDialogConfirm;

  /// No description provided for @settingsRemoveAccountDone.
  ///
  /// In en, this message translates to:
  /// **'The account was removed.'**
  String get settingsRemoveAccountDone;

  /// No description provided for @settingsRemoveAccountDoneNotRevoked.
  ///
  /// In en, this message translates to:
  /// **'The account was removed from this device, but the server did not confirm the app password was revoked. The app keeps retrying for a while once the server is reachable; you can also revoke it yourself under Settings, Security on the server.'**
  String get settingsRemoveAccountDoneNotRevoked;

  /// Switch that turns a group conversation into a public one anyone with the link can join.
  ///
  /// In en, this message translates to:
  /// **'Guests'**
  String get roomDetailsGuestsLabel;

  /// Subtitle of the guest switch while the conversation is public.
  ///
  /// In en, this message translates to:
  /// **'Anyone with the link can join'**
  String get roomDetailsGuestsAllowed;

  /// Subtitle of the guest switch while the conversation is private.
  ///
  /// In en, this message translates to:
  /// **'Invited people only'**
  String get roomDetailsGuestsBlocked;

  /// Title of the dialog confirming that a public conversation becomes private.
  ///
  /// In en, this message translates to:
  /// **'Stop allowing guests?'**
  String get roomDetailsGuestsCloseDialogTitle;

  /// Body of the dialog confirming that a public conversation becomes private.
  ///
  /// In en, this message translates to:
  /// **'The link stops working and any guest who joined through it loses access. Invited participants are not affected.'**
  String get roomDetailsGuestsCloseDialogMessage;

  /// Confirm button that turns a public conversation private.
  ///
  /// In en, this message translates to:
  /// **'Make private'**
  String get roomDetailsGuestsCloseDialogConfirm;

  /// Action that opens the system share sheet with the conversation's guest link.
  ///
  /// In en, this message translates to:
  /// **'Share the guest link'**
  String get roomDetailsInviteLinkAction;

  /// Subtitle explaining what the shared guest link grants.
  ///
  /// In en, this message translates to:
  /// **'Anyone with this link can join as a guest'**
  String get roomDetailsInviteLinkSubtitle;

  /// Subject line offered to the system share sheet for a guest link.
  ///
  /// In en, this message translates to:
  /// **'Join the conversation'**
  String get roomDetailsInviteLinkShareSubject;

  /// Label of the conversation password action.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get roomDetailsPasswordLabel;

  /// Subtitle shown while the public conversation is password protected.
  ///
  /// In en, this message translates to:
  /// **'Guests need a password'**
  String get roomDetailsPasswordSet;

  /// Subtitle shown while the public conversation has no password.
  ///
  /// In en, this message translates to:
  /// **'No password'**
  String get roomDetailsPasswordUnset;

  /// Title of the dialog that sets the conversation password.
  ///
  /// In en, this message translates to:
  /// **'Password for guests'**
  String get roomDetailsPasswordDialogTitle;

  /// Label of the password text field.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get roomDetailsPasswordFieldLabel;

  /// No description provided for @roomDetailsPasswordShow.
  ///
  /// In en, this message translates to:
  /// **'Show the password'**
  String get roomDetailsPasswordShow;

  /// No description provided for @roomDetailsPasswordHide.
  ///
  /// In en, this message translates to:
  /// **'Hide the password'**
  String get roomDetailsPasswordHide;

  /// Action that clears the conversation password.
  ///
  /// In en, this message translates to:
  /// **'Remove the password'**
  String get roomDetailsPasswordRemoveAction;

  /// Title of the dialog confirming that the conversation password is removed.
  ///
  /// In en, this message translates to:
  /// **'Remove the password?'**
  String get roomDetailsPasswordRemoveDialogTitle;

  /// Body of the dialog confirming that the conversation password is removed.
  ///
  /// In en, this message translates to:
  /// **'Anyone with the link will be able to join without a password.'**
  String get roomDetailsPasswordRemoveDialogMessage;

  /// Confirm button that clears the conversation password.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get roomDetailsPasswordRemoveDialogConfirm;

  /// Message shown when the server rejects a password and sends no explanation.
  ///
  /// In en, this message translates to:
  /// **'The server refused this password.'**
  String get roomDetailsPasswordRejected;

  /// Label of the lobby switch.
  ///
  /// In en, this message translates to:
  /// **'Lobby'**
  String get roomDetailsLobbyLabel;

  /// No description provided for @roomDetailsBreakoutLabel.
  ///
  /// In en, this message translates to:
  /// **'Breakout rooms'**
  String get roomDetailsBreakoutLabel;

  /// No description provided for @roomDetailsBreakoutNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'None yet'**
  String get roomDetailsBreakoutNotConfigured;

  /// No description provided for @roomDetailsBreakoutStopped.
  ///
  /// In en, this message translates to:
  /// **'Created, not started'**
  String get roomDetailsBreakoutStopped;

  /// No description provided for @roomDetailsBreakoutStarted.
  ///
  /// In en, this message translates to:
  /// **'Started'**
  String get roomDetailsBreakoutStarted;

  /// No description provided for @roomDetailsBreakoutAssistanceRequested.
  ///
  /// In en, this message translates to:
  /// **'Started — {rooms} asks for a moderator'**
  String roomDetailsBreakoutAssistanceRequested(String rooms);

  /// No description provided for @roomDetailsBreakoutCreate.
  ///
  /// In en, this message translates to:
  /// **'Create breakout rooms'**
  String get roomDetailsBreakoutCreate;

  /// No description provided for @roomDetailsBreakoutCreateDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'How many breakout rooms?'**
  String get roomDetailsBreakoutCreateDialogTitle;

  /// No description provided for @roomDetailsBreakoutFewer.
  ///
  /// In en, this message translates to:
  /// **'One room fewer'**
  String get roomDetailsBreakoutFewer;

  /// No description provided for @roomDetailsBreakoutMore.
  ///
  /// In en, this message translates to:
  /// **'One room more'**
  String get roomDetailsBreakoutMore;

  /// No description provided for @roomDetailsBreakoutModeAutomatic.
  ///
  /// In en, this message translates to:
  /// **'Spread everyone evenly'**
  String get roomDetailsBreakoutModeAutomatic;

  /// No description provided for @roomDetailsBreakoutModeManual.
  ///
  /// In en, this message translates to:
  /// **'Assign people myself'**
  String get roomDetailsBreakoutModeManual;

  /// No description provided for @roomDetailsBreakoutModeFree.
  ///
  /// In en, this message translates to:
  /// **'Let people pick a room'**
  String get roomDetailsBreakoutModeFree;

  /// No description provided for @roomDetailsBreakoutAssignTitle.
  ///
  /// In en, this message translates to:
  /// **'Who goes where'**
  String get roomDetailsBreakoutAssignTitle;

  /// No description provided for @roomDetailsBreakoutAssignRoom.
  ///
  /// In en, this message translates to:
  /// **'Room {number}'**
  String roomDetailsBreakoutAssignRoom(int number);

  /// No description provided for @roomDetailsBreakoutAssignUnassigned.
  ///
  /// In en, this message translates to:
  /// **'Not assigned'**
  String get roomDetailsBreakoutAssignUnassigned;

  /// No description provided for @roomDetailsBreakoutAssignConfirm.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get roomDetailsBreakoutAssignConfirm;

  /// No description provided for @roomDetailsBreakoutSwitch.
  ///
  /// In en, this message translates to:
  /// **'Move to another room'**
  String get roomDetailsBreakoutSwitch;

  /// No description provided for @roomDetailsBreakoutSwitchTitle.
  ///
  /// In en, this message translates to:
  /// **'Which room?'**
  String get roomDetailsBreakoutSwitchTitle;

  /// No description provided for @roomDetailsBreakoutSwitchEmpty.
  ///
  /// In en, this message translates to:
  /// **'No breakout room is open right now.'**
  String get roomDetailsBreakoutSwitchEmpty;

  /// No description provided for @roomDetailsBreakoutSwitched.
  ///
  /// In en, this message translates to:
  /// **'You are now in {name}.'**
  String roomDetailsBreakoutSwitched(String name);

  /// No description provided for @roomDetailsBreakoutStart.
  ///
  /// In en, this message translates to:
  /// **'Start the breakout rooms'**
  String get roomDetailsBreakoutStart;

  /// No description provided for @roomDetailsBreakoutStop.
  ///
  /// In en, this message translates to:
  /// **'Stop the breakout rooms'**
  String get roomDetailsBreakoutStop;

  /// No description provided for @roomDetailsBreakoutBroadcast.
  ///
  /// In en, this message translates to:
  /// **'Message all breakout rooms'**
  String get roomDetailsBreakoutBroadcast;

  /// No description provided for @roomDetailsBreakoutBroadcastHint.
  ///
  /// In en, this message translates to:
  /// **'One message, posted in every breakout room'**
  String get roomDetailsBreakoutBroadcastHint;

  /// No description provided for @roomDetailsBreakoutBroadcastSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get roomDetailsBreakoutBroadcastSend;

  /// No description provided for @roomDetailsBreakoutRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove the breakout rooms'**
  String get roomDetailsBreakoutRemove;

  /// No description provided for @roomDetailsBreakoutRemoveDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove the breakout rooms?'**
  String get roomDetailsBreakoutRemoveDialogTitle;

  /// No description provided for @roomDetailsBreakoutRemoveDialogMessage.
  ///
  /// In en, this message translates to:
  /// **'The breakout rooms and their chats are deleted. The main conversation stays.'**
  String get roomDetailsBreakoutRemoveDialogMessage;

  /// No description provided for @roomDetailsBreakoutRemoveDialogConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get roomDetailsBreakoutRemoveDialogConfirm;

  /// No description provided for @roomDetailsBreakoutRequestAssistance.
  ///
  /// In en, this message translates to:
  /// **'Ask a moderator to come over'**
  String get roomDetailsBreakoutRequestAssistance;

  /// No description provided for @roomDetailsBreakoutWithdrawAssistance.
  ///
  /// In en, this message translates to:
  /// **'Withdraw the request for a moderator'**
  String get roomDetailsBreakoutWithdrawAssistance;

  /// Subtitle shown while the lobby is off.
  ///
  /// In en, this message translates to:
  /// **'Everyone can take part'**
  String get roomDetailsLobbyOff;

  /// Subtitle shown while the lobby is on without an end time.
  ///
  /// In en, this message translates to:
  /// **'Only moderators can take part'**
  String get roomDetailsLobbyOn;

  /// Subtitle shown while the lobby is on and lifts itself at a set time.
  ///
  /// In en, this message translates to:
  /// **'Only moderators until {time}'**
  String roomDetailsLobbyOnUntil(String time);

  /// Title of the dialog that turns the lobby on.
  ///
  /// In en, this message translates to:
  /// **'Open the lobby'**
  String get roomDetailsLobbyDialogTitle;

  /// Body of the dialog that turns the lobby on.
  ///
  /// In en, this message translates to:
  /// **'While the lobby is on, only moderators can read, write and call. Pick when it should open, or leave it for a moderator to open by hand.'**
  String get roomDetailsLobbyDialogMessage;

  /// Option that keeps the lobby on until a moderator turns it off.
  ///
  /// In en, this message translates to:
  /// **'No end time'**
  String get roomDetailsLobbyTimerNone;

  /// Option that opens the pickers for the lobby end time.
  ///
  /// In en, this message translates to:
  /// **'Pick a date and time'**
  String get roomDetailsLobbyTimerPick;

  /// Confirm button that turns the lobby on.
  ///
  /// In en, this message translates to:
  /// **'Turn the lobby on'**
  String get roomDetailsLobbyDialogConfirm;

  /// Label of the SIP dial-in room setting.
  ///
  /// In en, this message translates to:
  /// **'Phone and SIP dial-in'**
  String get roomDetailsSipLabel;

  /// SIP room setting option that disables dial-in.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get roomDetailsSipDisabled;

  /// SIP room setting option that requires each attendee's PIN.
  ///
  /// In en, this message translates to:
  /// **'Enabled with a personal PIN'**
  String get roomDetailsSipWithPin;

  /// SIP room setting option that allows dial-in without a PIN.
  ///
  /// In en, this message translates to:
  /// **'Enabled without a PIN'**
  String get roomDetailsSipWithoutPin;

  /// Title of the SIP dial-in mode picker.
  ///
  /// In en, this message translates to:
  /// **'Phone and SIP dial-in'**
  String get roomDetailsSipDialogTitle;

  /// Error shown when a server advertises SIP but has no configured bridge.
  ///
  /// In en, this message translates to:
  /// **'SIP dial-in is not configured on this server.'**
  String get roomDetailsSipNotConfigured;

  /// No description provided for @roomDetailsSipDialInHeader.
  ///
  /// In en, this message translates to:
  /// **'Dial-in information'**
  String get roomDetailsSipDialInHeader;

  /// No description provided for @roomDetailsSipInstructionsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Dial-in instructions could not be loaded.'**
  String get roomDetailsSipInstructionsLoadError;

  /// No description provided for @roomDetailsSipInstructionsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The server did not provide dial-in instructions.'**
  String get roomDetailsSipInstructionsUnavailable;

  /// No description provided for @roomDetailsSipMeetingId.
  ///
  /// In en, this message translates to:
  /// **'Meeting ID'**
  String get roomDetailsSipMeetingId;

  /// No description provided for @roomDetailsSipPersonalPin.
  ///
  /// In en, this message translates to:
  /// **'Your PIN'**
  String get roomDetailsSipPersonalPin;

  /// No description provided for @roomDetailsSipPinUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The server has not provided your PIN yet.'**
  String get roomDetailsSipPinUnavailable;

  /// No description provided for @roomDetailsMeetingAction.
  ///
  /// In en, this message translates to:
  /// **'Schedule a meeting'**
  String get roomDetailsMeetingAction;

  /// No description provided for @roomDetailsMeetingHint.
  ///
  /// In en, this message translates to:
  /// **'Writes an event and invites the participants'**
  String get roomDetailsMeetingHint;

  /// No description provided for @roomDetailsMeetingCalendarLabel.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get roomDetailsMeetingCalendarLabel;

  /// No description provided for @roomDetailsMeetingTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get roomDetailsMeetingTitleLabel;

  /// No description provided for @roomDetailsMeetingStartLabel.
  ///
  /// In en, this message translates to:
  /// **'Starts'**
  String get roomDetailsMeetingStartLabel;

  /// No description provided for @roomDetailsMeetingDurationLabel.
  ///
  /// In en, this message translates to:
  /// **'Lasts'**
  String get roomDetailsMeetingDurationLabel;

  /// No description provided for @roomDetailsMeetingConfirm.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get roomDetailsMeetingConfirm;

  /// No description provided for @roomDetailsMeetingScheduled.
  ///
  /// In en, this message translates to:
  /// **'The meeting is in the calendar'**
  String get roomDetailsMeetingScheduled;

  /// No description provided for @roomDetailsMeetingNoCalendars.
  ///
  /// In en, this message translates to:
  /// **'This account has no calendar to write to.'**
  String get roomDetailsMeetingNoCalendars;

  /// No description provided for @roomDetailsMeetingCalendarRefused.
  ///
  /// In en, this message translates to:
  /// **'That calendar would not take the meeting. Try another one.'**
  String get roomDetailsMeetingCalendarRefused;

  /// No description provided for @roomDetailsMeetingNoEmail.
  ///
  /// In en, this message translates to:
  /// **'Your account has no e-mail address, so nobody can be invited.'**
  String get roomDetailsMeetingNoEmail;

  /// No description provided for @roomDetailsMeetingStartInThePast.
  ///
  /// In en, this message translates to:
  /// **'Pick a moment in the future.'**
  String get roomDetailsMeetingStartInThePast;

  /// No description provided for @roomDetailsMeetingEndBeforeStart.
  ///
  /// In en, this message translates to:
  /// **'The meeting has to end after it starts.'**
  String get roomDetailsMeetingEndBeforeStart;

  /// No description provided for @roomDetailsMeetingFailed.
  ///
  /// In en, this message translates to:
  /// **'The meeting could not be scheduled.'**
  String get roomDetailsMeetingFailed;

  /// No description provided for @roomDetailsMeetingAmbiguous.
  ///
  /// In en, this message translates to:
  /// **'The answer never arrived. Check the calendar before scheduling again — a second attempt would invite everybody twice.'**
  String get roomDetailsMeetingAmbiguous;

  /// No description provided for @roomDetailsMeetingDurationMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes, plural, =1{1 minute} other{{minutes} minutes}}'**
  String roomDetailsMeetingDurationMinutes(int minutes);

  /// No description provided for @roomDetailsUnbindAction.
  ///
  /// In en, this message translates to:
  /// **'Keep this conversation'**
  String get roomDetailsUnbindAction;

  /// No description provided for @roomDetailsUnbindHint.
  ///
  /// In en, this message translates to:
  /// **'Detach it from the event it was made for, so it stays afterwards'**
  String get roomDetailsUnbindHint;

  /// No description provided for @roomDetailsUnbindConfirm.
  ///
  /// In en, this message translates to:
  /// **'The conversation will stay after the event it belongs to is gone. This cannot be undone from here.'**
  String get roomDetailsUnbindConfirm;

  /// No description provided for @roomDetailsUnbindDone.
  ///
  /// In en, this message translates to:
  /// **'The conversation now stands on its own'**
  String get roomDetailsUnbindDone;

  /// No description provided for @roomDetailsUnbindKeptAsPhoneRoom.
  ///
  /// In en, this message translates to:
  /// **'The conversation is kept, as a permanent phone room'**
  String get roomDetailsUnbindKeptAsPhoneRoom;

  /// Opens the discovery scope of an open conversation.
  ///
  /// In en, this message translates to:
  /// **'Who can find this conversation'**
  String get roomDetailsListableLabel;

  /// No description provided for @roomDetailsListableParticipants.
  ///
  /// In en, this message translates to:
  /// **'Only its participants'**
  String get roomDetailsListableParticipants;

  /// No description provided for @roomDetailsListableRegular.
  ///
  /// In en, this message translates to:
  /// **'Anyone with an account'**
  String get roomDetailsListableRegular;

  /// No description provided for @roomDetailsListableEveryone.
  ///
  /// In en, this message translates to:
  /// **'Everyone, guest accounts included'**
  String get roomDetailsListableEveryone;

  /// Label of the read-only switch.
  ///
  /// In en, this message translates to:
  /// **'Read-only'**
  String get roomDetailsReadOnlyToggleLabel;

  /// Subtitle shown while the conversation is read-only.
  ///
  /// In en, this message translates to:
  /// **'Nobody can write or call'**
  String get roomDetailsReadOnlyToggleOn;

  /// Subtitle shown while the conversation is read-write.
  ///
  /// In en, this message translates to:
  /// **'Everyone can write'**
  String get roomDetailsReadOnlyToggleOff;

  /// Title of the dialog that turns read-only mode on.
  ///
  /// In en, this message translates to:
  /// **'Lock the conversation?'**
  String get roomDetailsReadOnlyDialogTitle;

  /// Body of the dialog that turns read-only mode on.
  ///
  /// In en, this message translates to:
  /// **'Nobody will be able to send messages or start a call until a moderator unlocks it again.'**
  String get roomDetailsReadOnlyDialogMessage;

  /// Confirm button that turns read-only mode on.
  ///
  /// In en, this message translates to:
  /// **'Lock'**
  String get roomDetailsReadOnlyDialogConfirm;

  /// Action that opens the conversation avatar options.
  ///
  /// In en, this message translates to:
  /// **'Conversation picture'**
  String get roomDetailsAvatarAction;

  /// Title of the dialog that picks an emoji as the conversation picture.
  ///
  /// In en, this message translates to:
  /// **'Conversation picture'**
  String get roomDetailsAvatarDialogTitle;

  /// Body of the dialog that picks an emoji as the conversation picture.
  ///
  /// In en, this message translates to:
  /// **'Pick an emoji to use as the conversation picture.'**
  String get roomDetailsAvatarDialogMessage;

  /// Confirm button that sets the picked emoji as the conversation picture.
  ///
  /// In en, this message translates to:
  /// **'Use this emoji'**
  String get roomDetailsAvatarSetAction;

  /// No description provided for @roomDetailsAvatarColorLabel.
  ///
  /// In en, this message translates to:
  /// **'Background colour'**
  String get roomDetailsAvatarColorLabel;

  /// No description provided for @roomDetailsAvatarColorDefault.
  ///
  /// In en, this message translates to:
  /// **'Follow light or dark mode'**
  String get roomDetailsAvatarColorDefault;

  /// No description provided for @roomDetailsChatBackgroundAction.
  ///
  /// In en, this message translates to:
  /// **'Chat background'**
  String get roomDetailsChatBackgroundAction;

  /// No description provided for @roomDetailsAvatarColorSemantics.
  ///
  /// In en, this message translates to:
  /// **'Colour {color}'**
  String roomDetailsAvatarColorSemantics(String color);

  /// Action that removes a custom conversation picture.
  ///
  /// In en, this message translates to:
  /// **'Remove the picture'**
  String get roomDetailsAvatarRemoveAction;

  /// Accessibility label of one selectable emoji.
  ///
  /// In en, this message translates to:
  /// **'Emoji {emoji}'**
  String roomDetailsAvatarEmojiSemantics(String emoji);

  /// Moderation action that bans one attendee.
  ///
  /// In en, this message translates to:
  /// **'Ban from the conversation'**
  String get roomDetailsBanParticipant;

  /// Title of the dialog confirming a ban.
  ///
  /// In en, this message translates to:
  /// **'Ban this participant?'**
  String get roomDetailsBanDialogTitle;

  /// Body of the dialog confirming a ban.
  ///
  /// In en, this message translates to:
  /// **'{name} is removed from the conversation and cannot rejoin until the ban is lifted.'**
  String roomDetailsBanDialogMessage(String name);

  /// Label of the optional internal ban note field.
  ///
  /// In en, this message translates to:
  /// **'Reason (only moderators see it)'**
  String get roomDetailsBanNoteLabel;

  /// Confirm button that bans an attendee.
  ///
  /// In en, this message translates to:
  /// **'Ban'**
  String get roomDetailsBanDialogConfirm;

  /// Action that opens the list of bans on the conversation.
  ///
  /// In en, this message translates to:
  /// **'Banned participants'**
  String get roomDetailsBansAction;

  /// Title of the dialog listing the bans on the conversation.
  ///
  /// In en, this message translates to:
  /// **'Banned participants'**
  String get roomDetailsBansDialogTitle;

  /// Message shown when the conversation has no bans.
  ///
  /// In en, this message translates to:
  /// **'Nobody is banned.'**
  String get roomDetailsBansEmpty;

  /// Message shown when the ban list fails to load.
  ///
  /// In en, this message translates to:
  /// **'Bans could not be loaded.'**
  String get roomDetailsBansLoadError;

  /// Action that lifts one ban.
  ///
  /// In en, this message translates to:
  /// **'Lift the ban'**
  String get roomDetailsUnbanAction;

  /// Message shown when the server refuses a ban.
  ///
  /// In en, this message translates to:
  /// **'The server refused this ban.'**
  String get roomDetailsBanRejected;

  /// Destructive moderator action that clears the conversation history for everyone.
  ///
  /// In en, this message translates to:
  /// **'Clear conversation history'**
  String get roomDetailsClearHistoryAction;

  /// Title of the dialog confirming conversation history clearing.
  ///
  /// In en, this message translates to:
  /// **'Clear conversation history?'**
  String get roomDetailsClearHistoryDialogTitle;

  /// Warning shown before conversation history is cleared.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes messages and threads for everyone in this conversation. This cannot be undone.'**
  String get roomDetailsClearHistoryDialogMessage;

  /// Button that confirms conversation history clearing.
  ///
  /// In en, this message translates to:
  /// **'Clear history'**
  String get roomDetailsClearHistoryConfirm;

  /// Confirmation shown after conversation history was cleared and refreshed.
  ///
  /// In en, this message translates to:
  /// **'Conversation history was cleared.'**
  String get roomDetailsClearHistorySucceeded;

  /// Warning shown after a 202 clear-history success.
  ///
  /// In en, this message translates to:
  /// **'Conversation history was cleared here. External services may still retain copies.'**
  String get roomDetailsClearHistoryExternalCopiesWarning;

  /// Success message shown when the destructive request succeeded but its follow-up refresh failed.
  ///
  /// In en, this message translates to:
  /// **'Conversation history was cleared, but the latest conversation state could not be loaded yet. Reopen the conversation to refresh it.'**
  String get roomDetailsClearHistoryRefreshFailed;

  /// Moderator action that uploads a CSV of e-mail addresses as conversation invitations.
  ///
  /// In en, this message translates to:
  /// **'Invite by e-mail from a CSV file'**
  String get roomDetailsEmailInvitationsAction;

  /// Label of the file type group offered by the CSV file picker.
  ///
  /// In en, this message translates to:
  /// **'CSV file'**
  String get roomDetailsEmailInvitationsFileTypeLabel;

  /// Refusal shown before uploading when the chosen CSV exceeds the client-side size bound.
  ///
  /// In en, this message translates to:
  /// **'This file is larger than {limit} kB. Split the list and import it in parts.'**
  String roomDetailsEmailInvitationsFileTooLarge(int limit);

  /// Error shown when the chosen file cannot be read from the device.
  ///
  /// In en, this message translates to:
  /// **'This file could not be read.'**
  String get roomDetailsEmailInvitationsFileUnreadable;

  /// Title of the dialog showing what a CSV import would do.
  ///
  /// In en, this message translates to:
  /// **'Import preview'**
  String get roomDetailsEmailInvitationsPreviewTitle;

  /// Statement that the preview is side-effect free.
  ///
  /// In en, this message translates to:
  /// **'Nothing has been sent yet. This is only a preview of what the server found in the file.'**
  String get roomDetailsEmailInvitationsPreviewNothingSent;

  /// How many addresses the server would invite.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No new address to invite} =1{1 address will be invited} other{{count} addresses will be invited}}'**
  String roomDetailsEmailInvitationsPreviewInvites(int count);

  /// How many addresses the server would skip as duplicates.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No duplicate} =1{1 address is already invited or repeated} other{{count} addresses are already invited or repeated}}'**
  String roomDetailsEmailInvitationsPreviewDuplicates(int count);

  /// Button that turns the preview into a real send.
  ///
  /// In en, this message translates to:
  /// **'Send invitations'**
  String get roomDetailsEmailInvitationsSendConfirm;

  /// Confirmation shown after invitations really went out.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 invitation was sent.} other{{count} invitations were sent.}}'**
  String roomDetailsEmailInvitationsSent(int count);

  /// Error listing the CSV line numbers the server rejected.
  ///
  /// In en, this message translates to:
  /// **'The server refused the file and imported nothing. Invalid lines: {lines}.'**
  String roomDetailsEmailInvitationsInvalidRows(String lines);

  /// Error shown when the server refused the file itself rather than individual rows.
  ///
  /// In en, this message translates to:
  /// **'The server could not read this file. The first line must be a header containing an \"email\" column.'**
  String get roomDetailsEmailInvitationsFileRejected;

  /// Error shown when a real send ended without a usable answer.
  ///
  /// In en, this message translates to:
  /// **'The connection dropped while the invitations were being sent, so it is not known whether they went out. Check the participant list before trying again — nothing was repeated automatically.'**
  String get roomDetailsEmailInvitationsUncertain;

  /// Moderator action that mails every e-mail attendee their invitation again.
  ///
  /// In en, this message translates to:
  /// **'Resend e-mail invitations'**
  String get roomDetailsResendInvitationsAction;

  /// Title of the dialog confirming a resend to every e-mail attendee.
  ///
  /// In en, this message translates to:
  /// **'Resend e-mail invitations?'**
  String get roomDetailsResendInvitationsDialogTitle;

  /// Body of the dialog confirming a resend to every e-mail attendee.
  ///
  /// In en, this message translates to:
  /// **'Every e-mail attendee of this conversation receives their invitation again.'**
  String get roomDetailsResendInvitationsDialogMessage;

  /// Confirming button of the resend dialog.
  ///
  /// In en, this message translates to:
  /// **'Resend'**
  String get roomDetailsResendInvitationsConfirm;

  /// Confirmation shown after every e-mail attendee was mailed again.
  ///
  /// In en, this message translates to:
  /// **'The invitations were sent again.'**
  String get roomDetailsResendInvitationsSent;

  /// Participant menu action that mails one e-mail attendee their invitation again.
  ///
  /// In en, this message translates to:
  /// **'Resend invitation'**
  String get roomDetailsResendInvitation;

  /// Confirmation shown after one e-mail attendee was mailed again.
  ///
  /// In en, this message translates to:
  /// **'The invitation was sent again.'**
  String get roomDetailsResendInvitationSent;

  /// Action that manages this participant's tags for a conversation.
  ///
  /// In en, this message translates to:
  /// **'Conversation tags'**
  String get roomDetailsConversationTagsAction;

  /// Number of tags currently assigned to the conversation.
  ///
  /// In en, this message translates to:
  /// **'Selected: {count}'**
  String roomDetailsConversationTagsSelectedCount(int count);

  /// Title of the conversation tag assignment dialog.
  ///
  /// In en, this message translates to:
  /// **'Conversation tags'**
  String get roomDetailsConversationTagsDialogTitle;

  /// Explanation of the per-account tag assignment.
  ///
  /// In en, this message translates to:
  /// **'Choose the tags used to organise this conversation for your account.'**
  String get roomDetailsConversationTagsDialogHint;

  /// Empty state when the user owns no custom conversation tags.
  ///
  /// In en, this message translates to:
  /// **'Create a custom tag in Nextcloud Talk before assigning it here.'**
  String get roomDetailsConversationTagsEmpty;

  /// Button that replaces the conversation's complete tag assignment.
  ///
  /// In en, this message translates to:
  /// **'Save tags'**
  String get roomDetailsConversationTagsSave;

  /// Confirmation after the server returned the updated conversation.
  ///
  /// In en, this message translates to:
  /// **'Conversation tags updated.'**
  String get roomDetailsConversationTagsSaved;

  /// Message shown when a fresh capability read no longer admits tags.
  ///
  /// In en, this message translates to:
  /// **'This server no longer supports conversation tags.'**
  String get roomDetailsConversationTagsUnsupported;

  /// Button that opens the gallery to pick a conversation picture.
  ///
  /// In en, this message translates to:
  /// **'Choose a picture'**
  String get roomDetailsAvatarPickImage;

  /// Message shown when the picked file is not a type the server accepts.
  ///
  /// In en, this message translates to:
  /// **'Only a square PNG or JPEG works as a conversation picture.'**
  String get roomDetailsAvatarTypeRejected;

  /// Message shown when the picked picture exceeds the upload limit.
  ///
  /// In en, this message translates to:
  /// **'That picture is too large.'**
  String get roomDetailsAvatarTooLarge;

  /// Message shown when the server refuses an avatar upload without an explanation.
  ///
  /// In en, this message translates to:
  /// **'The server would not take this picture.'**
  String get roomDetailsAvatarRejected;

  /// No description provided for @messageActionPin.
  ///
  /// In en, this message translates to:
  /// **'Pin message'**
  String get messageActionPin;

  /// No description provided for @messageActionUnpin.
  ///
  /// In en, this message translates to:
  /// **'Unpin message'**
  String get messageActionUnpin;

  /// No description provided for @messagePinned.
  ///
  /// In en, this message translates to:
  /// **'Message pinned'**
  String get messagePinned;

  /// No description provided for @messageUnpinned.
  ///
  /// In en, this message translates to:
  /// **'Message unpinned'**
  String get messageUnpinned;

  /// No description provided for @pinnedMessageLabel.
  ///
  /// In en, this message translates to:
  /// **'Pinned message'**
  String get pinnedMessageLabel;

  /// No description provided for @pinnedMessageUntil.
  ///
  /// In en, this message translates to:
  /// **'Pinned until {moment}'**
  String pinnedMessageUntil(String moment);

  /// No description provided for @pinnedMessageOpen.
  ///
  /// In en, this message translates to:
  /// **'Show pinned message'**
  String get pinnedMessageOpen;

  /// No description provided for @pinnedMessageHide.
  ///
  /// In en, this message translates to:
  /// **'Hide for me'**
  String get pinnedMessageHide;

  /// No description provided for @messageActionRemind.
  ///
  /// In en, this message translates to:
  /// **'Remind me'**
  String get messageActionRemind;

  /// No description provided for @reminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Remind me about this message'**
  String get reminderTitle;

  /// No description provided for @reminderLaterToday.
  ///
  /// In en, this message translates to:
  /// **'Later today'**
  String get reminderLaterToday;

  /// No description provided for @reminderTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow morning'**
  String get reminderTomorrow;

  /// No description provided for @reminderThisWeekend.
  ///
  /// In en, this message translates to:
  /// **'This weekend'**
  String get reminderThisWeekend;

  /// No description provided for @reminderNextWeek.
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get reminderNextWeek;

  /// No description provided for @reminderCustom.
  ///
  /// In en, this message translates to:
  /// **'Pick a date and time'**
  String get reminderCustom;

  /// No description provided for @reminderRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove reminder'**
  String get reminderRemove;

  /// No description provided for @reminderSet.
  ///
  /// In en, this message translates to:
  /// **'Reminder set for {time}'**
  String reminderSet(String time);

  /// No description provided for @reminderRemoved.
  ///
  /// In en, this message translates to:
  /// **'Reminder removed'**
  String get reminderRemoved;

  /// No description provided for @reminderExisting.
  ///
  /// In en, this message translates to:
  /// **'Reminder set for {time}'**
  String reminderExisting(String time);

  /// No description provided for @scheduleMessage.
  ///
  /// In en, this message translates to:
  /// **'Send later'**
  String get scheduleMessage;

  /// No description provided for @scheduleMessageTitle.
  ///
  /// In en, this message translates to:
  /// **'Send this message later'**
  String get scheduleMessageTitle;

  /// No description provided for @scheduleMessageSet.
  ///
  /// In en, this message translates to:
  /// **'Message scheduled for {time}'**
  String scheduleMessageSet(String time);

  /// No description provided for @scheduledMessagesTitle.
  ///
  /// In en, this message translates to:
  /// **'Scheduled messages'**
  String get scheduledMessagesTitle;

  /// No description provided for @scheduledMessagesOpen.
  ///
  /// In en, this message translates to:
  /// **'Scheduled messages'**
  String get scheduledMessagesOpen;

  /// No description provided for @scheduledMessagesEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing is scheduled in this conversation.'**
  String get scheduledMessagesEmpty;

  /// No description provided for @scheduledMessageDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete scheduled message'**
  String get scheduledMessageDelete;

  /// No description provided for @scheduledMessageDeleted.
  ///
  /// In en, this message translates to:
  /// **'Scheduled message deleted'**
  String get scheduledMessageDeleted;

  /// No description provided for @scheduleTimeInPast.
  ///
  /// In en, this message translates to:
  /// **'Pick a time in the future.'**
  String get scheduleTimeInPast;

  /// No description provided for @roomDetailsSharedItemsAction.
  ///
  /// In en, this message translates to:
  /// **'Shared items'**
  String get roomDetailsSharedItemsAction;

  /// No description provided for @sharedItemsTitle.
  ///
  /// In en, this message translates to:
  /// **'Shared items'**
  String get sharedItemsTitle;

  /// No description provided for @sharedItemsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing has been shared in this category yet.'**
  String get sharedItemsEmpty;

  /// No description provided for @sharedItemsLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get sharedItemsLoadMore;

  /// No description provided for @sharedItemsCategoryAudio.
  ///
  /// In en, this message translates to:
  /// **'Audio'**
  String get sharedItemsCategoryAudio;

  /// No description provided for @sharedItemsCategoryDeckCards.
  ///
  /// In en, this message translates to:
  /// **'Deck cards'**
  String get sharedItemsCategoryDeckCards;

  /// No description provided for @sharedItemsCategoryFiles.
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get sharedItemsCategoryFiles;

  /// No description provided for @sharedItemsCategoryLocations.
  ///
  /// In en, this message translates to:
  /// **'Locations'**
  String get sharedItemsCategoryLocations;

  /// No description provided for @sharedItemsCategoryMedia.
  ///
  /// In en, this message translates to:
  /// **'Media'**
  String get sharedItemsCategoryMedia;

  /// No description provided for @sharedItemsCategoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get sharedItemsCategoryOther;

  /// No description provided for @sharedItemsCategoryPinned.
  ///
  /// In en, this message translates to:
  /// **'Pinned'**
  String get sharedItemsCategoryPinned;

  /// No description provided for @sharedItemsCategoryPolls.
  ///
  /// In en, this message translates to:
  /// **'Polls'**
  String get sharedItemsCategoryPolls;

  /// No description provided for @sharedItemsCategoryRecordings.
  ///
  /// In en, this message translates to:
  /// **'Recordings'**
  String get sharedItemsCategoryRecordings;

  /// No description provided for @sharedItemsCategoryVoice.
  ///
  /// In en, this message translates to:
  /// **'Voice messages'**
  String get sharedItemsCategoryVoice;

  /// No description provided for @sharedItemsUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Shared items are not available for this conversation.'**
  String get sharedItemsUnsupported;

  /// No description provided for @sharedItemsLobbyRestricted.
  ///
  /// In en, this message translates to:
  /// **'Shared items are hidden while you are waiting in the lobby.'**
  String get sharedItemsLobbyRestricted;

  /// No description provided for @sharedItemsInvalidResponse.
  ///
  /// In en, this message translates to:
  /// **'The server returned an invalid shared-items response.'**
  String get sharedItemsInvalidResponse;

  /// No description provided for @messageActionTranslate.
  ///
  /// In en, this message translates to:
  /// **'Translate'**
  String get messageActionTranslate;

  /// No description provided for @translationTitle.
  ///
  /// In en, this message translates to:
  /// **'Translate message'**
  String get translationTitle;

  /// No description provided for @translationFrom.
  ///
  /// In en, this message translates to:
  /// **'Translate from'**
  String get translationFrom;

  /// No description provided for @translationTo.
  ///
  /// In en, this message translates to:
  /// **'Translate to'**
  String get translationTo;

  /// No description provided for @translationDetectLanguage.
  ///
  /// In en, this message translates to:
  /// **'Detect language'**
  String get translationDetectLanguage;

  /// No description provided for @translationAction.
  ///
  /// In en, this message translates to:
  /// **'Translate'**
  String get translationAction;

  /// No description provided for @translationAiNotice.
  ///
  /// In en, this message translates to:
  /// **'This translation is AI generated and may contain mistakes.'**
  String get translationAiNotice;

  /// No description provided for @translationCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy translated text'**
  String get translationCopy;

  /// No description provided for @translationCopied.
  ///
  /// In en, this message translates to:
  /// **'Translation copied to clipboard'**
  String get translationCopied;

  /// No description provided for @translationCopyFailed.
  ///
  /// In en, this message translates to:
  /// **'Translation could not be copied.'**
  String get translationCopyFailed;

  /// No description provided for @translationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Message translation is not available on this server.'**
  String get translationUnavailable;

  /// No description provided for @translationInvalidInput.
  ///
  /// In en, this message translates to:
  /// **'This message or language selection cannot be translated.'**
  String get translationInvalidInput;

  /// No description provided for @translationInvalidResponse.
  ///
  /// In en, this message translates to:
  /// **'The server returned an invalid translation response.'**
  String get translationInvalidResponse;

  /// No description provided for @pollCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'Create poll'**
  String get pollCreateTitle;

  /// No description provided for @pollCreated.
  ///
  /// In en, this message translates to:
  /// **'Poll created'**
  String get pollCreated;

  /// No description provided for @pollCreateAction.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get pollCreateAction;

  /// No description provided for @pollVoteAction.
  ///
  /// In en, this message translates to:
  /// **'Vote'**
  String get pollVoteAction;

  /// No description provided for @pollQuestion.
  ///
  /// In en, this message translates to:
  /// **'Question'**
  String get pollQuestion;

  /// No description provided for @pollQuestionRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a question.'**
  String get pollQuestionRequired;

  /// No description provided for @pollOption.
  ///
  /// In en, this message translates to:
  /// **'Option {number}'**
  String pollOption(int number);

  /// No description provided for @pollOptionRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter an option.'**
  String get pollOptionRequired;

  /// No description provided for @pollAddOption.
  ///
  /// In en, this message translates to:
  /// **'Add option'**
  String get pollAddOption;

  /// No description provided for @pollRemoveOption.
  ///
  /// In en, this message translates to:
  /// **'Remove option'**
  String get pollRemoveOption;

  /// No description provided for @pollMultipleAnswers.
  ///
  /// In en, this message translates to:
  /// **'Allow multiple answers'**
  String get pollMultipleAnswers;

  /// No description provided for @pollHiddenResults.
  ///
  /// In en, this message translates to:
  /// **'Hide results until the poll ends'**
  String get pollHiddenResults;

  /// No description provided for @pollSelectOption.
  ///
  /// In en, this message translates to:
  /// **'Select at least one option.'**
  String get pollSelectOption;

  /// No description provided for @pollUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Polls are not available in this conversation.'**
  String get pollUnsupported;

  /// No description provided for @pollPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'You cannot create or vote in this poll.'**
  String get pollPermissionDenied;

  /// No description provided for @pollRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many poll requests. Try again later.'**
  String get pollRateLimited;

  /// No description provided for @pollAmbiguous.
  ///
  /// In en, this message translates to:
  /// **'The server may have accepted this action. Refresh the conversation before trying again.'**
  String get pollAmbiguous;

  /// No description provided for @pollFailed.
  ///
  /// In en, this message translates to:
  /// **'The poll action failed.'**
  String get pollFailed;

  /// No description provided for @pollSignInAgain.
  ///
  /// In en, this message translates to:
  /// **'Sign in to this account again.'**
  String get pollSignInAgain;

  /// No description provided for @pollMenuAction.
  ///
  /// In en, this message translates to:
  /// **'Poll'**
  String get pollMenuAction;

  /// No description provided for @pollEndAction.
  ///
  /// In en, this message translates to:
  /// **'End poll'**
  String get pollEndAction;

  /// No description provided for @pollEndConfirm.
  ///
  /// In en, this message translates to:
  /// **'End this poll? Participants will no longer be able to vote.'**
  String get pollEndConfirm;

  /// No description provided for @pollClosed.
  ///
  /// In en, this message translates to:
  /// **'Poll ended'**
  String get pollClosed;

  /// No description provided for @pollExportAction.
  ///
  /// In en, this message translates to:
  /// **'Export results'**
  String get pollExportAction;

  /// No description provided for @pollExportCsv.
  ///
  /// In en, this message translates to:
  /// **'Export CSV'**
  String get pollExportCsv;

  /// No description provided for @pollExportOds.
  ///
  /// In en, this message translates to:
  /// **'Export ODS'**
  String get pollExportOds;

  /// No description provided for @pollExportSaved.
  ///
  /// In en, this message translates to:
  /// **'Results saved'**
  String get pollExportSaved;

  /// No description provided for @pollExportFailed.
  ///
  /// In en, this message translates to:
  /// **'The results could not be saved.'**
  String get pollExportFailed;

  /// No description provided for @pollDraftsTitle.
  ///
  /// In en, this message translates to:
  /// **'Poll drafts'**
  String get pollDraftsTitle;

  /// No description provided for @pollSaveDraft.
  ///
  /// In en, this message translates to:
  /// **'Save draft'**
  String get pollSaveDraft;

  /// No description provided for @pollDraftSaved.
  ///
  /// In en, this message translates to:
  /// **'Draft saved'**
  String get pollDraftSaved;

  /// No description provided for @pollEditDraft.
  ///
  /// In en, this message translates to:
  /// **'Edit draft'**
  String get pollEditDraft;

  /// No description provided for @pollNewDraft.
  ///
  /// In en, this message translates to:
  /// **'New draft'**
  String get pollNewDraft;

  /// No description provided for @pollPublishDraft.
  ///
  /// In en, this message translates to:
  /// **'Publish as new poll'**
  String get pollPublishDraft;

  /// No description provided for @pollPublishDraftConfirm.
  ///
  /// In en, this message translates to:
  /// **'This creates a new poll. The draft remains available.'**
  String get pollPublishDraftConfirm;

  /// No description provided for @pollDeleteDraft.
  ///
  /// In en, this message translates to:
  /// **'Delete draft'**
  String get pollDeleteDraft;

  /// No description provided for @pollDeleteDraftConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this reusable draft?'**
  String get pollDeleteDraftConfirm;

  /// No description provided for @pollDraftsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No drafts in this conversation.'**
  String get pollDraftsEmpty;

  /// No description provided for @pollMaxVotes.
  ///
  /// In en, this message translates to:
  /// **'Maximum votes'**
  String get pollMaxVotes;

  /// No description provided for @pollUnlimitedVotes.
  ///
  /// In en, this message translates to:
  /// **'No limit'**
  String get pollUnlimitedVotes;

  /// No description provided for @pollTextTooLong.
  ///
  /// In en, this message translates to:
  /// **'The poll text is too long.'**
  String get pollTextTooLong;

  /// No description provided for @pollChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking poll support…'**
  String get pollChecking;

  /// No description provided for @pollLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading poll…'**
  String get pollLoading;

  /// No description provided for @pollReloadAction.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get pollReloadAction;

  /// No description provided for @pollOpenAction.
  ///
  /// In en, this message translates to:
  /// **'Open poll {name}'**
  String pollOpenAction(String name);

  /// Typing indicator for one participant.
  ///
  /// In en, this message translates to:
  /// **'{name} is typing…'**
  String typingOne(String name);

  /// Typing indicator for two participants.
  ///
  /// In en, this message translates to:
  /// **'{first} and {second} are typing…'**
  String typingTwo(String first, String second);

  /// Typing indicator for three participants.
  ///
  /// In en, this message translates to:
  /// **'{first}, {second} and {third} are typing…'**
  String typingThree(String first, String second, String third);

  /// Typing indicator for four participants.
  ///
  /// In en, this message translates to:
  /// **'{first}, {second}, {third} and 1 other are typing…'**
  String typingOneOther(String first, String second, String third);

  /// Typing indicator for five or more participants.
  ///
  /// In en, this message translates to:
  /// **'{first}, {second}, {third} and {count} others are typing…'**
  String typingOthers(String first, String second, String third, int count);

  /// No description provided for @certificateUnverifiedTitle.
  ///
  /// In en, this message translates to:
  /// **'Unverified server certificate'**
  String get certificateUnverifiedTitle;

  /// No description provided for @certificateUnverifiedBody.
  ///
  /// In en, this message translates to:
  /// **'{host} presented a certificate this device cannot verify. Continue only if the fingerprint below is the one your server shows.'**
  String certificateUnverifiedBody(String host);

  /// No description provided for @certificateFingerprintLabel.
  ///
  /// In en, this message translates to:
  /// **'SHA-256 fingerprint'**
  String get certificateFingerprintLabel;

  /// No description provided for @certificateTrustAction.
  ///
  /// In en, this message translates to:
  /// **'Trust and continue'**
  String get certificateTrustAction;

  /// No description provided for @certificateChangedTitle.
  ///
  /// In en, this message translates to:
  /// **'Server certificate changed'**
  String get certificateChangedTitle;

  /// No description provided for @certificateChangedBody.
  ///
  /// In en, this message translates to:
  /// **'{host} now presents a different certificate than the one this account trusts. If you replaced the certificate yourself, remove the account and add it again.'**
  String certificateChangedBody(String host);

  /// No description provided for @attachFromServer.
  ///
  /// In en, this message translates to:
  /// **'File from Nextcloud'**
  String get attachFromServer;

  /// No description provided for @remoteFilesTitle.
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get remoteFilesTitle;

  /// No description provided for @remoteFilesEmpty.
  ///
  /// In en, this message translates to:
  /// **'This folder is empty.'**
  String get remoteFilesEmpty;

  /// No description provided for @remoteFilesTruncated.
  ///
  /// In en, this message translates to:
  /// **'Showing the first {count} items of this folder.'**
  String remoteFilesTruncated(int count);

  /// No description provided for @remoteFilesLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'This folder could not be loaded.'**
  String get remoteFilesLoadFailed;

  /// No description provided for @remoteFilesSignInAgain.
  ///
  /// In en, this message translates to:
  /// **'This account must be signed in again.'**
  String get remoteFilesSignInAgain;

  /// No description provided for @remoteFilesShareTitle.
  ///
  /// In en, this message translates to:
  /// **'Share this file into the conversation?'**
  String get remoteFilesShareTitle;

  /// No description provided for @remoteFilesShareBody.
  ///
  /// In en, this message translates to:
  /// **'{name} stays on your server. Everyone in this conversation gets access to it until you remove the share in Files.'**
  String remoteFilesShareBody(String name);

  /// No description provided for @remoteFilesShareAction.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get remoteFilesShareAction;

  /// No description provided for @remoteFilesShared.
  ///
  /// In en, this message translates to:
  /// **'The file was shared into the conversation.'**
  String get remoteFilesShared;

  /// No description provided for @remoteFilesShareFailed.
  ///
  /// In en, this message translates to:
  /// **'The file could not be shared.'**
  String get remoteFilesShareFailed;

  /// No description provided for @remoteFilesShareForbidden.
  ///
  /// In en, this message translates to:
  /// **'This account may not share that file here.'**
  String get remoteFilesShareForbidden;

  /// No description provided for @openConversations.
  ///
  /// In en, this message translates to:
  /// **'Open conversations'**
  String get openConversations;

  /// No description provided for @openConversationsEmpty.
  ///
  /// In en, this message translates to:
  /// **'This server publishes no open conversations.'**
  String get openConversationsEmpty;

  /// No description provided for @openConversationsJoin.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get openConversationsJoin;

  /// No description provided for @federationInvitationsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 invitation to a conversation on another server} other{{count} invitations to conversations on other servers}}'**
  String federationInvitationsCount(int count);

  /// No description provided for @federationInvitationsShow.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get federationInvitationsShow;

  /// No description provided for @federationInvitationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Federated invitations'**
  String get federationInvitationsTitle;

  /// No description provided for @federationInvitationsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No pending invitations.'**
  String get federationInvitationsEmpty;

  /// No description provided for @federationInvitationFrom.
  ///
  /// In en, this message translates to:
  /// **'From {inviter} on {server}'**
  String federationInvitationFrom(String inviter, String server);

  /// No description provided for @federationInvitationAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get federationInvitationAccept;

  /// No description provided for @federationInvitationDecline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get federationInvitationDecline;

  /// No description provided for @federationInvitationAccepted.
  ///
  /// In en, this message translates to:
  /// **'Invitation accepted. The conversation is now in your list.'**
  String get federationInvitationAccepted;

  /// No description provided for @federationInvitationDeclined.
  ///
  /// In en, this message translates to:
  /// **'Invitation declined.'**
  String get federationInvitationDeclined;

  /// No description provided for @federationInvitationGone.
  ///
  /// In en, this message translates to:
  /// **'This invitation is no longer available.'**
  String get federationInvitationGone;

  /// No description provided for @federationInvitationFailed.
  ///
  /// In en, this message translates to:
  /// **'The invitation could not be processed. Try again later.'**
  String get federationInvitationFailed;

  /// No description provided for @openConversationsPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'This conversation has a password'**
  String get openConversationsPasswordTitle;

  /// No description provided for @openConversationsPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Conversation password'**
  String get openConversationsPasswordLabel;

  /// No description provided for @openConversationsJoined.
  ///
  /// In en, this message translates to:
  /// **'You joined the conversation.'**
  String get openConversationsJoined;

  /// No description provided for @newConversationErrorUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This conversation is no longer open.'**
  String get newConversationErrorUnavailable;

  /// No description provided for @newConversationErrorPasswordRejected.
  ///
  /// In en, this message translates to:
  /// **'The conversation password is wrong.'**
  String get newConversationErrorPasswordRejected;

  /// No description provided for @reminderInboxTitle.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get reminderInboxTitle;

  /// No description provided for @reminderInboxEmpty.
  ///
  /// In en, this message translates to:
  /// **'No reminders are pending.'**
  String get reminderInboxEmpty;

  /// No description provided for @reminderInboxUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Reminders could not be read.'**
  String get reminderInboxUnavailable;

  /// No description provided for @reminderInboxAccountsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Reminders could not be read for: {accounts}'**
  String reminderInboxAccountsUnavailable(String accounts);

  /// No description provided for @reminderInboxDue.
  ///
  /// In en, this message translates to:
  /// **'Due {time}'**
  String reminderInboxDue(String time);

  /// No description provided for @reminderInboxRemoveFailed.
  ///
  /// In en, this message translates to:
  /// **'The reminder could not be removed.'**
  String get reminderInboxRemoveFailed;

  /// No description provided for @settingsBotsSection.
  ///
  /// In en, this message translates to:
  /// **'Bots'**
  String get settingsBotsSection;

  /// No description provided for @settingsOpenBotAdmin.
  ///
  /// In en, this message translates to:
  /// **'Installed bots'**
  String get settingsOpenBotAdmin;

  /// No description provided for @settingsOpenBotAdminSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Health of every bot on this server'**
  String get settingsOpenBotAdminSubtitle;

  /// No description provided for @botAdminEmpty.
  ///
  /// In en, this message translates to:
  /// **'No bots are installed on this server.'**
  String get botAdminEmpty;

  /// No description provided for @botAdminNotAdministrator.
  ///
  /// In en, this message translates to:
  /// **'This account is not an administrator of this server.'**
  String get botAdminNotAdministrator;

  /// No description provided for @botAdminUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This server does not offer the bot list.'**
  String get botAdminUnsupported;

  /// No description provided for @botAdminUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The bot list could not be read.'**
  String get botAdminUnavailable;

  /// No description provided for @botAdminStateNoSetup.
  ///
  /// In en, this message translates to:
  /// **'Not set up in any conversation'**
  String get botAdminStateNoSetup;

  /// No description provided for @botAdminStateUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Unavailable, its app is not enabled'**
  String get botAdminStateUnavailable;

  /// No description provided for @botAdminWebhookHost.
  ///
  /// In en, this message translates to:
  /// **'Webhook host: {host}'**
  String botAdminWebhookHost(String host);

  /// No description provided for @botAdminWebhookHostUnknown.
  ///
  /// In en, this message translates to:
  /// **'The webhook address cannot be read'**
  String get botAdminWebhookHostUnknown;

  /// No description provided for @botAdminFailures.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 failure} other{{count} failures}}'**
  String botAdminFailures(int count);

  /// No description provided for @botAdminLastFailure.
  ///
  /// In en, this message translates to:
  /// **'Last failure {time}'**
  String botAdminLastFailure(String time);

  /// No description provided for @botAdminTruncated.
  ///
  /// In en, this message translates to:
  /// **'Only the first {count} bots are shown.'**
  String botAdminTruncated(int count);

  /// No description provided for @ownTalkSharedHeader.
  ///
  /// In en, this message translates to:
  /// **'Appearance for everyone'**
  String get ownTalkSharedHeader;

  /// No description provided for @ownTalkSharedIntro.
  ///
  /// In en, this message translates to:
  /// **'Applies to everyone in this conversation. A colour set only on this device takes precedence.'**
  String get ownTalkSharedIntro;

  /// No description provided for @ownTalkSharedReadOnly.
  ///
  /// In en, this message translates to:
  /// **'Only moderators can change the shared appearance.'**
  String get ownTalkSharedReadOnly;

  /// No description provided for @ownTalkSharedBackground.
  ///
  /// In en, this message translates to:
  /// **'Chat background'**
  String get ownTalkSharedBackground;

  /// No description provided for @ownTalkSharedOwnBubble.
  ///
  /// In en, this message translates to:
  /// **'Your message bubbles'**
  String get ownTalkSharedOwnBubble;

  /// No description provided for @ownTalkSharedOwnText.
  ///
  /// In en, this message translates to:
  /// **'Your message text'**
  String get ownTalkSharedOwnText;

  /// No description provided for @ownTalkSharedOtherBubble.
  ///
  /// In en, this message translates to:
  /// **'Bubbles of other people'**
  String get ownTalkSharedOtherBubble;

  /// No description provided for @ownTalkSharedOtherText.
  ///
  /// In en, this message translates to:
  /// **'Text of other people'**
  String get ownTalkSharedOtherText;

  /// No description provided for @ownTalkSharedQuickEmoji.
  ///
  /// In en, this message translates to:
  /// **'Quick emoji'**
  String get ownTalkSharedQuickEmoji;

  /// No description provided for @ownTalkSharedOwnGroup.
  ///
  /// In en, this message translates to:
  /// **'Your messages'**
  String get ownTalkSharedOwnGroup;

  /// No description provided for @ownTalkSharedOtherGroup.
  ///
  /// In en, this message translates to:
  /// **'Others’ messages'**
  String get ownTalkSharedOtherGroup;

  /// No description provided for @ownTalkSharedBubbleColor.
  ///
  /// In en, this message translates to:
  /// **'Bubble colour'**
  String get ownTalkSharedBubbleColor;

  /// No description provided for @ownTalkSharedTextColor.
  ///
  /// In en, this message translates to:
  /// **'Text colour'**
  String get ownTalkSharedTextColor;

  /// No description provided for @ownTalkSharedPreviewLabel.
  ///
  /// In en, this message translates to:
  /// **'Message preview'**
  String get ownTalkSharedPreviewLabel;

  /// No description provided for @ownTalkSharedPreviewOther.
  ///
  /// In en, this message translates to:
  /// **'Hi!'**
  String get ownTalkSharedPreviewOther;

  /// No description provided for @ownTalkSharedPreviewOwn.
  ///
  /// In en, this message translates to:
  /// **'Hi, how are you?'**
  String get ownTalkSharedPreviewOwn;

  /// No description provided for @ownTalkLocalGroup.
  ///
  /// In en, this message translates to:
  /// **'Only on this device'**
  String get ownTalkLocalGroup;

  /// No description provided for @ownTalkLocalGroupHint.
  ///
  /// In en, this message translates to:
  /// **'Takes precedence over the shared background.'**
  String get ownTalkLocalGroupHint;

  /// No description provided for @ownTalkSharedThemeDefault.
  ///
  /// In en, this message translates to:
  /// **'Follow the theme'**
  String get ownTalkSharedThemeDefault;

  /// No description provided for @ownTalkSharedColorLabel.
  ///
  /// In en, this message translates to:
  /// **'Colour (#RRGGBB)'**
  String get ownTalkSharedColorLabel;

  /// No description provided for @ownTalkEmojiCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current choice'**
  String get ownTalkEmojiCurrent;

  /// No description provided for @ownTalkEmojiReset.
  ///
  /// In en, this message translates to:
  /// **'Use theme default'**
  String get ownTalkEmojiReset;

  /// No description provided for @ownTalkSharedReadOnlyMembership.
  ///
  /// In en, this message translates to:
  /// **'This server cannot read Talk roles, so nobody can change the shared appearance of a group conversation.'**
  String get ownTalkSharedReadOnlyMembership;

  /// No description provided for @ownTalkSharedClearHint.
  ///
  /// In en, this message translates to:
  /// **'Leave empty to follow the theme.'**
  String get ownTalkSharedClearHint;

  /// No description provided for @ownTalkSharedInvalidValue.
  ///
  /// In en, this message translates to:
  /// **'That value is not accepted.'**
  String get ownTalkSharedInvalidValue;

  /// No description provided for @ownTalkSharedSaved.
  ///
  /// In en, this message translates to:
  /// **'Shared appearance saved.'**
  String get ownTalkSharedSaved;

  /// No description provided for @ownTalkAppearanceChangedNotice.
  ///
  /// In en, this message translates to:
  /// **'🎨 The conversation look has changed'**
  String get ownTalkAppearanceChangedNotice;

  /// No description provided for @ownTalkSharedSaveOffline.
  ///
  /// In en, this message translates to:
  /// **'Cannot save without a connection. Try again when you are online.'**
  String get ownTalkSharedSaveOffline;

  /// No description provided for @ownTalkSharedSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'The shared appearance could not be saved.'**
  String get ownTalkSharedSaveFailed;

  /// No description provided for @ownTalkLocalBackgroundAction.
  ///
  /// In en, this message translates to:
  /// **'Chat background, only on this device'**
  String get ownTalkLocalBackgroundAction;

  /// No description provided for @ownTalkConflictTitle.
  ///
  /// In en, this message translates to:
  /// **'Someone changed this meanwhile'**
  String get ownTalkConflictTitle;

  /// No description provided for @ownTalkConflictBody.
  ///
  /// In en, this message translates to:
  /// **'The conversation now uses these values for what you changed:'**
  String get ownTalkConflictBody;

  /// No description provided for @ownTalkConflictLine.
  ///
  /// In en, this message translates to:
  /// **'{field}: {value}'**
  String ownTalkConflictLine(String field, String value);

  /// No description provided for @ownTalkConflictKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep theirs'**
  String get ownTalkConflictKeep;

  /// No description provided for @ownTalkConflictApply.
  ///
  /// In en, this message translates to:
  /// **'Apply mine'**
  String get ownTalkConflictApply;

  /// No description provided for @ownTalkQuickEmojiSend.
  ///
  /// In en, this message translates to:
  /// **'Send emoji'**
  String get ownTalkQuickEmojiSend;

  /// No description provided for @ownTalkQuickEmojiSendNamed.
  ///
  /// In en, this message translates to:
  /// **'Send emoji {name}'**
  String ownTalkQuickEmojiSendNamed(String name);

  /// No description provided for @colorPaletteCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom…'**
  String get colorPaletteCustom;

  /// No description provided for @colorNameWhite.
  ///
  /// In en, this message translates to:
  /// **'White'**
  String get colorNameWhite;

  /// No description provided for @colorNameLemon.
  ///
  /// In en, this message translates to:
  /// **'Light yellow'**
  String get colorNameLemon;

  /// No description provided for @colorNameMint.
  ///
  /// In en, this message translates to:
  /// **'Mint'**
  String get colorNameMint;

  /// No description provided for @colorNameSky.
  ///
  /// In en, this message translates to:
  /// **'Light blue'**
  String get colorNameSky;

  /// No description provided for @colorNamePink.
  ///
  /// In en, this message translates to:
  /// **'Pink'**
  String get colorNamePink;

  /// No description provided for @colorNameBlue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get colorNameBlue;

  /// No description provided for @colorNameNavy.
  ///
  /// In en, this message translates to:
  /// **'Navy blue'**
  String get colorNameNavy;

  /// No description provided for @colorNameForest.
  ///
  /// In en, this message translates to:
  /// **'Forest green'**
  String get colorNameForest;

  /// No description provided for @colorNamePlum.
  ///
  /// In en, this message translates to:
  /// **'Plum'**
  String get colorNamePlum;

  /// No description provided for @colorNameBurgundy.
  ///
  /// In en, this message translates to:
  /// **'Burgundy'**
  String get colorNameBurgundy;

  /// No description provided for @colorNameGraphite.
  ///
  /// In en, this message translates to:
  /// **'Graphite'**
  String get colorNameGraphite;

  /// No description provided for @colorNameBlack.
  ///
  /// In en, this message translates to:
  /// **'Black'**
  String get colorNameBlack;

  /// No description provided for @colorNameLavender.
  ///
  /// In en, this message translates to:
  /// **'Lavender'**
  String get colorNameLavender;

  /// No description provided for @colorNamePeach.
  ///
  /// In en, this message translates to:
  /// **'Peach'**
  String get colorNamePeach;

  /// No description provided for @colorNameAqua.
  ///
  /// In en, this message translates to:
  /// **'Aqua'**
  String get colorNameAqua;

  /// No description provided for @colorNameSage.
  ///
  /// In en, this message translates to:
  /// **'Sage'**
  String get colorNameSage;

  /// No description provided for @colorNameSand.
  ///
  /// In en, this message translates to:
  /// **'Sand'**
  String get colorNameSand;

  /// No description provided for @colorNameLightGrey.
  ///
  /// In en, this message translates to:
  /// **'Light grey'**
  String get colorNameLightGrey;

  /// No description provided for @colorNamePeriwinkle.
  ///
  /// In en, this message translates to:
  /// **'Periwinkle'**
  String get colorNamePeriwinkle;

  /// No description provided for @colorNameTeal.
  ///
  /// In en, this message translates to:
  /// **'Teal'**
  String get colorNameTeal;

  /// No description provided for @colorNameGreen.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get colorNameGreen;

  /// No description provided for @colorNameOrange.
  ///
  /// In en, this message translates to:
  /// **'Orange'**
  String get colorNameOrange;

  /// No description provided for @colorNameRed.
  ///
  /// In en, this message translates to:
  /// **'Red'**
  String get colorNameRed;

  /// No description provided for @colorNamePurple.
  ///
  /// In en, this message translates to:
  /// **'Purple'**
  String get colorNamePurple;

  /// No description provided for @colorNameIndigo.
  ///
  /// In en, this message translates to:
  /// **'Indigo'**
  String get colorNameIndigo;

  /// No description provided for @colorNameCyan.
  ///
  /// In en, this message translates to:
  /// **'Cyan'**
  String get colorNameCyan;

  /// No description provided for @colorNameSteelBlue.
  ///
  /// In en, this message translates to:
  /// **'Steel blue'**
  String get colorNameSteelBlue;

  /// No description provided for @colorNameSlate.
  ///
  /// In en, this message translates to:
  /// **'Slate'**
  String get colorNameSlate;

  /// No description provided for @colorNameMoss.
  ///
  /// In en, this message translates to:
  /// **'Moss green'**
  String get colorNameMoss;

  /// No description provided for @colorNameOlive.
  ///
  /// In en, this message translates to:
  /// **'Olive'**
  String get colorNameOlive;

  /// No description provided for @colorNameRose.
  ///
  /// In en, this message translates to:
  /// **'Rose'**
  String get colorNameRose;

  /// No description provided for @colorNameMagenta.
  ///
  /// In en, this message translates to:
  /// **'Magenta'**
  String get colorNameMagenta;

  /// No description provided for @colorNameCoral.
  ///
  /// In en, this message translates to:
  /// **'Coral'**
  String get colorNameCoral;

  /// No description provided for @colorNameTerracotta.
  ///
  /// In en, this message translates to:
  /// **'Terracotta'**
  String get colorNameTerracotta;

  /// No description provided for @colorNameGold.
  ///
  /// In en, this message translates to:
  /// **'Gold'**
  String get colorNameGold;

  /// No description provided for @colorNameBrown.
  ///
  /// In en, this message translates to:
  /// **'Brown'**
  String get colorNameBrown;

  /// No description provided for @colorPickerHue.
  ///
  /// In en, this message translates to:
  /// **'Hue'**
  String get colorPickerHue;

  /// No description provided for @colorPickerShade.
  ///
  /// In en, this message translates to:
  /// **'Saturation and brightness'**
  String get colorPickerShade;

  /// No description provided for @colorPickerPreview.
  ///
  /// In en, this message translates to:
  /// **'Colour preview {hex}'**
  String colorPickerPreview(String hex);

  /// No description provided for @ownTalkSharedBackgroundAll.
  ///
  /// In en, this message translates to:
  /// **'Background for everyone'**
  String get ownTalkSharedBackgroundAll;

  /// No description provided for @ownTalkBackgroundTabColor.
  ///
  /// In en, this message translates to:
  /// **'Colour'**
  String get ownTalkBackgroundTabColor;

  /// No description provided for @ownTalkBackgroundTabPreset.
  ///
  /// In en, this message translates to:
  /// **'Wallpaper'**
  String get ownTalkBackgroundTabPreset;

  /// No description provided for @ownTalkBackgroundTabPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get ownTalkBackgroundTabPhoto;

  /// No description provided for @ownTalkPresetAurora.
  ///
  /// In en, this message translates to:
  /// **'Aurora'**
  String get ownTalkPresetAurora;

  /// No description provided for @ownTalkPresetSunset.
  ///
  /// In en, this message translates to:
  /// **'Sunset'**
  String get ownTalkPresetSunset;

  /// No description provided for @ownTalkPresetForest.
  ///
  /// In en, this message translates to:
  /// **'Forest'**
  String get ownTalkPresetForest;

  /// No description provided for @ownTalkPresetOcean.
  ///
  /// In en, this message translates to:
  /// **'Ocean'**
  String get ownTalkPresetOcean;

  /// No description provided for @ownTalkPresetDots.
  ///
  /// In en, this message translates to:
  /// **'Dots'**
  String get ownTalkPresetDots;

  /// No description provided for @ownTalkPresetGrid.
  ///
  /// In en, this message translates to:
  /// **'Grid'**
  String get ownTalkPresetGrid;

  /// No description provided for @ownTalkPresetLavender.
  ///
  /// In en, this message translates to:
  /// **'Lavender'**
  String get ownTalkPresetLavender;

  /// No description provided for @ownTalkPresetPeach.
  ///
  /// In en, this message translates to:
  /// **'Peach'**
  String get ownTalkPresetPeach;

  /// No description provided for @ownTalkPresetMint.
  ///
  /// In en, this message translates to:
  /// **'Mint'**
  String get ownTalkPresetMint;

  /// No description provided for @ownTalkPresetNebula.
  ///
  /// In en, this message translates to:
  /// **'Nebula'**
  String get ownTalkPresetNebula;

  /// No description provided for @ownTalkPresetBokeh.
  ///
  /// In en, this message translates to:
  /// **'Bokeh'**
  String get ownTalkPresetBokeh;

  /// No description provided for @ownTalkPresetWaves.
  ///
  /// In en, this message translates to:
  /// **'Waves'**
  String get ownTalkPresetWaves;

  /// No description provided for @ownTalkPresetDunes.
  ///
  /// In en, this message translates to:
  /// **'Dunes'**
  String get ownTalkPresetDunes;

  /// No description provided for @ownTalkPresetTopo.
  ///
  /// In en, this message translates to:
  /// **'Contours'**
  String get ownTalkPresetTopo;

  /// No description provided for @ownTalkPresetStars.
  ///
  /// In en, this message translates to:
  /// **'Stars'**
  String get ownTalkPresetStars;

  /// No description provided for @ownTalkPresetConfetti.
  ///
  /// In en, this message translates to:
  /// **'Confetti'**
  String get ownTalkPresetConfetti;

  /// No description provided for @ownTalkBackgroundPhotoSet.
  ///
  /// In en, this message translates to:
  /// **'Your photo'**
  String get ownTalkBackgroundPhotoSet;

  /// No description provided for @ownTalkBackgroundPhotoPick.
  ///
  /// In en, this message translates to:
  /// **'Choose a photo'**
  String get ownTalkBackgroundPhotoPick;

  /// No description provided for @ownTalkBackgroundPhotoChange.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get ownTalkBackgroundPhotoChange;

  /// No description provided for @ownTalkBackgroundPhotoRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get ownTalkBackgroundPhotoRemove;

  /// No description provided for @ownTalkBackgroundPhotoHint.
  ///
  /// In en, this message translates to:
  /// **'JPEG, PNG or WebP, up to {size} MB. The server scales it down.'**
  String ownTalkBackgroundPhotoHint(String size);

  /// No description provided for @ownTalkBackgroundPhotoPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview of the background photo'**
  String get ownTalkBackgroundPhotoPreview;

  /// No description provided for @ownTalkBackgroundUploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading the photo…'**
  String get ownTalkBackgroundUploading;

  /// No description provided for @ownTalkPhotoRejectedType.
  ///
  /// In en, this message translates to:
  /// **'The server accepts only JPEG, PNG or WebP photos.'**
  String get ownTalkPhotoRejectedType;

  /// No description provided for @ownTalkPhotoRejectedImage.
  ///
  /// In en, this message translates to:
  /// **'That file could not be read as an image.'**
  String get ownTalkPhotoRejectedImage;

  /// No description provided for @ownTalkPhotoTooLargeServer.
  ///
  /// In en, this message translates to:
  /// **'The server rejected the photo as too large.'**
  String get ownTalkPhotoTooLargeServer;

  /// No description provided for @ownTalkPhotoQuota.
  ///
  /// In en, this message translates to:
  /// **'The background storage on this server is full.'**
  String get ownTalkPhotoQuota;

  /// No description provided for @ownTalkPhotoRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many uploads. Try again later.'**
  String get ownTalkPhotoRateLimited;

  /// No description provided for @ownTalkPhotoUnreadable.
  ///
  /// In en, this message translates to:
  /// **'The photo could not be read.'**
  String get ownTalkPhotoUnreadable;

  /// No description provided for @ownTalkPhotoTooLargeLocal.
  ///
  /// In en, this message translates to:
  /// **'The photo could not be reduced below {size} MB.'**
  String ownTalkPhotoTooLargeLocal(String size);

  /// No description provided for @ownTalkBackgroundSheetBarrier.
  ///
  /// In en, this message translates to:
  /// **'Close the background picker'**
  String get ownTalkBackgroundSheetBarrier;

  /// No description provided for @giphySaveFavorite.
  ///
  /// In en, this message translates to:
  /// **'Save GIF to favorites'**
  String get giphySaveFavorite;

  /// No description provided for @giphyRemoveFavorite.
  ///
  /// In en, this message translates to:
  /// **'Remove GIF from favorites'**
  String get giphyRemoveFavorite;

  /// No description provided for @giphyFavoritesError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t update favorite GIFs.'**
  String get giphyFavoritesError;

  /// No description provided for @conversationFilterDrafts.
  ///
  /// In en, this message translates to:
  /// **'Drafts'**
  String get conversationFilterDrafts;

  /// No description provided for @replyTemplates.
  ///
  /// In en, this message translates to:
  /// **'Reply templates'**
  String get replyTemplates;

  /// No description provided for @newReplyTemplate.
  ///
  /// In en, this message translates to:
  /// **'New template'**
  String get newReplyTemplate;

  /// No description provided for @replyTemplateName.
  ///
  /// In en, this message translates to:
  /// **'Template name'**
  String get replyTemplateName;

  /// No description provided for @replyTemplateText.
  ///
  /// In en, this message translates to:
  /// **'Reply text'**
  String get replyTemplateText;

  /// No description provided for @replyTemplatesEmpty.
  ///
  /// In en, this message translates to:
  /// **'You have no reply templates yet.'**
  String get replyTemplatesEmpty;

  /// No description provided for @personalCollectionError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the changes.'**
  String get personalCollectionError;

  /// No description provided for @messageCollections.
  ///
  /// In en, this message translates to:
  /// **'My collections'**
  String get messageCollections;

  /// No description provided for @saveToCollection.
  ///
  /// In en, this message translates to:
  /// **'Save to collection'**
  String get saveToCollection;

  /// No description provided for @newMessageCollection.
  ///
  /// In en, this message translates to:
  /// **'New collection'**
  String get newMessageCollection;

  /// No description provided for @messageCollectionName.
  ///
  /// In en, this message translates to:
  /// **'Collection name'**
  String get messageCollectionName;

  /// No description provided for @messageCollectionsEmpty.
  ///
  /// In en, this message translates to:
  /// **'You have no collections yet.'**
  String get messageCollectionsEmpty;

  /// No description provided for @messageCollectionEmpty.
  ///
  /// In en, this message translates to:
  /// **'This collection has no messages yet.'**
  String get messageCollectionEmpty;

  /// No description provided for @personalCollectionLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load saved items.'**
  String get personalCollectionLoadError;

  /// No description provided for @conversationFilterUndelivered.
  ///
  /// In en, this message translates to:
  /// **'Undelivered'**
  String get conversationFilterUndelivered;

  /// No description provided for @undeliveredOpenConversation.
  ///
  /// In en, this message translates to:
  /// **'Open conversation'**
  String get undeliveredOpenConversation;

  /// No description provided for @sharedChecklist.
  ///
  /// In en, this message translates to:
  /// **'Shared checklist'**
  String get sharedChecklist;

  /// No description provided for @sharedChecklistTitle.
  ///
  /// In en, this message translates to:
  /// **'List name'**
  String get sharedChecklistTitle;

  /// No description provided for @sharedChecklistItems.
  ///
  /// In en, this message translates to:
  /// **'Items, one per line'**
  String get sharedChecklistItems;

  /// No description provided for @sharedChecklistInsert.
  ///
  /// In en, this message translates to:
  /// **'Insert into message'**
  String get sharedChecklistInsert;

  /// No description provided for @unansweredReminder.
  ///
  /// In en, this message translates to:
  /// **'Remind me if nobody replies'**
  String get unansweredReminder;

  /// No description provided for @roomToolFailure.
  ///
  /// In en, this message translates to:
  /// **'Could not update this item. Try again.'**
  String get roomToolFailure;

  /// No description provided for @roomToolLoadFailure.
  ///
  /// In en, this message translates to:
  /// **'Could not load the current status.'**
  String get roomToolLoadFailure;

  /// No description provided for @giphyMyGifs.
  ///
  /// In en, this message translates to:
  /// **'My GIFs'**
  String get giphyMyGifs;

  /// No description provided for @giphyMyGifsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Use the star on a result to save it here.'**
  String get giphyMyGifsEmpty;

  /// No description provided for @giphySearchMyGifs.
  ///
  /// In en, this message translates to:
  /// **'Search my GIFs'**
  String get giphySearchMyGifs;

  /// No description provided for @giphySendResult.
  ///
  /// In en, this message translates to:
  /// **'Send GIF: {title}'**
  String giphySendResult(String title);

  /// No description provided for @sharedItemsOpenSourceMessage.
  ///
  /// In en, this message translates to:
  /// **'Open original message'**
  String get sharedItemsOpenSourceMessage;

  /// No description provided for @searchMessagesSender.
  ///
  /// In en, this message translates to:
  /// **'Sender'**
  String get searchMessagesSender;

  /// No description provided for @searchMessagesPeriod.
  ///
  /// In en, this message translates to:
  /// **'Date range'**
  String get searchMessagesPeriod;

  /// No description provided for @searchMessagesFindPerson.
  ///
  /// In en, this message translates to:
  /// **'Find a person'**
  String get searchMessagesFindPerson;

  /// No description provided for @searchMessagesLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more results'**
  String get searchMessagesLoadMore;

  /// No description provided for @searchMessagesLoadMoreError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load more results.'**
  String get searchMessagesLoadMoreError;

  /// No description provided for @searchMessagesPreviousMatch.
  ///
  /// In en, this message translates to:
  /// **'Previous match'**
  String get searchMessagesPreviousMatch;

  /// No description provided for @searchMessagesNextMatch.
  ///
  /// In en, this message translates to:
  /// **'Next match'**
  String get searchMessagesNextMatch;

  /// No description provided for @unansweredReminderAlreadyAnswered.
  ///
  /// In en, this message translates to:
  /// **'A reply has already arrived.'**
  String get unansweredReminderAlreadyAnswered;

  /// No description provided for @photoPinsHide.
  ///
  /// In en, this message translates to:
  /// **'Hide pins'**
  String get photoPinsHide;

  /// No description provided for @photoPinsShow.
  ///
  /// In en, this message translates to:
  /// **'Show pins'**
  String get photoPinsShow;

  /// No description provided for @photoNotesUnread.
  ///
  /// In en, this message translates to:
  /// **'Unread note'**
  String get photoNotesUnread;

  /// No description provided for @photoPinsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 pin} other{{count} pins}}'**
  String photoPinsCount(int count);

  /// No description provided for @photoPinRepliesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{no replies} =1{1 reply} other{{count} replies}}'**
  String photoPinRepliesCount(int count);

  /// No description provided for @photoPinTold.
  ///
  /// In en, this message translates to:
  /// **'{name} added pin {number} to the photo: {text}'**
  String photoPinTold(String name, int number, String text);

  /// No description provided for @photoReplyTold.
  ///
  /// In en, this message translates to:
  /// **'{name} replied to pin {number}: {text}'**
  String photoReplyTold(String name, int number, String text);

  /// No description provided for @photoNotesTold.
  ///
  /// In en, this message translates to:
  /// **'{name} added {count} notes to the photo'**
  String photoNotesTold(String name, int count);

  /// No description provided for @photoNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes on photo'**
  String get photoNotes;

  /// No description provided for @photoAddPin.
  ///
  /// In en, this message translates to:
  /// **'Add pin'**
  String get photoAddPin;

  /// No description provided for @photoPickPoint.
  ///
  /// In en, this message translates to:
  /// **'Tap a spot on the photo'**
  String get photoPickPoint;

  /// No description provided for @photoMovePin.
  ///
  /// In en, this message translates to:
  /// **'Tap another spot to move the pin'**
  String get photoMovePin;

  /// No description provided for @photoDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get photoDraft;

  /// No description provided for @photoDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard unsent notes?'**
  String get photoDiscardTitle;

  /// No description provided for @photoDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get photoDiscard;

  /// No description provided for @photoSyncFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t update notes. Retrying…'**
  String get photoSyncFailed;

  /// No description provided for @photoSendFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t confirm delivery. Try sending again.'**
  String get photoSendFailed;

  /// No description provided for @photoBackToPins.
  ///
  /// In en, this message translates to:
  /// **'All pins'**
  String get photoBackToPins;

  /// No description provided for @photoNoteText.
  ///
  /// In en, this message translates to:
  /// **'What do you want to point out?'**
  String get photoNoteText;

  /// No description provided for @photoReplyText.
  ///
  /// In en, this message translates to:
  /// **'Reply to this pin'**
  String get photoReplyText;

  /// No description provided for @photoNoPins.
  ///
  /// In en, this message translates to:
  /// **'No pins yet'**
  String get photoNoPins;

  /// No description provided for @photoChoosePin.
  ///
  /// In en, this message translates to:
  /// **'Choose a pin to see its replies'**
  String get photoChoosePin;

  /// No description provided for @photoChanged.
  ///
  /// In en, this message translates to:
  /// **'The photo changed. Open the current version to see its pins.'**
  String get photoChanged;

  /// No description provided for @photoNoAccess.
  ///
  /// In en, this message translates to:
  /// **'This photo is no longer available.'**
  String get photoNoAccess;

  /// No description provided for @photoLoadAgain.
  ///
  /// In en, this message translates to:
  /// **'Reload photo'**
  String get photoLoadAgain;

  /// No description provided for @photoPin.
  ///
  /// In en, this message translates to:
  /// **'Pin'**
  String get photoPin;

  /// No description provided for @draftHandoffTitle.
  ///
  /// In en, this message translates to:
  /// **'Drafts across devices'**
  String get draftHandoffTitle;

  /// No description provided for @draftHandoffEnable.
  ///
  /// In en, this message translates to:
  /// **'Share my drafts for this account'**
  String get draftHandoffEnable;

  /// No description provided for @draftHandoffPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Your server stores the text and the ID of the quoted message.'**
  String get draftHandoffPrivacy;

  /// No description provided for @draftHandoffEmpty.
  ///
  /// In en, this message translates to:
  /// **'No drafts for this conversation yet.'**
  String get draftHandoffEmpty;

  /// No description provided for @draftHandoffVariants.
  ///
  /// In en, this message translates to:
  /// **'Choose a draft version'**
  String get draftHandoffVariants;

  /// No description provided for @draftHandoffUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Could not load drafts from other devices.'**
  String get draftHandoffUnavailable;

  /// No description provided for @draftHandoffMissingQuote.
  ///
  /// In en, this message translates to:
  /// **'The quoted message is no longer available. Remove the quote or choose another message.'**
  String get draftHandoffMissingQuote;

  /// No description provided for @draftHandoffThisDevice.
  ///
  /// In en, this message translates to:
  /// **'On this device'**
  String get draftHandoffThisDevice;

  /// No description provided for @photoNotesFull.
  ///
  /// In en, this message translates to:
  /// **'This photo or conversation has reached its notes limit.'**
  String get photoNotesFull;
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
      <String>['cs', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'cs':
      return AppLocalizationsCs();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
