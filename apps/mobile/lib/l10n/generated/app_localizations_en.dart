// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get dateHeaderToday => 'Today';

  @override
  String get dateHeaderYesterday => 'Yesterday';

  @override
  String get appTitle => 'OwnTalk';

  @override
  String get onboardingTitle => 'Your conversations, one app';

  @override
  String get onboardingBody =>
      'Connect any supported Nextcloud server. Accounts, their stored data and background work stay strictly separated.';

  @override
  String get multiServerTitle => 'Built for multiple servers';

  @override
  String get multiServerBody =>
      'Add personal and work accounts without rebuilding the app or sharing their data.';

  @override
  String get secureTitle => 'Credentials stay on this device';

  @override
  String get secureBody =>
      'App passwords are stored in the system Keychain or Keystore, never in the conversation database.';

  @override
  String get addServerTitle => 'Add a Nextcloud server';

  @override
  String get reauthenticateAccountTitle => 'Sign in to this account again';

  @override
  String get serverAddressLabel => 'Server address';

  @override
  String get serverAddressHint => 'cloud.example.com';

  @override
  String get connect => 'Continue';

  @override
  String get reauthenticateAccountAction => 'Sign in again';

  @override
  String get checkingServer => 'Checking the server…';

  @override
  String get openingLogin => 'Opening secure sign-in…';

  @override
  String get waitingForLogin => 'Finish signing in in your browser';

  @override
  String get waitingForLoginBody =>
      'This screen will continue automatically after Nextcloud approves the app.';

  @override
  String get cancel => 'Cancel';

  @override
  String get incomingShareTitle => 'Share to a conversation';

  @override
  String get incomingShareAccount => 'Account';

  @override
  String get incomingShareConversation => 'Conversation';

  @override
  String get incomingShareNoFileTargets =>
      'None of your accounts takes file attachments. Their servers have them turned off; text can still be shared.';

  @override
  String get incomingShareSearch => 'Search conversations';

  @override
  String get incomingShareNoMatches => 'No conversation matches that.';

  @override
  String get incomingShareFile => 'Sharing a file';

  @override
  String get incomingShareText => 'Sharing text';

  @override
  String get incomingShareSend => 'Send';

  @override
  String get incomingShareNoTargets =>
      'No writable conversations are available.';

  @override
  String get incomingShareSendFailed =>
      'The item could not be queued. Check the account and try again.';

  @override
  String get incomingShareCleanupFailed =>
      'The shared item was sent, but its temporary copy could not be removed.';

  @override
  String get retry => 'Try again';

  @override
  String get invalidServer => 'Enter a valid HTTPS Nextcloud address.';

  @override
  String get serverUnavailable =>
      'The server could not be reached. Check the address and your connection.';

  @override
  String get serverMaintenance =>
      'This server is currently in maintenance mode.';

  @override
  String get serverNotInstalled =>
      'Nextcloud is not installed on this server yet.';

  @override
  String get serverUpgrade =>
      'The server must finish its database upgrade first.';

  @override
  String get invalidResponse =>
      'The server returned a response this app cannot safely use.';

  @override
  String get browserUnavailable => 'The sign-in page could not be opened.';

  @override
  String get loginTimedOut => 'The sign-in request expired. Start it again.';

  @override
  String get talkUnavailable =>
      'Nextcloud Talk is not available for this account.';

  @override
  String get reauthenticateAccountMismatch =>
      'Sign in with the same account. The stored account was not changed.';

  @override
  String get localPersistenceFailed =>
      'The account could not be stored securely on this device.';

  @override
  String get pendingSignInCleanup =>
      'Earlier sign-ins and removed accounts are still being cleaned up on this device. Try again later.';

  @override
  String get scanLoginCode => 'Scan a login code';

  @override
  String get scanLoginCodeHint =>
      'Point the camera at the QR code your server shows under Settings, Security, Create new app password.';

  @override
  String get scanLoginCodeCameraDenied =>
      'Camera access is turned off. Allow it in system settings to scan a login code.';

  @override
  String get scanLoginCodeCameraUnavailable =>
      'This device has no camera that can read a login code.';

  @override
  String get scanLoginCodeUnreadable => 'This is not a Nextcloud login code.';

  @override
  String get scannedLoginRejected =>
      'The scanned login code could not be used. Create a new one on the server.';

  @override
  String get unexpectedError =>
      'Something went wrong. No account data was changed.';

  @override
  String get accounts => 'Accounts';

  @override
  String get hideConversationList => 'Hide the conversation list';

  @override
  String get showConversationList => 'Show the conversation list';

  @override
  String get conversations => 'Conversations';

  @override
  String get addAccount => 'Add account';

  @override
  String get switchAccount => 'Switch account';

  @override
  String get refresh => 'Refresh';

  @override
  String get syncing => 'Syncing…';

  @override
  String get cached => 'Showing saved conversations';

  @override
  String get noConversations => 'No conversations yet';

  @override
  String get noConversationsBody =>
      'When a conversation appears on this Nextcloud account, it will be shown here.';

  @override
  String get selectConversation => 'Select a conversation';

  @override
  String get selectConversationBody =>
      'Choose a conversation to see its account-scoped details.';

  @override
  String get conversationDetails => 'Conversation details';

  @override
  String get server => 'Server';

  @override
  String get signedInAs => 'Signed in as';

  @override
  String unreadMessages(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unread messages',
      one: '1 unread message',
      zero: 'No unread messages',
    );
    return '$_temp0';
  }

  @override
  String get lastMessageUnavailable => 'New activity';

  @override
  String get syncCredentialMissing => 'This account must be signed in again.';

  @override
  String get syncTalkUnavailable =>
      'Talk is no longer available on this server.';

  @override
  String get syncUnsupported =>
      'This server does not expose a supported conversation API.';

  @override
  String get syncRateLimited =>
      'The server asked the app to wait a moment. Syncing resumes on its own.';

  @override
  String get syncUnavailable => 'Conversation sync is temporarily unavailable.';

  @override
  String get syncUpgradeRequired =>
      'The server must be upgraded before conversations can sync.';

  @override
  String get syncInvalidResponse =>
      'Saved conversations are kept, but the latest server response was rejected.';

  @override
  String get syncNetwork => 'Offline. Saved conversations remain available.';

  @override
  String get close => 'Close';

  @override
  String get chatEmpty => 'No messages yet';

  @override
  String get chatEmptyBody => 'Messages in this conversation will appear here.';

  @override
  String get messageHint => 'Write a message';

  @override
  String get sendMessage => 'Send message';

  @override
  String get emojiAndGifs => 'Emoji, GIFs and stickers';

  @override
  String get stickerMessageLabel => 'Sticker';

  @override
  String get stickerUseInMessage => 'Use in message';

  @override
  String get stickerCutoutStep => 'Cutout';

  @override
  String get stickerRemoveBackground => 'Remove background';

  @override
  String get stickerFindingSubject => 'Finding the subject…';

  @override
  String get stickerManualCutoutHint =>
      'Tap the object or use a brush to cut it out.';

  @override
  String get stickerContinueToEffects => 'Continue to effects';

  @override
  String get stickerAddOwn => 'Add a sticker';

  @override
  String get stickerImportFile => 'Import a finished sticker';

  @override
  String get stickerImportHint => 'PNG, APNG, WebP or GIF';

  @override
  String get stickerImportError => 'Choose a PNG, WebP or GIF up to 24 MB.';

  @override
  String get stickerEditorTitle => 'Create sticker';

  @override
  String get stickerSelectObject => 'Select object';

  @override
  String get stickerAddMask => 'Brush in';

  @override
  String get stickerRemoveMask => 'Brush out';

  @override
  String get stickerMotionLive => 'Live';

  @override
  String get stickerMotionStill => 'Still photo';

  @override
  String get stickerMotionUnavailable =>
      'Motion is unavailable for this photo. You can still use the photo.';

  @override
  String get stickerPickerDragHint =>
      'Tap to add to your message. Drag onto a bubble to position the sticker.';

  @override
  String get stickerMouseWheelHint =>
      'While dragging, scroll to resize. Hold Shift and scroll to rotate.';

  @override
  String get stickerSeparateReplyHint =>
      'This server cannot attach stickers to messages.';

  @override
  String get stickerSendAsReply => 'Send as a separate reply';

  @override
  String get stickerSyncFailed => 'Could not sync your stickers';

  @override
  String get stickerEffectTitle => 'Effect';

  @override
  String get stickerEffectOriginal => 'Original';

  @override
  String get stickerEffectComic => 'Comic';

  @override
  String get stickerEffectPuffy => 'Puffy';

  @override
  String get stickerEffectShiny => 'Shiny';

  @override
  String get stickerDetails => 'Sticker details';

  @override
  String get stickerHideOnDevice => 'Hide on this device';

  @override
  String get stickerShowHidden => 'Show hidden stickers';

  @override
  String get stickerDetailsUnavailable => 'Sender details unavailable';

  @override
  String get stickerLayerGone =>
      'This sticker has been removed from the message.';

  @override
  String get stickerRemoveFromMessage => 'Remove sticker from message';

  @override
  String get stickerMyPack => 'My stickers';

  @override
  String get stickerComposePreview => 'Selected sticker';

  @override
  String get stickerCaptionUnsupported =>
      'Your text will stay in the composer. This server sends stickers without a caption.';

  @override
  String get stickerOutline => 'White outline';

  @override
  String get stickerCaption => 'Caption';

  @override
  String get stickerSelectHint =>
      'Tap an object or drag a box around it. Use the brushes to adjust the selection.';

  @override
  String get stickerImageError => 'This image could not be opened.';

  @override
  String get stickerUseSelection => 'Use sticker';

  @override
  String get stickerUndo => 'Undo';

  @override
  String get stickerEditorPreview => 'Preview sticker';

  @override
  String get stickerRemoveFailed =>
      'Could not remove the sticker from the message.';

  @override
  String get stickerDragOnlyHint => 'Drag a sticker onto a message.';

  @override
  String get stickerRemovePlacement => 'Remove from message';

  @override
  String get stickerTab => 'Stickers';

  @override
  String get stickerCreateFromGallery => 'Create from photo';

  @override
  String get stickerMakeVariant => 'Make a copy to edit';

  @override
  String get stickerRemoveConfirm =>
      'Remove this sticker from your collection?';

  @override
  String get stickerLibraryEmpty => 'Your stickers will appear here.';

  @override
  String get stickerLibraryFailed => 'Could not open your stickers.';

  @override
  String get stickerLibraryFull =>
      'Your sticker collection is full. Remove a sticker to make room.';

  @override
  String stickerItemLabel(int number) {
    return 'Sticker $number';
  }

  @override
  String get stickerSave => 'Save to my stickers';

  @override
  String get stickerSaved => 'Saved to your stickers';

  @override
  String get stickerPlace => 'Place a sticker';

  @override
  String get stickerPlaceConfirm => 'Place on message';

  @override
  String get stickerSize => 'Size';

  @override
  String get stickerAngle => 'Rotation';

  @override
  String get stickerPlaceHint =>
      'Drag to move. Pinch with two fingers or drag the round handle to rotate and resize.';

  @override
  String get stickerPlacementFailed => 'Could not place the sticker.';

  @override
  String get stickerSendFailed => 'Could not send sticker';

  @override
  String get stickerShowAgain => 'Show stickers again';

  @override
  String get stickerEditPlacement => 'Adjust sticker placement';

  @override
  String get stickerReveal => 'Read the message under the sticker';

  @override
  String get gifTab => 'GIFs';

  @override
  String get clipboardImageOfferTitle => 'Paste image from clipboard';

  @override
  String get clipboardImageLabel => 'Image from clipboard';

  @override
  String get clipboardAddToMessage => 'Add to message';

  @override
  String get clipboardImageOfferAttach => 'Add the image to the message';

  @override
  String get clipboardImageOfferDismiss => 'Dismiss the clipboard image';

  @override
  String get clipboardImageOfferSend => 'Send the image';

  @override
  String get pastedTextAttachFailed =>
      'The long text could not be attached as a file.';

  @override
  String get formatMenuTooltip => 'Text formatting';

  @override
  String get formatBold => 'Bold';

  @override
  String get formatItalic => 'Italic';

  @override
  String get formatStrikethrough => 'Strikethrough';

  @override
  String get formatInlineCode => 'Inline code';

  @override
  String get formatCodeBlock => 'Code block';

  @override
  String get emojiPickerTitle => 'Emoji';

  @override
  String get emojiPickerCloseTooltip => 'Close emoji picker';

  @override
  String get emojiManageFavorites => 'Manage favourites';

  @override
  String get emojiFinishManagingFavorites => 'Finish managing favourites';

  @override
  String get emojiFavoriteModeHint => 'Tap emoji to add or remove favourites';

  @override
  String get emojiAddFavoriteLabel => 'Add to favourites';

  @override
  String get emojiRemoveFavoriteLabel => 'Remove from favourites';

  @override
  String get emojiSearchHint => 'Search emoji';

  @override
  String get emojiNoResults => 'No emoji found';

  @override
  String get emojiNoRecents => 'No recently used emoji';

  @override
  String get emojiNoFavorites => 'No favourite emoji';

  @override
  String get emojiComposerCategories => 'Emoji categories';

  @override
  String get emojiComposerDone => 'Done';

  @override
  String get emojiComposerFavoriteError => 'Could not save favourites.';

  @override
  String get emojiComposerSearchFavorites => 'Search favourites';

  @override
  String get emojiCategoryFavorites => 'Favourites';

  @override
  String get emojiCategoryRecent => 'Recent';

  @override
  String get emojiCategorySmileys => 'Smileys';

  @override
  String get emojiCategoryPeople => 'People';

  @override
  String get emojiCategoryAnimals => 'Animals';

  @override
  String get emojiCategoryFood => 'Food';

  @override
  String get emojiCategoryActivities => 'Activities';

  @override
  String get emojiCategoryTravel => 'Travel';

  @override
  String get emojiCategoryObjects => 'Objects';

  @override
  String get emojiCategorySymbols => 'Symbols';

  @override
  String get emojiCategoryFlags => 'Flags';

  @override
  String get mentionSuggestionsEmpty => 'No matches';

  @override
  String get mentionSuggestionsError => 'Couldn\'t load suggestions';

  @override
  String get giphyChecking => 'Checking GIF availability…';

  @override
  String get giphyRetry => 'Try GIF integration again';

  @override
  String get giphyUnavailable => 'GIFs are not available on this server.';

  @override
  String get giphySearchHint => 'Search GIFs';

  @override
  String get giphyNoResults => 'No GIFs found';

  @override
  String get giphyLoadMore => 'Load more';

  @override
  String get giphyPoweredBy => 'Powered by GIPHY';

  @override
  String get messageTooLong => 'The message is too long.';

  @override
  String get loadOlderMessages => 'Load older messages';

  @override
  String get loadingOlderMessages => 'Loading older messages…';

  @override
  String get jumpToNewestMessages => 'Jump to newest messages';

  @override
  String get silentSendOff => 'Send without notification';

  @override
  String get silentSendOn => 'Sending without notification';

  @override
  String get chatHistoryGapNotice => 'Some messages are missing here';

  @override
  String get readOnlyConversation => 'This conversation is read-only.';

  @override
  String get noChatPermissionConversation =>
      'You do not have permission to post in this conversation.';

  @override
  String get lobbyConversation =>
      'The conversation has not started yet. You can post once a moderator opens it.';

  @override
  String get deletedMessage => 'Message deleted';

  @override
  String get outboxQueued => 'Waiting to send';

  @override
  String get outboxSending => 'Sending…';

  @override
  String get outboxRetryable => 'Waiting for a connection';

  @override
  String get inboxMessages => 'Messages';

  @override
  String get composerTools => 'Message tools';

  @override
  String get inboxAll => 'All';

  @override
  String get inboxNoActiveCalls => 'No active calls';

  @override
  String get inboxThreadRooms => 'Choose a conversation to view its threads';

  @override
  String get replyInThread => 'Reply in thread';

  @override
  String get outboxAwaitingConfirmation => 'Awaiting confirmation';

  @override
  String get outboxConfirmationMissing => 'No confirmation received';

  @override
  String get outboxSkip => 'Skip message';

  @override
  String get outboxSkipDescription =>
      'This message will disappear from the queue so later messages can send. If the server confirms it later, it will appear in the conversation.';

  @override
  String get outboxSkipFailed => 'Couldn\'t skip the message.';

  @override
  String get outboxFailed => 'Message could not be sent';

  @override
  String get messageSent => 'Sent';

  @override
  String get messageRead => 'Read';

  @override
  String get retrySend => 'Retry sending';

  @override
  String get resendMessage => 'Resend message';

  @override
  String get duplicateRiskTitle => 'Send this message again?';

  @override
  String get duplicateRiskBody =>
      'The first attempt may have reached the server. Sending again can create a duplicate message.';

  @override
  String get confirmResend => 'Send again';

  @override
  String get chatUnsupported =>
      'This server does not expose a supported chat API.';

  @override
  String get chatUnavailable =>
      'Chat is temporarily unavailable. Saved messages remain visible.';

  @override
  String get chatInvalidResponse =>
      'Saved messages are kept, but the latest chat response was rejected.';

  @override
  String get thread => 'Thread';

  @override
  String threadReplies(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count replies',
      one: '1 reply',
    );
    return '$_temp0';
  }

  @override
  String get threadNoReplies => 'No replies yet';

  @override
  String get openThread => 'Open thread';

  @override
  String get threadManagementTitle => 'Threads';

  @override
  String get threadManagementOpenTooltip => 'Manage threads';

  @override
  String get threadManagementRecentTab => 'Recent';

  @override
  String get threadManagementSubscribedTab => 'Subscribed';

  @override
  String get threadManagementRecentEmpty => 'No recent threads';

  @override
  String get threadManagementRecentEmptyBody =>
      'Replying to a message does not start a thread. One appears here once you start it from a message.';

  @override
  String get threadManagementSubscribedEmpty => 'No subscribed threads';

  @override
  String get threadManagementSubscribedEmptyBody =>
      'Threads you follow across this account appear here, including ones from other conversations.';

  @override
  String get threadManagementConversationMissing =>
      'This conversation is not available on this device yet.';

  @override
  String get threadManagementDetailTitle => 'Thread details';

  @override
  String get threadManagementRenameDialogTitle => 'Rename thread';

  @override
  String get threadManagementRenameAction => 'Rename thread';

  @override
  String get threadManagementNameLabel => 'Thread name';

  @override
  String get threadManagementNameRequired => 'Enter a thread name.';

  @override
  String get threadManagementActionsNeedConnection =>
      'Connect to the server to check which thread actions are available.';

  @override
  String get threadManagementUnsupported =>
      'This server does not support thread management.';

  @override
  String get threadManagementPermissionDenied =>
      'You do not have permission to change this thread.';

  @override
  String get threadManagementNotFound =>
      'The thread is no longer available on the server.';

  @override
  String get threadManagementAmbiguous =>
      'The server may have applied the change. Refresh the thread before trying again.';

  @override
  String get threadManagementOpenUnavailable =>
      'The thread could not be opened from the validated server response.';

  @override
  String get edited => 'edited';

  @override
  String get attachment => 'Attachment';

  @override
  String get attachmentPreviewAction => 'Preview';

  @override
  String get attachmentOpenAction => 'Open';

  @override
  String get attachmentSaveAction => 'Save';

  @override
  String get attachmentShareAction => 'Share';

  @override
  String get previewAttachment => 'Preview attachment';

  @override
  String get openAttachment => 'Open attachment';

  @override
  String openLocation(String name) {
    return 'Open location: $name';
  }

  @override
  String get shareLocation => 'Location';

  @override
  String get sharedLocationDefaultName => 'Shared location';

  @override
  String get locationConfirmTitle => 'Share current location?';

  @override
  String locationCoordinates(String latitude, String longitude) {
    return '$latitude, $longitude';
  }

  @override
  String get locationPermissionDenied => 'Location access was denied.';

  @override
  String get locationPermissionDeniedForever =>
      'Location access is disabled in system settings.';

  @override
  String get openAppSettings => 'Open settings';

  @override
  String get openAppSettingsFailed =>
      'The system settings could not be opened.';

  @override
  String get locationServicesDisabled =>
      'Turn on location services and try again.';

  @override
  String get locationUnavailable =>
      'The current location could not be determined.';

  @override
  String get locationShareFailed => 'The location could not be shared.';

  @override
  String get locationShareAmbiguous =>
      'The server may have received the location. Check the chat before trying again.';

  @override
  String get locationShared => 'Location shared.';

  @override
  String get locationPickerMenuAction => 'Location on a map';

  @override
  String get locationPickerTitle => 'Choose a location';

  @override
  String get locationPickerUse => 'Use this location';

  @override
  String get locationPickerName => 'Name';

  @override
  String get locationPickerLatitude => 'Latitude';

  @override
  String get locationPickerLongitude => 'Longitude';

  @override
  String get locationPickerCoordinatesInvalid =>
      'Enter a latitude from -90 to 90 and a longitude from -180 to 180.';

  @override
  String get locationPickerCoordinatesZero =>
      '0, 0 is a point in the ocean, not a place. Choose where you mean first.';

  @override
  String get locationPickerCurrent => 'Use current location';

  @override
  String get locationPickerZoomIn => 'Zoom in';

  @override
  String get locationPickerZoomOut => 'Zoom out';

  @override
  String get locationPickerLoadMap =>
      'Load the OpenStreetMap background (sends the coordinates shown)';

  @override
  String get locationSearchHint => 'Search for a place';

  @override
  String get locationSearchSubmit => 'Search';

  @override
  String get locationSearchUnavailable =>
      'The place search is unavailable. Enter coordinates instead.';

  @override
  String get locationSearchNoResults => 'No place matches that name.';

  @override
  String get locationSearchTooFast => 'Wait a second before searching again.';

  @override
  String outOfOffice(String user) {
    return '$user is out of office and might not respond.';
  }

  @override
  String absencePeriod(String startDate, String endDate) {
    return 'Absence period: $startDate – $endDate';
  }

  @override
  String absenceReplacement(String name) {
    return 'Replacement: $name';
  }

  @override
  String get upcomingEventDefaultTitle => 'Upcoming event';

  @override
  String get dismissUpcomingEvent => 'Dismiss upcoming event';

  @override
  String get contactAttachment => 'Contact';

  @override
  String openContact(String name) {
    return 'Open contact: $name';
  }

  @override
  String get imageAttachment => 'Image attachment';

  @override
  String get openImage => 'Open image';

  @override
  String get loadingImage => 'Loading image…';

  @override
  String get imageLoadFailed => 'The image could not be loaded.';

  @override
  String get imagePreviewUnavailable =>
      'No preview is available. Tap to open the file.';

  @override
  String get zoomOut => 'Zoom out';

  @override
  String get resetZoom => 'Reset zoom';

  @override
  String get zoomIn => 'Zoom in';

  @override
  String get attachImage => 'Attach image';

  @override
  String get preparingImage => 'Preparing attachment…';

  @override
  String get imageUploadQueued => 'Waiting to upload';

  @override
  String get attachmentReadyToSend => 'Ready to send with your message';

  @override
  String attachmentBatchTitle(int count) {
    return '$count attachments';
  }

  @override
  String attachmentBatchProgress(int sent, int total) {
    return '$sent of $total sent';
  }

  @override
  String get attachmentBatchSending => 'Sending attachments…';

  @override
  String get attachmentBatchDetails => 'Attachment details';

  @override
  String get settingsUpdateCheckNow => 'Check now';

  @override
  String get previousAttachments => 'Previous attachments';

  @override
  String get nextAttachments => 'Next attachments';

  @override
  String get dropAttachmentsHere => 'Drop files to add attachments';

  @override
  String preparingAttachments(int count) {
    return 'Preparing attachments ($count)…';
  }

  @override
  String get attachmentActionFailed =>
      'The attachment changed while processing the action. Please try again.';

  @override
  String get remove => 'Remove';

  @override
  String uploadingImage(int percent) {
    return 'Uploading… $percent%';
  }

  @override
  String get confirmingAttachment => 'Confirming the attachment…';

  @override
  String get cancellingUpload => 'Cancelling upload…';

  @override
  String get imageSent => 'Attachment sent';

  @override
  String get imageUploadFailed => 'The attachment could not be sent.';

  @override
  String get imageUploadFailedQuota =>
      'The attachment could not be sent: storage quota exceeded.';

  @override
  String get imageUploadFailedTooLarge =>
      'The attachment could not be sent: the server refuses uploads of this size.';

  @override
  String get imageUploadFailedPermission =>
      'The attachment could not be sent: you do not have permission to upload files here.';

  @override
  String get uploadCancelled => 'Upload cancelled';

  @override
  String get participantAvatarGuest => 'Guest';

  @override
  String get participantAvatarBot => 'Bot';

  @override
  String get participantAvatarBridge => 'Bridge participant';

  @override
  String get participantAvatarSystem => 'System';

  @override
  String get participantAvatarUnknown => 'Participant';

  @override
  String get cancelReply => 'Cancel reply';

  @override
  String replyingTo(Object name) {
    return 'Replying to $name';
  }

  @override
  String get mediaCapabilityChecking => 'Checking attachment support…';

  @override
  String get mediaCapabilityUnavailable =>
      'Attachments are temporarily unavailable.';

  @override
  String get retryMediaCapabilities => 'Try attachments again';

  @override
  String get recordVoiceMessage => 'Record voice message';

  @override
  String get stopVoiceRecording => 'Stop recording';

  @override
  String get playVoiceMessage => 'Play voice message';

  @override
  String get stopVoiceMessage => 'Stop voice message';

  @override
  String get playVoicePreview => 'Play voice message preview';

  @override
  String get cancelVoiceMessage => 'Cancel voice message';

  @override
  String get sendVoiceMessage => 'Send voice message';

  @override
  String get voiceMessageQueued => 'Voice message waiting to send';

  @override
  String get voiceUnsupported =>
      'Voice messages are not supported in this conversation.';

  @override
  String get voicePermissionDenied => 'Microphone access was denied.';

  @override
  String get voicePermissionPermanentlyDenied =>
      'Allow microphone access in system settings.';

  @override
  String get voicePermissionRequestFailed =>
      'Microphone access could not be checked.';

  @override
  String get voiceRecordingFailed => 'The voice message could not be recorded.';

  @override
  String get voiceInvalidRecording => 'The recording is empty or unsupported.';

  @override
  String get voicePlaybackFailed =>
      'The recording preview could not be played.';

  @override
  String get voiceMessagePlaybackFailed =>
      'The voice message could not be played.';

  @override
  String voicePlaybackPosition(Object duration, Object position) {
    return '$position of $duration';
  }

  @override
  String get voiceSendFailed => 'The voice message could not be queued.';

  @override
  String get voiceCleanupFailed => 'The recording could not be removed safely.';

  @override
  String get transcribeVoiceMessage => 'Transcribe';

  @override
  String get cancelVoiceTranscription => 'Cancel transcription';

  @override
  String get voiceTranscriptionRunning => 'Transcribing the voice message…';

  @override
  String get copyVoiceTranscript => 'Copy transcription';

  @override
  String get voiceTranscriptCopied => 'Transcription copied to clipboard';

  @override
  String get voiceTranscriptionDenied =>
      'Speech recognition permission was denied.';

  @override
  String get voiceTranscriptionRestricted =>
      'Speech recognition is restricted on this device.';

  @override
  String get voiceTranscriptionUnavailable =>
      'On-device speech recognition is unavailable.';

  @override
  String get voiceTranscriptionInvalidFile =>
      'This voice message cannot be transcribed.';

  @override
  String get voiceTranscriptionFailed =>
      'The voice message could not be transcribed.';

  @override
  String get presenceOnline => 'Online';

  @override
  String get presenceAway => 'Away';

  @override
  String get presenceBusy => 'Busy';

  @override
  String get presenceDoNotDisturb => 'Do not disturb';

  @override
  String get roomDetailsOpenTooltip => 'Conversation details';

  @override
  String get roomDetailsTitle => 'Conversation details';

  @override
  String get roomDetailsDescriptionLabel => 'Description';

  @override
  String get roomDetailsTypeLabel => 'Type';

  @override
  String get roomDetailsTypeOneToOne => 'One-to-one conversation';

  @override
  String get roomDetailsTypeGroup => 'Group conversation';

  @override
  String get roomDetailsTypePublic => 'Public channel';

  @override
  String get roomDetailsTypeChangelog => 'Changelog';

  @override
  String get roomDetailsTypeFormerOneToOne => 'Former one-to-one conversation';

  @override
  String get roomDetailsTypeNoteToSelf => 'Note to self';

  @override
  String get roomDetailsTypeUnknown => 'Unknown';

  @override
  String get roomDetailsReadOnlyLabel => 'Read-only';

  @override
  String get roomDetailsReadOnlyYes => 'Yes';

  @override
  String get roomDetailsReadOnlyNo => 'No';

  @override
  String get roomDetailsNotificationLabel => 'Notifications';

  @override
  String get roomDetailsNotificationDefault => 'Default';

  @override
  String get roomDetailsNotificationAlways => 'All messages';

  @override
  String get roomDetailsNotificationMention => 'Mentions only';

  @override
  String get roomDetailsNotificationNever => 'Off';

  @override
  String get roomDetailsNotificationUnknown => 'Unknown';

  @override
  String get roomDetailsCallNotificationsLabel => 'Call notifications';

  @override
  String get roomDetailsCallNotificationsSubtitle =>
      'Notify me when a call starts';

  @override
  String get roomDetailsMessageExpirationLabel => 'Message expiration';

  @override
  String get roomDetailsMessageExpirationDialogTitle =>
      'Set message expiration';

  @override
  String get roomDetailsMessageExpirationHint =>
      'Shared files will no longer be shared in this conversation, but the owner\'s files will not be deleted.';

  @override
  String get roomDetailsMessageExpirationOff => 'Off';

  @override
  String get roomDetailsMessageExpirationOneHour => '1 hour';

  @override
  String get roomDetailsMessageExpirationEightHours => '8 hours';

  @override
  String get roomDetailsMessageExpirationOneDay => '1 day';

  @override
  String get roomDetailsMessageExpirationOneWeek => '1 week';

  @override
  String get roomDetailsMessageExpirationFourWeeks => '4 weeks';

  @override
  String roomDetailsMessageExpirationCustom(int seconds) {
    return 'Custom ($seconds seconds)';
  }

  @override
  String get roomDetailsMessageExpirationRejected =>
      'The server rejected this expiration setting.';

  @override
  String get roomDetailsParticipantsHeader => 'Participants';

  @override
  String get roomDetailsAddParticipant => 'Add';

  @override
  String get roomDetailsAddParticipantTitle => 'Add to the conversation';

  @override
  String get roomDetailsAddParticipantSearch => 'Search for people and groups';

  @override
  String get roomDetailsAddParticipantEmpty => 'Nobody matches';

  @override
  String roomDetailsAddParticipantAdded(String name) {
    return '$name was added';
  }

  @override
  String roomDetailsParticipantsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count participants',
      one: '1 participant',
    );
    return '$_temp0';
  }

  @override
  String get roomDetailsParticipantsEmpty => 'No participants found.';

  @override
  String get roomDetailsLoadError => 'Participants could not be loaded.';

  @override
  String get roomDetailsRoleOwner => 'Owner';

  @override
  String get roomDetailsRoleModerator => 'Moderator';

  @override
  String get roomDetailsRoleUser => 'User';

  @override
  String get roomDetailsRoleGuest => 'Guest';

  @override
  String get roomDetailsRoleGuestModerator => 'Guest moderator';

  @override
  String get roomDetailsRoleUnknown => 'Unknown role';

  @override
  String get roomDetailsActionsHeader => 'Conversation settings';

  @override
  String get roomDetailsRenameAction => 'Rename conversation';

  @override
  String get roomDetailsRenameDialogTitle => 'Rename conversation';

  @override
  String get roomDetailsRenameFieldLabel => 'Name';

  @override
  String get roomDetailsDescriptionEditAction => 'Edit description';

  @override
  String get roomDetailsDescriptionDialogTitle => 'Edit description';

  @override
  String get roomDetailsDescriptionFieldLabel => 'Description';

  @override
  String get roomDetailsSave => 'Save';

  @override
  String get roomDetailsNotificationDialogTitle => 'Notification level';

  @override
  String get roomDetailsFavoriteLabel => 'Favourite conversation';

  @override
  String get roomDetailsImportantLabel => 'Important conversation';

  @override
  String get roomDetailsImportantSubtitle =>
      'Notify me even while Do Not Disturb is active';

  @override
  String get roomDetailsSensitiveLabel => 'Sensitive conversation';

  @override
  String get roomDetailsSensitiveSubtitle =>
      'Hide the last message and notification previews';

  @override
  String get roomDetailsSensitiveClassifiedSubtitle =>
      'Required for classified conversations';

  @override
  String get roomDetailsSensitiveRejected =>
      'This conversation must keep message previews hidden.';

  @override
  String get roomDetailsLeaveAction => 'Leave conversation';

  @override
  String get roomDetailsLeaveDialogTitle => 'Leave conversation?';

  @override
  String get roomDetailsLeaveDialogMessage =>
      'You will stop receiving new messages from this conversation until someone invites you back.';

  @override
  String get roomDetailsLeaveDialogConfirm => 'Leave';

  @override
  String get roomDetailsActionErrorGeneric =>
      'The change could not be saved. Please try again.';

  @override
  String get roomDetailsActionErrorReauth =>
      'Please sign in again to make this change.';

  @override
  String get roomDetailsActionErrorForbidden =>
      'You don\'t have permission to do this.';

  @override
  String get roomDetailsActionErrorRoomMissing =>
      'This conversation no longer exists.';

  @override
  String get roomDetailsLeaveRejected =>
      'You can\'t leave until another moderator is promoted.';

  @override
  String get roomDetailsBotsTitle => 'Bots';

  @override
  String get roomDetailsBotsEmpty =>
      'No bots are available for this conversation.';

  @override
  String get roomDetailsBotEnabled => 'Enabled';

  @override
  String get roomDetailsBotDisabled => 'Disabled';

  @override
  String get roomDetailsBotEnable => 'Enable bot';

  @override
  String get roomDetailsBotDisable => 'Disable bot';

  @override
  String get roomDetailsBotUpdating => 'Updating bot…';

  @override
  String get roomDetailsBotsLoadFailed => 'Bots could not be loaded.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsAccountsSection => 'Accounts';

  @override
  String get settingsAccountSelected => 'Active';

  @override
  String get settingsAccountsLoadFailed => 'Accounts could not be loaded.';

  @override
  String get settingsAddAccount => 'Add account';

  @override
  String get settingsProfileSection => 'Profile';

  @override
  String get settingsOpenProfile => 'Profile and status';

  @override
  String get settingsOpenProfileSubtitle =>
      'View your profile and manage your availability';

  @override
  String get settingsRepliesSection => 'Replies';

  @override
  String get settingsCallsSection => 'Calls';

  @override
  String get settingsCallRelayOnly => 'Always use a relay server';

  @override
  String get settingsCallRelayOnlyDescription =>
      'Send calls through the relay server your Nextcloud administrator set up instead of connecting directly. Slower, but it gets through a network that blocks direct connections. Applies to the next call.';

  @override
  String get settingsReplyLayoutInline => 'In the conversation';

  @override
  String get settingsReplyLayoutInlineDescription =>
      'A reply stays in the conversation under a quote of the message it answers.';

  @override
  String get settingsReplyLayoutThread => 'In a thread';

  @override
  String get settingsReplyLayoutThreadDescription =>
      'Replies leave the conversation and open in a separate thread.';

  @override
  String get settingsThemeSection => 'Appearance';

  @override
  String get settingsSecuritySection => 'Security';

  @override
  String get settingsAppLock => 'App lock';

  @override
  String get settingsAppLockSubtitle =>
      'Require device authentication before showing your conversations.';

  @override
  String get settingsAppLockChangeFailed =>
      'The app lock setting could not be changed.';

  @override
  String get appLockAuthenticationReason => 'Unlock your OwnTalk conversations';

  @override
  String get appLockAuthenticationCancelled =>
      'Device authentication was cancelled.';

  @override
  String get appLockLockedTitle => 'OwnTalk is locked';

  @override
  String get appLockLockedMessage =>
      'Authenticate with your device to continue.';

  @override
  String get appLockLoadFailed =>
      'The app lock setting could not be read safely. Try again to continue.';

  @override
  String get appLockUnlock => 'Unlock';

  @override
  String get settingsThemeSystem => 'Match system';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsDesktopSection => 'Desktop';

  @override
  String get settingsDesktopAutostart => 'Open OwnTalk when I sign in';

  @override
  String get settingsDesktopAutostartChecking =>
      'Checking the system startup setting…';

  @override
  String get settingsDesktopAutostartOnSubtitle =>
      'OwnTalk opens automatically after you sign in.';

  @override
  String get settingsDesktopAutostartOffSubtitle =>
      'OwnTalk stays closed until you open it.';

  @override
  String get settingsDesktopAutostartFailed =>
      'The system startup setting could not be changed.';

  @override
  String get settingsUpdatesSection => 'Updates';

  @override
  String get settingsUpdateCheck => 'Look for newer builds';

  @override
  String get settingsUpdateMark => 'A newer build is waiting';

  @override
  String get settingsUpdateCheckSubtitle =>
      'New versions are checked automatically. The app offers updates directly; one click downloads, verifies and installs the update, then restarts OwnTalk.';

  @override
  String settingsUpdateCheckCurrentBuild(Object build) {
    return 'This build is $build';
  }

  @override
  String get settingsUpdateCheckChecking => 'Asking GitHub…';

  @override
  String get settingsUpdateCheckUpToDate => 'Nothing newer has been published.';

  @override
  String settingsUpdateCheckAvailable(Object build, Object name) {
    return 'Build $build is out: $name';
  }

  @override
  String get settingsUpdateCheckFailed =>
      'GitHub could not be asked. Try again later.';

  @override
  String settingsUpdateOfferTitle(String name) {
    return '$name is available';
  }

  @override
  String get settingsUpdateCheckOpen => 'Release notes';

  @override
  String get settingsUpdateManualDownload => 'Download manually';

  @override
  String get settingsUpdateCheckOpenFailed =>
      'The release page could not be opened.';

  @override
  String get settingsUpdateCheckDownloadInstall => 'Install update';

  @override
  String get settingsUpdateCheckDownloadConfirmTitle =>
      'Download the new build?';

  @override
  String get settingsUpdateCheckDownloadConfirmBody =>
      'This downloads the new build from GitHub into a temporary folder and checks it against the checksum GitHub published for it. Nothing is installed yet.';

  @override
  String get settingsUpdateCheckDownloadConfirmAction => 'Download';

  @override
  String get settingsUpdateCheckDownloadDismiss => 'Not now';

  @override
  String settingsUpdateCheckDownloadingProgress(Object percent) {
    return 'Downloading… $percent%';
  }

  @override
  String get settingsUpdateCheckDownloadingUnknown => 'Downloading…';

  @override
  String get settingsUpdateCheckDownloadCancel => 'Cancel download';

  @override
  String get settingsUpdateCheckDownloadCancelled => 'Download cancelled.';

  @override
  String get settingsUpdateCheckDownloadFailed =>
      'The new build could not be downloaded. Try again later.';

  @override
  String get settingsUpdateCheckVerificationFailed =>
      'The download did not match the checksum GitHub published for it, so it was refused and deleted.';

  @override
  String get settingsUpdateCheckInstallNow => 'Install now';

  @override
  String get settingsUpdateCheckInstallConfirmTitle => 'Install now?';

  @override
  String get settingsUpdateCheckInstallConfirmBody =>
      'The installer will restart OwnTalk. Your conversations and accounts will be kept.';

  @override
  String get settingsUpdateCheckInstallConfirmAction => 'Install';

  @override
  String get settingsUpdateCheckInstallDismiss => 'Not now';

  @override
  String get settingsUpdateCheckInstallStarted =>
      'Installing. OwnTalk will close and open again.';

  @override
  String get settingsUpdateCheckInstallStartFailed =>
      'The new build could not be installed.';

  @override
  String get settingsPushSection => 'Push notifications';

  @override
  String get settingsNotificationPermission => 'System notification permission';

  @override
  String get settingsNotificationPermissionGranted => 'Granted';

  @override
  String get settingsNotificationPermissionDenied => 'Denied';

  @override
  String get settingsNotificationPermissionNotDetermined => 'Not requested yet';

  @override
  String get settingsNotificationPermissionChecking => 'Checking…';

  @override
  String get settingsNotificationPermissionRequest => 'Allow';

  @override
  String get settingsNotificationPermissionFailed =>
      'Notification permission could not be requested.';

  @override
  String get settingsPushTransportProxy => 'Our own proxy';

  @override
  String get settingsPushTransportProxySubtitle =>
      'Notifications take the same path as on iOS, through this application\'s own notification service.';

  @override
  String get settingsPushTransportWebPush => 'Web Push (fallback)';

  @override
  String get settingsPushTransportWebPushSubtitle =>
      'Routes through the public UnifiedPush gateway. Use this if the proxy gives trouble.';

  @override
  String get settingsPushTransportSwitchFailed =>
      'Could not switch. The previous registration is still in place.';

  @override
  String get settingsDiagnosticsSection => 'Diagnostics';

  @override
  String get settingsOpenDiagnostics => 'Local diagnostics';

  @override
  String get settingsOpenDiagnosticsSubtitle =>
      'Local state of the active account';

  @override
  String get diagnosticsTitle => 'Local diagnostics';

  @override
  String get diagnosticsRefresh => 'Read again';

  @override
  String get diagnosticsLoading => 'Reading what is stored on this device…';

  @override
  String get diagnosticsLoadFailed => 'The local state could not be read.';

  @override
  String get diagnosticsAppSection => 'Application';

  @override
  String get diagnosticsLicenses => 'Open source licences';

  @override
  String get diagnosticsLicensesSubtitle =>
      'Licences of the libraries this app is built from';

  @override
  String get diagnosticsLicensesLegalese =>
      'OwnTalk is free software under the GNU GPL-3.0-or-later. It ships the UnifiedPush embedded FCM distributor (LGPL-2.1) as part of this GPL work under LGPL section 3. The complete corresponding source of this build is available to every recipient on request from whoever distributed it to you.';

  @override
  String get diagnosticsAppVersion => 'Version';

  @override
  String get diagnosticsAppBuild => 'Build';

  @override
  String get diagnosticsPlatform => 'Platform';

  @override
  String get diagnosticsDatabaseSection => 'Database';

  @override
  String get diagnosticsSchemaVersion => 'Stored schema version';

  @override
  String get diagnosticsExpectedSchemaVersion => 'Expected schema version';

  @override
  String get diagnosticsMigrationState => 'Migration state';

  @override
  String get diagnosticsMigrationUpToDate => 'Up to date';

  @override
  String get diagnosticsMigrationUpgradeRequired => 'Upgrade required';

  @override
  String get diagnosticsMigrationNewerThanApp => 'Newer than this app';

  @override
  String get diagnosticsForeignKeyViolations => 'Foreign-key violations';

  @override
  String get diagnosticsConversationRows => 'Cached conversations';

  @override
  String get diagnosticsMessageRows => 'Cached messages';

  @override
  String get diagnosticsThreadRows => 'Cached threads';

  @override
  String get diagnosticsTextOutboxRows => 'Text outbox entries';

  @override
  String get diagnosticsAttachmentOutboxRows => 'Attachment outbox entries';

  @override
  String get diagnosticsOutboxSection => 'Outbox';

  @override
  String get diagnosticsOutboxTextTitle => 'Text messages';

  @override
  String get diagnosticsOutboxAttachmentsTitle => 'Attachments';

  @override
  String get diagnosticsStalledAttachmentsSection => 'Unfinished attachments';

  @override
  String get diagnosticsStalledAttachmentsNone => 'No unfinished attachment';

  @override
  String get diagnosticsStalledAttachmentKindVoice => 'Voice message';

  @override
  String get diagnosticsStalledAttachmentKindFile => 'File';

  @override
  String get diagnosticsStalledAttachmentAttempts => 'Attempts';

  @override
  String get diagnosticsStalledAttachmentAge => 'Age';

  @override
  String get diagnosticsStalledAttachmentCancel => 'Cancel upload';

  @override
  String get diagnosticsStalledAttachmentCancelTitle => 'Cancel this upload?';

  @override
  String get diagnosticsStalledAttachmentCancelBody =>
      'The attachment will not be sent and its local copy is removed. This cannot be undone.';

  @override
  String get diagnosticsStalledAttachmentCancelConfirm => 'Cancel upload';

  @override
  String get diagnosticsStalledAttachmentCancelDismiss => 'Keep';

  @override
  String get diagnosticsStalledAttachmentCancelFailed =>
      'The upload could not be cancelled.';

  @override
  String get diagnosticsStalledAttachmentLocked =>
      'Already handed to the server, cannot be cancelled';

  @override
  String get diagnosticsOutboxPending => 'Waiting';

  @override
  String get diagnosticsOutboxFailed => 'Failed';

  @override
  String get diagnosticsOutboxLastError => 'Last error';

  @override
  String get diagnosticsSyncSection => 'Synchronisation';

  @override
  String get diagnosticsSyncLastSuccess => 'Last successful sync';

  @override
  String get diagnosticsSyncLastError => 'Last error';

  @override
  String get diagnosticsPushSection => 'Push';

  @override
  String get diagnosticsPushTransport => 'Push path';

  @override
  String get diagnosticsPushTransportProxy => 'Proxy';

  @override
  String get diagnosticsPushTransportWebPush => 'Web Push';

  @override
  String get diagnosticsPushRetryPhase => 'Retrying towards';

  @override
  String get diagnosticsPushErrorClass => 'Last error';

  @override
  String get diagnosticsPushProviderToken => 'Device token';

  @override
  String get diagnosticsPushProviderTokenPresent => 'Received';

  @override
  String get diagnosticsPushProviderTokenAbsent => 'Not received';

  @override
  String get diagnosticsPushRegistrationRevision => 'Registration revision';

  @override
  String get diagnosticsPushEffectPending => 'Step in flight';

  @override
  String get diagnosticsPushEffectRunning => 'Yes';

  @override
  String get diagnosticsPushProxyNotRunning =>
      'Proxy selected, but nothing is registering on this build';

  @override
  String get diagnosticsPushPhase => 'Phase';

  @override
  String get diagnosticsPushGeneration => 'Generation';

  @override
  String get diagnosticsPushNextGeneration => 'Next generation';

  @override
  String get diagnosticsPushPendingEvents => 'Queued events';

  @override
  String get diagnosticsPushLastReceived => 'Transport last received';

  @override
  String get diagnosticsPushLastDecrypted => 'Account last decrypted';

  @override
  String get diagnosticsPushDisplayResult => 'Account notification result';

  @override
  String get diagnosticsPushTransportError => 'Transport delivery error';

  @override
  String get diagnosticsPushAccountError => 'Account delivery error';

  @override
  String diagnosticsPushValueAt(String value, String time) {
    return '$value at $time';
  }

  @override
  String get diagnosticsPushPlatformUnsupported =>
      'Not available on this platform.';

  @override
  String diagnosticsPushReadFailed(String code) {
    return 'Could not be read ($code).';
  }

  @override
  String get diagnosticsCapabilitiesSection => 'Talk capabilities';

  @override
  String get diagnosticsTalkFeatureCount => 'Reported features';

  @override
  String get diagnosticsValueNone => 'None';

  @override
  String get diagnosticsValueNever => 'Never';

  @override
  String get diagnosticsValueYes => 'Yes';

  @override
  String get diagnosticsValueNo => 'No';

  @override
  String get profileTitle => 'Profile and status';

  @override
  String get profileUserIdLabel => 'User ID';

  @override
  String get profileEmailLabel => 'Email';

  @override
  String get profileServerLabel => 'Server';

  @override
  String get profileStatusSection => 'Availability';

  @override
  String get profileStatusUnavailable =>
      'This server does not advertise compatible user status support.';

  @override
  String get profileStatusOnline => 'Online';

  @override
  String get profileStatusAway => 'Away';

  @override
  String get profileStatusBusy => 'Busy';

  @override
  String get profileStatusDoNotDisturb => 'Do not disturb';

  @override
  String get profileStatusInvisible => 'Invisible';

  @override
  String get profileStatusOffline => 'Offline';

  @override
  String get profileStatusIconLabel => 'Status emoji';

  @override
  String get profileStatusIconHelp =>
      'Use a single emoji supported by your server.';

  @override
  String get profileStatusMessageLabel => 'Status message';

  @override
  String get textAttachmentTruncated =>
      'Only the beginning is shown. Open the file to read the rest.';

  @override
  String get messagePinUntilTitle => 'Pin until';

  @override
  String get messagePinUntilForever => 'Until someone unpins it';

  @override
  String get messagePinUntilHour => 'For an hour';

  @override
  String get messagePinUntilTomorrow => 'Until tomorrow morning';

  @override
  String get messagePinUntilWeek => 'For a week';

  @override
  String get messagePinExpiryInThePast => 'That moment has already passed.';

  @override
  String get pinConversationToLauncher => 'Pin to the home screen';

  @override
  String get pinConversationRequested => 'The launcher was asked to pin it.';

  @override
  String get pinConversationRefused =>
      'This launcher did not take the shortcut.';

  @override
  String get profileAbsenceTitle => 'Absence';

  @override
  String get profileAbsenceNone => 'No absence is set.';

  @override
  String profileAbsenceRange(String first, String last) {
    return '$first to $last';
  }

  @override
  String profileAbsenceReplacement(String name) {
    return 'Standing in: $name';
  }

  @override
  String get profileAbsenceSet => 'Set absence';

  @override
  String get profileAbsenceEdit => 'Edit absence';

  @override
  String get profileAbsenceClear => 'Clear absence';

  @override
  String get profileAbsenceDays => 'Days';

  @override
  String get profileAbsenceStatusLabel => 'Short status';

  @override
  String get profileAbsenceMessageLabel => 'Message';

  @override
  String get profileAbsenceReplacementLabel =>
      'Colleague standing in (account name)';

  @override
  String get profileAbsenceInvalidRange =>
      'The last day cannot be before the first.';

  @override
  String get profileStatusSave => 'Save status';

  @override
  String get profileStatusClear => 'Clear message';

  @override
  String get profileStatusExpiryLabel => 'Clear status';

  @override
  String get profileStatusExpiryNever => 'Never';

  @override
  String get profileStatusExpiryHalfHour => 'In 30 minutes';

  @override
  String get profileStatusExpiryHour => 'In an hour';

  @override
  String get profileStatusExpiryFourHours => 'In 4 hours';

  @override
  String get profileStatusExpiryToday => 'Today';

  @override
  String get profileStatusExpiryWeek => 'This week';

  @override
  String get profileStatusSaved => 'Status updated.';

  @override
  String get profileErrorAccountMissing =>
      'This account is no longer available.';

  @override
  String get profileErrorReauth =>
      'Sign in again to open or change your profile.';

  @override
  String get profileErrorForbidden =>
      'The server did not permit this profile action.';

  @override
  String get profileErrorRateLimited => 'Too many requests. Try again soon.';

  @override
  String get profileErrorUnavailable =>
      'The profile service is temporarily unavailable.';

  @override
  String get profileErrorNetwork => 'Could not reach the server.';

  @override
  String get profileErrorInvalidInput =>
      'Use at most 80 message characters and one status emoji.';

  @override
  String get profileErrorInvalidResponse =>
      'The server sent an unexpected profile response.';

  @override
  String get conversationActionsTitle => 'Conversation actions';

  @override
  String get conversationActionMarkUnread => 'Mark as unread';

  @override
  String get conversationActionArchive => 'Archive conversation';

  @override
  String get conversationActionUnarchive => 'Unarchive conversation';

  @override
  String get conversationFiltersLabel => 'Conversation filters';

  @override
  String get conversationFilterUnread => 'Unread';

  @override
  String get conversationFilterMentions => 'Mentions';

  @override
  String get conversationFilterArchived => 'Archived';

  @override
  String get conversationFilterNoResults => 'No matching conversations';

  @override
  String get conversationFilterNoResultsBody =>
      'Change or clear a filter to show more conversations.';

  @override
  String conversationArchivedSectionShow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Archived ($count)',
      one: 'Archived (1)',
    );
    return '$_temp0';
  }

  @override
  String get conversationArchivedSectionHide => 'Back to conversations';

  @override
  String get conversationActionErrorGeneric =>
      'The action could not be completed. Please try again.';

  @override
  String get conversationActionErrorReauth =>
      'Please sign in again to make this change.';

  @override
  String get messageActionReply => 'Reply';

  @override
  String get messageActionCopy => 'Copy text';

  @override
  String get messageActionEdit => 'Edit';

  @override
  String get messageActionDelete => 'Delete';

  @override
  String get messageActionReact => 'React';

  @override
  String get copySelection => 'Copy selection';

  @override
  String get openLink => 'Open link';

  @override
  String get copyLink => 'Copy link';

  @override
  String get openAttachmentFile => 'Open file';

  @override
  String get messageCopied => 'Copied to clipboard';

  @override
  String get editMessageTitle => 'Edit message';

  @override
  String get editMessageSave => 'Save';

  @override
  String get deleteMessageConfirmTitle => 'Delete this message?';

  @override
  String get deleteMessageConfirmBody => 'This cannot be undone.';

  @override
  String get reactionPickerMore => 'More emoji…';

  @override
  String get messageActionUnsupported => 'This action isn\'t available here.';

  @override
  String get messageActionMessageMissing =>
      'This message is no longer available.';

  @override
  String get searchMessagesTooltip => 'Search messages';

  @override
  String get searchMessagesClear => 'Clear the search';

  @override
  String get searchMessagesTitle => 'Search messages';

  @override
  String searchMessagesInConversation(String conversation) {
    return 'Search in $conversation';
  }

  @override
  String get searchInConversation => 'Search in conversation';

  @override
  String get searchMessagesHint => 'Search messages';

  @override
  String get searchMessagesPrompt => 'Type to search messages';

  @override
  String get searchMessagesNoResults => 'No messages found';

  @override
  String get searchMessagesError => 'Search failed. Try again.';

  @override
  String get newConversationTitle => 'New conversation';

  @override
  String get newConversationSearchLabel => 'Search people and groups';

  @override
  String get newConversationIdle => 'Type a name to find someone to chat with.';

  @override
  String get newConversationEmpty => 'No people or groups found.';

  @override
  String get newConversationNameDialogTitle => 'Name this group conversation';

  @override
  String get newConversationPublicNameDialogTitle =>
      'Name this public conversation';

  @override
  String get newConversationNameLabel => 'Conversation name';

  @override
  String get newConversationCreate => 'Create';

  @override
  String get newConversationCreateGroupAction => 'Create group conversation';

  @override
  String get newConversationCreatePublicAction => 'Create public conversation';

  @override
  String get newConversationPresetLabel => 'Conversation preset';

  @override
  String get roomDetailsPublicPasswordTitle => 'Allow guests';

  @override
  String get roomDetailsPublicPasswordRequired =>
      'Set a password before allowing guests. This server requires one.';

  @override
  String get roomDetailsPublicPasswordOptional =>
      'Optional. Leave empty to allow guests without a password.';

  @override
  String get roomDetailsPublicPasswordRetained =>
      'The previous password is still stored. Leave empty to keep it, or enter a new password.';

  @override
  String get roomDetailsPublicChangeUncertain =>
      'The server did not confirm this change. Refresh the conversation settings before trying again.';

  @override
  String get newConversationPresetDefault => 'Server defaults';

  @override
  String get newConversationSettingsSummary => 'Conversation settings';

  @override
  String newConversationForcedSetting(String setting) {
    return '$setting (set by the server)';
  }

  @override
  String get newConversationTypeLabel => 'Conversation type';

  @override
  String get newConversationTypeGroup => 'Private group';

  @override
  String get newConversationTypePublic => 'Public conversation';

  @override
  String get newConversationPasswordOptional => 'Password (optional)';

  @override
  String get newConversationPasswordRequired => 'Password (required)';

  @override
  String get newConversationPasswordMissing =>
      'Enter a password for this public conversation.';

  @override
  String newConversationPartialInvitations(int count) {
    return 'The conversation was created, but $count invitations failed.';
  }

  @override
  String get newConversationCreationUncertain =>
      'The server did not confirm whether the conversation was created. Check the conversation list before trying again.';

  @override
  String get newConversationPolicyChanged =>
      'The server settings changed. Review the updated settings before creating the conversation.';

  @override
  String get newConversationPermissionsLabel => 'Participant permissions';

  @override
  String get newConversationMentionPermissionsLabel =>
      'Who can mention everyone';

  @override
  String get newConversationRecordingConsentLabel => 'Recording consent';

  @override
  String get newConversationRecordingConsentOptional => 'Not required';

  @override
  String get newConversationRecordingConsentRequired => 'Required';

  @override
  String get newConversationModeratorsOnly => 'Moderators only';

  @override
  String get newConversationPermissionStartCalls => 'Start calls';

  @override
  String get newConversationPermissionJoinCalls => 'Join calls';

  @override
  String get newConversationPermissionIgnoreLobby => 'Bypass the lobby';

  @override
  String get newConversationPermissionAudio => 'Microphone';

  @override
  String get newConversationPermissionVideo => 'Camera';

  @override
  String get newConversationPermissionScreen => 'Screen sharing';

  @override
  String get newConversationPermissionChat => 'Send messages';

  @override
  String get newConversationPermissionReact => 'React to messages';

  @override
  String get newConversationPermissionsNone => 'No participant permissions';

  @override
  String get newConversationDiscoveryLabel => 'Conversation discovery';

  @override
  String get newConversationDiscoveryParticipants => 'Participants only';

  @override
  String get newConversationDiscoveryUsers => 'Server users';

  @override
  String get newConversationDiscoveryEveryone => 'Everyone';

  @override
  String get newConversationErrorAccountMissing =>
      'This account is no longer available.';

  @override
  String get newConversationErrorCredentialMissing =>
      'Sign in again to search for people and groups.';

  @override
  String get newConversationErrorInvalidSearchTerm => 'Enter a search term.';

  @override
  String get newConversationErrorRoomNameRequired =>
      'The conversation needs a name.';

  @override
  String get newConversationErrorReauthenticationRequired =>
      'Sign in again to continue.';

  @override
  String get newConversationErrorOcsFailure =>
      'The server rejected the request.';

  @override
  String get newConversationErrorRateLimited =>
      'Too many requests. Try again soon.';

  @override
  String get newConversationErrorServiceUnavailable =>
      'The server is temporarily unavailable.';

  @override
  String get newConversationErrorInvalidResponse =>
      'The server sent an unexpected response.';

  @override
  String get newConversationErrorNetwork => 'Could not reach the server.';

  @override
  String get roomDetailsParticipantActionsTooltip => 'Participant actions';

  @override
  String get roomDetailsPromoteModerator => 'Promote to moderator';

  @override
  String get roomDetailsDemoteModerator => 'Remove moderator rights';

  @override
  String get roomDetailsRemoveParticipant => 'Remove from conversation';

  @override
  String get roomDetailsRemoveDialogTitle => 'Remove participant?';

  @override
  String roomDetailsRemoveDialogMessage(String name) {
    return '$name will lose access to this conversation until someone invites them back.';
  }

  @override
  String get roomDetailsRemoveDialogConfirm => 'Remove';

  @override
  String get roomDetailsParticipantActionRejected =>
      'The server refused this change for this participant.';

  @override
  String get roomDetailsDefaultPermissionsAction =>
      'Default participant permissions';

  @override
  String get roomDetailsDefaultPermissionsHint =>
      'Choose what participants may do unless they have an individual setting.';

  @override
  String get roomDetailsMentionPermissionsAction => 'Who can mention everyone';

  @override
  String get roomDetailsMentionEveryone => 'All participants';

  @override
  String get roomDetailsMentionModerators => 'Moderators only';

  @override
  String get roomDetailsEditPermissions => 'Edit permissions';

  @override
  String roomDetailsParticipantPermissionsTitle(String name) {
    return 'Permissions for $name';
  }

  @override
  String get roomDetailsPermissionInherit => 'Use conversation defaults';

  @override
  String get roomDetailsPermissionCustom => 'Use individual permissions';

  @override
  String get roomDetailsPermissionManaged => 'Managed by the server';

  @override
  String get roomDetailsPermissionCallsDisabled =>
      'Calls are disabled by the server. Stored call permissions are kept.';

  @override
  String get roomDetailsPermissionResetTitle => 'Reset individual permissions?';

  @override
  String get roomDetailsPermissionResetMessage =>
      'Saving conversation defaults removes every participant\'s individual permission setting.';

  @override
  String get roomDetailsPermissionResetConfirm => 'Save and reset';

  @override
  String get roomDetailsPermissionMembershipTitle =>
      'Make this person a regular member?';

  @override
  String get roomDetailsPermissionMembershipMessage =>
      'Saving changes this self-joined participant into a regular member. Closing guest access will not remove them.';

  @override
  String get roomDetailsPermissionMembershipConfirm => 'Save and keep member';

  @override
  String get roomDetailsPermissionChangeRejected =>
      'The server refused this permission change.';

  @override
  String get roomDetailsPermissionPolicyChanged =>
      'The permission settings changed while this editor was open. Review them again.';

  @override
  String get callBannerTitle => 'Call in progress';

  @override
  String callBannerRunningFor(String duration) {
    return 'Running for $duration';
  }

  @override
  String get callBannerJoin => 'Join call';

  @override
  String get callStartAudio => 'Start a call';

  @override
  String get callStartVideo => 'Start a call with video';

  @override
  String get callBannerLeave => 'Leave call';

  @override
  String get callBannerMute => 'Mute microphone';

  @override
  String get callBannerUnmute => 'Unmute microphone';

  @override
  String get callBannerSpeakerOn => 'Switch to speaker';

  @override
  String get callBannerSpeakerOff => 'Switch to earpiece';

  @override
  String get callBannerAudioRoute => 'Audio output';

  @override
  String get callAudioRouteSpeaker => 'Speaker';

  @override
  String get callAudioRouteEarpiece => 'Earpiece';

  @override
  String get callAudioRouteBluetooth => 'Bluetooth';

  @override
  String get callAudioRouteWiredHeadset => 'Wired headset';

  @override
  String get callBannerRaiseHand => 'Raise hand';

  @override
  String get callBannerLowerHand => 'Lower hand';

  @override
  String get callBannerReact => 'Send a reaction';

  @override
  String get callBannerOpenCallView => 'Open the call view';

  @override
  String callScreenTitle(int count) {
    return 'Call ($count)';
  }

  @override
  String get callScreenEnded => 'Call ended.';

  @override
  String callScreenExpand(String name) {
    return 'Expand $name\'s video';
  }

  @override
  String get callScreenCollapse => 'Exit full screen';

  @override
  String get callBannerCameraOn => 'Turn camera on';

  @override
  String get callBannerCameraOff => 'Turn camera off';

  @override
  String get callBannerCameraDenied =>
      'Camera access was not granted. The call continues without video.';

  @override
  String get callBannerCameraUnavailable =>
      'The camera could not be started. The call continues without video.';

  @override
  String get callRingAbsentTitle => 'Not in the call';

  @override
  String get callRingAction => 'Ring';

  @override
  String callRingSent(String name) {
    return '$name was rung';
  }

  @override
  String get callRingNoCall => 'The call has ended.';

  @override
  String callRingFailed(String name) {
    return '$name could not be rung.';
  }

  @override
  String callParticipantsTitle(int count) {
    return 'In the call ($count)';
  }

  @override
  String get callParticipantsYou => 'You';

  @override
  String callScreenSharedBy(String name) {
    return '$name is sharing their screen';
  }

  @override
  String get callBannerShareScreen => 'Share your screen';

  @override
  String get callBannerStopSharing => 'Stop sharing your screen';

  @override
  String get callAttendanceExportAction => 'Export attendance';

  @override
  String get callAttendanceExportHint =>
      'Everyone the server recorded in this call, including those who already left.';

  @override
  String get callAttendanceExportSaved => 'Attendance saved';

  @override
  String get callAttendanceExportNoCall =>
      'No call is running in this conversation.';

  @override
  String get callAttendanceExportForbidden =>
      'Only a moderator can export attendance.';

  @override
  String get callAttendanceExportFailed =>
      'The attendance could not be exported.';

  @override
  String get callBannerStartRecording => 'Start recording';

  @override
  String get callBannerStopRecording => 'Stop recording';

  @override
  String get callParticipantConnected => 'Audio connected';

  @override
  String get callParticipantConnecting => 'Connecting…';

  @override
  String get callParticipantMuted => 'Muted';

  @override
  String get callParticipantHandRaised => 'Hand raised';

  @override
  String get callParticipantNotResponding => 'Not responding';

  @override
  String get callBannerJoining => 'Joining the call…';

  @override
  String callBannerTransportReady(String transport) {
    return 'The call runs through $transport.';
  }

  @override
  String get callBannerAudioNegotiating => 'Connecting audio…';

  @override
  String get callBannerAudioConnected => 'Audio connected';

  @override
  String get callBannerAudioWaiting => 'Waiting for the other participants…';

  @override
  String get callBannerMicrophoneDenied =>
      'The microphone was refused. Allow it in the system settings and join again.';

  @override
  String get callBannerMicrophoneUnavailable =>
      'The microphone could not be opened.';

  @override
  String get callBannerAudioFailed =>
      'The call audio could not be established.';

  @override
  String get callBannerAudioSignalingLost =>
      'The connection to the call server dropped, so the audio stopped.';

  @override
  String get callBannerMcuUnsupported =>
      'This server routes calls through a central media server, which this app cannot join yet.';

  @override
  String get callBannerJoinFailed => 'Joining the call failed.';

  @override
  String get callBannerEncryptionUnsupported =>
      'This app does not support end-to-end encrypted calls yet.';

  @override
  String get callBannerSignalingUnavailable =>
      'The server has not opened a call in this conversation, so it cannot be joined.';

  @override
  String get callBannerTransportChecking => 'Checking where this call goes…';

  @override
  String get callBannerTransportUnavailable =>
      'This call cannot be joined right now. Try again in a moment.';

  @override
  String get callBannerTransportReauth =>
      'Sign in again before you can join the call.';

  @override
  String get callBannerTransportRoomUnavailable =>
      'This conversation is no longer available on the server.';

  @override
  String get callTransportInternal => 'this Nextcloud';

  @override
  String get callTransportExternalHpb => 'a separate call server';

  @override
  String get messageActionNoteToSelf => 'Send to Note to self';

  @override
  String get messageActionForward => 'Forward';

  @override
  String get messageActionPrivateReply => 'Reply privately';

  @override
  String get privateReplyTitle => 'Private reply';

  @override
  String get privateReplyHint => 'Write your reply';

  @override
  String get privateReplyExplanation =>
      'The reply goes to your private conversation with the author, not here.';

  @override
  String get privateReplySend => 'Send';

  @override
  String privateReplySent(String author) {
    return 'Reply sent to your private conversation with $author';
  }

  @override
  String get privateReplyFailed => 'The private reply could not be sent.';

  @override
  String get privateReplyUnsupported =>
      'The server does not support private replies.';

  @override
  String get forwardMessageTitle => 'Forward to conversation';

  @override
  String get forwardNoConversations => 'No other conversation is available.';

  @override
  String messageForwarded(String conversation) {
    return 'Message forwarded to $conversation';
  }

  @override
  String get messageForwardFailed => 'The message could not be forwarded.';

  @override
  String get cancelSend => 'Cancel sending';

  @override
  String get outboxCancelAmbiguous =>
      'This message may already have reached the server, so it can no longer be cancelled.';

  @override
  String get draftMemoryOnly =>
      'This message could not be saved on this device. Retry before closing the app.';

  @override
  String get roomDetailsDeleteAction => 'Delete conversation';

  @override
  String get roomDetailsDeleteDialogTitle => 'Delete conversation?';

  @override
  String get roomDetailsDeleteDialogMessage =>
      'The conversation and all of its messages are removed for everyone. This cannot be undone.';

  @override
  String get roomDetailsDeleteDialogConfirm => 'Delete';

  @override
  String get roomDetailsDeleteRejected =>
      'This conversation cannot be deleted. You can only leave a one-to-one conversation.';

  @override
  String get saveImage => 'Save image';

  @override
  String get shareImage => 'Share image';

  @override
  String get copyImage => 'Copy image';

  @override
  String get imageCopying => 'Copying image…';

  @override
  String get imageCopied => 'Image copied to clipboard.';

  @override
  String get imageCopyFailed => 'The image could not be copied to clipboard.';

  @override
  String get imageSavedToGallery => 'Image saved to your gallery.';

  @override
  String get imageSavePermissionDenied =>
      'Saving needs access to your gallery. Grant it in the system settings and try again.';

  @override
  String get imageSaveOutOfSpace =>
      'There is not enough free space to save the image.';

  @override
  String get imageSaveFailed => 'The image could not be saved.';

  @override
  String get imageShareFailed => 'The image could not be shared.';

  @override
  String get saveAttachment => 'Save attachment';

  @override
  String get shareAttachment => 'Share attachment';

  @override
  String get attachmentSaved => 'Attachment saved.';

  @override
  String get attachmentSaveFailed => 'The attachment could not be saved.';

  @override
  String get attachmentShareFailed => 'The attachment could not be shared.';

  @override
  String get attachmentSaveCancelled => 'Saving cancelled.';

  @override
  String get attachmentDownloading => 'Downloading the attachment…';

  @override
  String attachmentDownloadingPercent(Object percent) {
    return 'Downloading the attachment… $percent%';
  }

  @override
  String get attachmentDownloadFailed =>
      'The attachment could not be downloaded.';

  @override
  String get attachmentReauthenticationRequired =>
      'Sign in again to download this attachment.';

  @override
  String get attachmentTooLarge => 'This attachment is too large to export.';

  @override
  String get attachmentInvalid => 'This attachment is no longer valid.';

  @override
  String get attachmentPermissionDenied =>
      'The selected location does not allow this file to be saved.';

  @override
  String get attachmentStorageFailed =>
      'The attachment could not be written to the selected location.';

  @override
  String get jumpToOriginalMessage => 'Show the original message';

  @override
  String get jumpToMessageNotFound =>
      'That message is no longer available in this conversation.';

  @override
  String get jumpToMessageConversationMissing =>
      'That conversation is not available on this device.';

  @override
  String get searchMessagesErrorAccountMissing =>
      'This account is no longer available.';

  @override
  String get searchMessagesErrorCredentialMissing =>
      'Sign in again to search messages.';

  @override
  String get searchMessagesErrorReauthentication =>
      'Your session expired. Sign in again.';

  @override
  String get searchMessagesErrorProviderMissing =>
      'This server does not offer message search.';

  @override
  String get searchMessagesErrorTransient =>
      'The server is busy. Try again in a moment.';

  @override
  String get searchMessagesErrorServer => 'The server rejected the search.';

  @override
  String get searchMessagesErrorInvalidResponse =>
      'The server sent a search response this app could not read.';

  @override
  String get searchMessagesErrorNetwork => 'Could not reach the server.';

  @override
  String get addAttachment => 'Add attachment';

  @override
  String get attachFromGallery => 'Choose a picture';

  @override
  String get attachFromCamera => 'Take a picture';

  @override
  String get attachFromFile => 'Choose a file';

  @override
  String get attachmentCameraDenied =>
      'Taking a picture needs camera access. Grant it in the system settings and try again.';

  @override
  String get attachmentCameraUnavailable =>
      'No camera is available on this device.';

  @override
  String get attachmentGalleryDenied =>
      'Choosing a photo needs gallery access. Grant it in the system settings and try again.';

  @override
  String get attachmentGalleryUnavailable =>
      'The photo library is unavailable on this device.';

  @override
  String get attachmentTypeUnsupported =>
      'That file type cannot be attached here.';

  @override
  String get pauseVoiceRecording => 'Pause recording';

  @override
  String get resumeVoiceRecording => 'Resume recording';

  @override
  String get voiceRecordingLevel => 'Recording level';

  @override
  String get voicePauseFailed => 'The recording could not be paused.';

  @override
  String get pauseVoiceMessage => 'Pause voice message';

  @override
  String get voiceMessagePosition => 'Playback position';

  @override
  String voiceMessageProgress(String position, String duration) {
    return '$position of $duration';
  }

  @override
  String get settingsRemoveAccount => 'Remove account';

  @override
  String get settingsRemoveAccountDialogTitle => 'Remove this account?';

  @override
  String settingsRemoveAccountDialogMessage(
    Object loginName,
    Object serverUrl,
  ) {
    return '$loginName on $serverUrl will be removed from this device. Its conversations, messages, drafts, queued uploads, cached pictures and voice messages, and its stored password are deleted, and the app password is revoked on the server.';
  }

  @override
  String get settingsRemoveAccountDialogConfirm => 'Remove';

  @override
  String get settingsRemoveAccountDone => 'The account was removed.';

  @override
  String get settingsRemoveAccountDoneNotRevoked =>
      'The account was removed from this device, but the server did not confirm the app password was revoked. The app keeps retrying for a while once the server is reachable; you can also revoke it yourself under Settings, Security on the server.';

  @override
  String get roomDetailsGuestsLabel => 'Guests';

  @override
  String get roomDetailsGuestsAllowed => 'Anyone with the link can join';

  @override
  String get roomDetailsGuestsBlocked => 'Invited people only';

  @override
  String get roomDetailsGuestsCloseDialogTitle => 'Stop allowing guests?';

  @override
  String get roomDetailsGuestsCloseDialogMessage =>
      'The link stops working and any guest who joined through it loses access. Invited participants are not affected.';

  @override
  String get roomDetailsGuestsCloseDialogConfirm => 'Make private';

  @override
  String get roomDetailsInviteLinkAction => 'Share the guest link';

  @override
  String get roomDetailsInviteLinkSubtitle =>
      'Anyone with this link can join as a guest';

  @override
  String get roomDetailsInviteLinkShareSubject => 'Join the conversation';

  @override
  String get roomDetailsPasswordLabel => 'Password';

  @override
  String get roomDetailsPasswordSet => 'Guests need a password';

  @override
  String get roomDetailsPasswordUnset => 'No password';

  @override
  String get roomDetailsPasswordDialogTitle => 'Password for guests';

  @override
  String get roomDetailsPasswordFieldLabel => 'New password';

  @override
  String get roomDetailsPasswordShow => 'Show the password';

  @override
  String get roomDetailsPasswordHide => 'Hide the password';

  @override
  String get roomDetailsPasswordRemoveAction => 'Remove the password';

  @override
  String get roomDetailsPasswordRemoveDialogTitle => 'Remove the password?';

  @override
  String get roomDetailsPasswordRemoveDialogMessage =>
      'Anyone with the link will be able to join without a password.';

  @override
  String get roomDetailsPasswordRemoveDialogConfirm => 'Remove';

  @override
  String get roomDetailsPasswordRejected => 'The server refused this password.';

  @override
  String get roomDetailsLobbyLabel => 'Lobby';

  @override
  String get roomDetailsBreakoutLabel => 'Breakout rooms';

  @override
  String get roomDetailsBreakoutNotConfigured => 'None yet';

  @override
  String get roomDetailsBreakoutStopped => 'Created, not started';

  @override
  String get roomDetailsBreakoutStarted => 'Started';

  @override
  String roomDetailsBreakoutAssistanceRequested(String rooms) {
    return 'Started — $rooms asks for a moderator';
  }

  @override
  String get roomDetailsBreakoutCreate => 'Create breakout rooms';

  @override
  String get roomDetailsBreakoutCreateDialogTitle => 'How many breakout rooms?';

  @override
  String get roomDetailsBreakoutFewer => 'One room fewer';

  @override
  String get roomDetailsBreakoutMore => 'One room more';

  @override
  String get roomDetailsBreakoutModeAutomatic => 'Spread everyone evenly';

  @override
  String get roomDetailsBreakoutModeManual => 'Assign people myself';

  @override
  String get roomDetailsBreakoutModeFree => 'Let people pick a room';

  @override
  String get roomDetailsBreakoutAssignTitle => 'Who goes where';

  @override
  String roomDetailsBreakoutAssignRoom(int number) {
    return 'Room $number';
  }

  @override
  String get roomDetailsBreakoutAssignUnassigned => 'Not assigned';

  @override
  String get roomDetailsBreakoutAssignConfirm => 'Create';

  @override
  String get roomDetailsBreakoutSwitch => 'Move to another room';

  @override
  String get roomDetailsBreakoutSwitchTitle => 'Which room?';

  @override
  String get roomDetailsBreakoutSwitchEmpty =>
      'No breakout room is open right now.';

  @override
  String roomDetailsBreakoutSwitched(String name) {
    return 'You are now in $name.';
  }

  @override
  String get roomDetailsBreakoutStart => 'Start the breakout rooms';

  @override
  String get roomDetailsBreakoutStop => 'Stop the breakout rooms';

  @override
  String get roomDetailsBreakoutBroadcast => 'Message all breakout rooms';

  @override
  String get roomDetailsBreakoutBroadcastHint =>
      'One message, posted in every breakout room';

  @override
  String get roomDetailsBreakoutBroadcastSend => 'Send';

  @override
  String get roomDetailsBreakoutRemove => 'Remove the breakout rooms';

  @override
  String get roomDetailsBreakoutRemoveDialogTitle =>
      'Remove the breakout rooms?';

  @override
  String get roomDetailsBreakoutRemoveDialogMessage =>
      'The breakout rooms and their chats are deleted. The main conversation stays.';

  @override
  String get roomDetailsBreakoutRemoveDialogConfirm => 'Remove';

  @override
  String get roomDetailsBreakoutRequestAssistance =>
      'Ask a moderator to come over';

  @override
  String get roomDetailsBreakoutWithdrawAssistance =>
      'Withdraw the request for a moderator';

  @override
  String get roomDetailsLobbyOff => 'Everyone can take part';

  @override
  String get roomDetailsLobbyOn => 'Only moderators can take part';

  @override
  String roomDetailsLobbyOnUntil(String time) {
    return 'Only moderators until $time';
  }

  @override
  String get roomDetailsLobbyDialogTitle => 'Open the lobby';

  @override
  String get roomDetailsLobbyDialogMessage =>
      'While the lobby is on, only moderators can read, write and call. Pick when it should open, or leave it for a moderator to open by hand.';

  @override
  String get roomDetailsLobbyTimerNone => 'No end time';

  @override
  String get roomDetailsLobbyTimerPick => 'Pick a date and time';

  @override
  String get roomDetailsLobbyDialogConfirm => 'Turn the lobby on';

  @override
  String get roomDetailsSipLabel => 'Phone and SIP dial-in';

  @override
  String get roomDetailsSipDisabled => 'Disabled';

  @override
  String get roomDetailsSipWithPin => 'Enabled with a personal PIN';

  @override
  String get roomDetailsSipWithoutPin => 'Enabled without a PIN';

  @override
  String get roomDetailsSipDialogTitle => 'Phone and SIP dial-in';

  @override
  String get roomDetailsSipNotConfigured =>
      'SIP dial-in is not configured on this server.';

  @override
  String get roomDetailsSipDialInHeader => 'Dial-in information';

  @override
  String get roomDetailsSipInstructionsLoadError =>
      'Dial-in instructions could not be loaded.';

  @override
  String get roomDetailsSipInstructionsUnavailable =>
      'The server did not provide dial-in instructions.';

  @override
  String get roomDetailsSipMeetingId => 'Meeting ID';

  @override
  String get roomDetailsSipPersonalPin => 'Your PIN';

  @override
  String get roomDetailsSipPinUnavailable =>
      'The server has not provided your PIN yet.';

  @override
  String get roomDetailsMeetingAction => 'Schedule a meeting';

  @override
  String get roomDetailsMeetingHint =>
      'Writes an event and invites the participants';

  @override
  String get roomDetailsMeetingCalendarLabel => 'Calendar';

  @override
  String get roomDetailsMeetingTitleLabel => 'Title';

  @override
  String get roomDetailsMeetingStartLabel => 'Starts';

  @override
  String get roomDetailsMeetingDurationLabel => 'Lasts';

  @override
  String get roomDetailsMeetingConfirm => 'Schedule';

  @override
  String get roomDetailsMeetingScheduled => 'The meeting is in the calendar';

  @override
  String get roomDetailsMeetingNoCalendars =>
      'This account has no calendar to write to.';

  @override
  String get roomDetailsMeetingCalendarRefused =>
      'That calendar would not take the meeting. Try another one.';

  @override
  String get roomDetailsMeetingNoEmail =>
      'Your account has no e-mail address, so nobody can be invited.';

  @override
  String get roomDetailsMeetingStartInThePast => 'Pick a moment in the future.';

  @override
  String get roomDetailsMeetingEndBeforeStart =>
      'The meeting has to end after it starts.';

  @override
  String get roomDetailsMeetingFailed => 'The meeting could not be scheduled.';

  @override
  String get roomDetailsMeetingAmbiguous =>
      'The answer never arrived. Check the calendar before scheduling again — a second attempt would invite everybody twice.';

  @override
  String roomDetailsMeetingDurationMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }

  @override
  String get roomDetailsUnbindAction => 'Keep this conversation';

  @override
  String get roomDetailsUnbindHint =>
      'Detach it from the event it was made for, so it stays afterwards';

  @override
  String get roomDetailsUnbindConfirm =>
      'The conversation will stay after the event it belongs to is gone. This cannot be undone from here.';

  @override
  String get roomDetailsUnbindDone => 'The conversation now stands on its own';

  @override
  String get roomDetailsUnbindKeptAsPhoneRoom =>
      'The conversation is kept, as a permanent phone room';

  @override
  String get roomDetailsListableLabel => 'Who can find this conversation';

  @override
  String get roomDetailsListableParticipants => 'Only its participants';

  @override
  String get roomDetailsListableRegular => 'Anyone with an account';

  @override
  String get roomDetailsListableEveryone => 'Everyone, guest accounts included';

  @override
  String get roomDetailsReadOnlyToggleLabel => 'Read-only';

  @override
  String get roomDetailsReadOnlyToggleOn => 'Nobody can write or call';

  @override
  String get roomDetailsReadOnlyToggleOff => 'Everyone can write';

  @override
  String get roomDetailsReadOnlyDialogTitle => 'Lock the conversation?';

  @override
  String get roomDetailsReadOnlyDialogMessage =>
      'Nobody will be able to send messages or start a call until a moderator unlocks it again.';

  @override
  String get roomDetailsReadOnlyDialogConfirm => 'Lock';

  @override
  String get roomDetailsAvatarAction => 'Conversation picture';

  @override
  String get roomDetailsAvatarDialogTitle => 'Conversation picture';

  @override
  String get roomDetailsAvatarDialogMessage =>
      'Pick an emoji to use as the conversation picture.';

  @override
  String get roomDetailsAvatarSetAction => 'Use this emoji';

  @override
  String get roomDetailsAvatarColorLabel => 'Background colour';

  @override
  String get roomDetailsAvatarColorDefault => 'Follow light or dark mode';

  @override
  String get roomDetailsChatBackgroundAction => 'Chat background';

  @override
  String roomDetailsAvatarColorSemantics(String color) {
    return 'Colour $color';
  }

  @override
  String get roomDetailsAvatarRemoveAction => 'Remove the picture';

  @override
  String roomDetailsAvatarEmojiSemantics(String emoji) {
    return 'Emoji $emoji';
  }

  @override
  String get roomDetailsBanParticipant => 'Ban from the conversation';

  @override
  String get roomDetailsBanDialogTitle => 'Ban this participant?';

  @override
  String roomDetailsBanDialogMessage(String name) {
    return '$name is removed from the conversation and cannot rejoin until the ban is lifted.';
  }

  @override
  String get roomDetailsBanNoteLabel => 'Reason (only moderators see it)';

  @override
  String get roomDetailsBanDialogConfirm => 'Ban';

  @override
  String get roomDetailsBansAction => 'Banned participants';

  @override
  String get roomDetailsBansDialogTitle => 'Banned participants';

  @override
  String get roomDetailsBansEmpty => 'Nobody is banned.';

  @override
  String get roomDetailsBansLoadError => 'Bans could not be loaded.';

  @override
  String get roomDetailsUnbanAction => 'Lift the ban';

  @override
  String get roomDetailsBanRejected => 'The server refused this ban.';

  @override
  String get roomDetailsClearHistoryAction => 'Clear conversation history';

  @override
  String get roomDetailsClearHistoryDialogTitle =>
      'Clear conversation history?';

  @override
  String get roomDetailsClearHistoryDialogMessage =>
      'This permanently deletes messages and threads for everyone in this conversation. This cannot be undone.';

  @override
  String get roomDetailsClearHistoryConfirm => 'Clear history';

  @override
  String get roomDetailsClearHistorySucceeded =>
      'Conversation history was cleared.';

  @override
  String get roomDetailsClearHistoryExternalCopiesWarning =>
      'Conversation history was cleared here. External services may still retain copies.';

  @override
  String get roomDetailsClearHistoryRefreshFailed =>
      'Conversation history was cleared, but the latest conversation state could not be loaded yet. Reopen the conversation to refresh it.';

  @override
  String get roomDetailsEmailInvitationsAction =>
      'Invite by e-mail from a CSV file';

  @override
  String get roomDetailsEmailInvitationsFileTypeLabel => 'CSV file';

  @override
  String roomDetailsEmailInvitationsFileTooLarge(int limit) {
    return 'This file is larger than $limit kB. Split the list and import it in parts.';
  }

  @override
  String get roomDetailsEmailInvitationsFileUnreadable =>
      'This file could not be read.';

  @override
  String get roomDetailsEmailInvitationsPreviewTitle => 'Import preview';

  @override
  String get roomDetailsEmailInvitationsPreviewNothingSent =>
      'Nothing has been sent yet. This is only a preview of what the server found in the file.';

  @override
  String roomDetailsEmailInvitationsPreviewInvites(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count addresses will be invited',
      one: '1 address will be invited',
      zero: 'No new address to invite',
    );
    return '$_temp0';
  }

  @override
  String roomDetailsEmailInvitationsPreviewDuplicates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count addresses are already invited or repeated',
      one: '1 address is already invited or repeated',
      zero: 'No duplicate',
    );
    return '$_temp0';
  }

  @override
  String get roomDetailsEmailInvitationsSendConfirm => 'Send invitations';

  @override
  String roomDetailsEmailInvitationsSent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count invitations were sent.',
      one: '1 invitation was sent.',
    );
    return '$_temp0';
  }

  @override
  String roomDetailsEmailInvitationsInvalidRows(String lines) {
    return 'The server refused the file and imported nothing. Invalid lines: $lines.';
  }

  @override
  String get roomDetailsEmailInvitationsFileRejected =>
      'The server could not read this file. The first line must be a header containing an \"email\" column.';

  @override
  String get roomDetailsEmailInvitationsUncertain =>
      'The connection dropped while the invitations were being sent, so it is not known whether they went out. Check the participant list before trying again — nothing was repeated automatically.';

  @override
  String get roomDetailsResendInvitationsAction => 'Resend e-mail invitations';

  @override
  String get roomDetailsResendInvitationsDialogTitle =>
      'Resend e-mail invitations?';

  @override
  String get roomDetailsResendInvitationsDialogMessage =>
      'Every e-mail attendee of this conversation receives their invitation again.';

  @override
  String get roomDetailsResendInvitationsConfirm => 'Resend';

  @override
  String get roomDetailsResendInvitationsSent =>
      'The invitations were sent again.';

  @override
  String get roomDetailsResendInvitation => 'Resend invitation';

  @override
  String get roomDetailsResendInvitationSent =>
      'The invitation was sent again.';

  @override
  String get roomDetailsConversationTagsAction => 'Conversation tags';

  @override
  String roomDetailsConversationTagsSelectedCount(int count) {
    return 'Selected: $count';
  }

  @override
  String get roomDetailsConversationTagsDialogTitle => 'Conversation tags';

  @override
  String get roomDetailsConversationTagsDialogHint =>
      'Choose the tags used to organise this conversation for your account.';

  @override
  String get roomDetailsConversationTagsEmpty =>
      'Create a custom tag in Nextcloud Talk before assigning it here.';

  @override
  String get roomDetailsConversationTagsSave => 'Save tags';

  @override
  String get roomDetailsConversationTagsSaved => 'Conversation tags updated.';

  @override
  String get roomDetailsConversationTagsUnsupported =>
      'This server no longer supports conversation tags.';

  @override
  String get roomDetailsAvatarPickImage => 'Choose a picture';

  @override
  String get roomDetailsAvatarTypeRejected =>
      'Only a square PNG or JPEG works as a conversation picture.';

  @override
  String get roomDetailsAvatarTooLarge => 'That picture is too large.';

  @override
  String get roomDetailsAvatarRejected =>
      'The server would not take this picture.';

  @override
  String get messageActionPin => 'Pin message';

  @override
  String get messageActionUnpin => 'Unpin message';

  @override
  String get messagePinned => 'Message pinned';

  @override
  String get messageUnpinned => 'Message unpinned';

  @override
  String get pinnedMessageLabel => 'Pinned message';

  @override
  String pinnedMessageUntil(String moment) {
    return 'Pinned until $moment';
  }

  @override
  String get pinnedMessageOpen => 'Show pinned message';

  @override
  String get pinnedMessageHide => 'Hide for me';

  @override
  String get messageActionRemind => 'Remind me';

  @override
  String get reminderTitle => 'Remind me about this message';

  @override
  String get reminderLaterToday => 'Later today';

  @override
  String get reminderTomorrow => 'Tomorrow morning';

  @override
  String get reminderThisWeekend => 'This weekend';

  @override
  String get reminderNextWeek => 'Next week';

  @override
  String get reminderCustom => 'Pick a date and time';

  @override
  String get reminderRemove => 'Remove reminder';

  @override
  String reminderSet(String time) {
    return 'Reminder set for $time';
  }

  @override
  String get reminderRemoved => 'Reminder removed';

  @override
  String reminderExisting(String time) {
    return 'Reminder set for $time';
  }

  @override
  String get scheduleMessage => 'Send later';

  @override
  String get scheduleMessageTitle => 'Send this message later';

  @override
  String scheduleMessageSet(String time) {
    return 'Message scheduled for $time';
  }

  @override
  String get scheduledMessagesTitle => 'Scheduled messages';

  @override
  String get scheduledMessagesOpen => 'Scheduled messages';

  @override
  String get scheduledMessagesEmpty =>
      'Nothing is scheduled in this conversation.';

  @override
  String get scheduledMessageDelete => 'Delete scheduled message';

  @override
  String get scheduledMessageDeleted => 'Scheduled message deleted';

  @override
  String get scheduleTimeInPast => 'Pick a time in the future.';

  @override
  String get roomDetailsSharedItemsAction => 'Shared items';

  @override
  String get sharedItemsTitle => 'Shared items';

  @override
  String get sharedItemsEmpty =>
      'Nothing has been shared in this category yet.';

  @override
  String get sharedItemsLoadMore => 'Load more';

  @override
  String get sharedItemsCategoryAudio => 'Audio';

  @override
  String get sharedItemsCategoryDeckCards => 'Deck cards';

  @override
  String get sharedItemsCategoryFiles => 'Files';

  @override
  String get sharedItemsCategoryLocations => 'Locations';

  @override
  String get sharedItemsCategoryMedia => 'Media';

  @override
  String get sharedItemsCategoryOther => 'Other';

  @override
  String get sharedItemsCategoryPinned => 'Pinned';

  @override
  String get sharedItemsCategoryPolls => 'Polls';

  @override
  String get sharedItemsCategoryRecordings => 'Recordings';

  @override
  String get sharedItemsCategoryVoice => 'Voice messages';

  @override
  String get sharedItemsUnsupported =>
      'Shared items are not available for this conversation.';

  @override
  String get sharedItemsLobbyRestricted =>
      'Shared items are hidden while you are waiting in the lobby.';

  @override
  String get sharedItemsInvalidResponse =>
      'The server returned an invalid shared-items response.';

  @override
  String get messageActionTranslate => 'Translate';

  @override
  String get translationTitle => 'Translate message';

  @override
  String get translationFrom => 'Translate from';

  @override
  String get translationTo => 'Translate to';

  @override
  String get translationDetectLanguage => 'Detect language';

  @override
  String get translationAction => 'Translate';

  @override
  String get translationAiNotice =>
      'This translation is AI generated and may contain mistakes.';

  @override
  String get translationCopy => 'Copy translated text';

  @override
  String get translationCopied => 'Translation copied to clipboard';

  @override
  String get translationCopyFailed => 'Translation could not be copied.';

  @override
  String get translationUnavailable =>
      'Message translation is not available on this server.';

  @override
  String get translationInvalidInput =>
      'This message or language selection cannot be translated.';

  @override
  String get translationInvalidResponse =>
      'The server returned an invalid translation response.';

  @override
  String get pollCreateTitle => 'Create poll';

  @override
  String get pollCreated => 'Poll created';

  @override
  String get pollCreateAction => 'Create';

  @override
  String get pollVoteAction => 'Vote';

  @override
  String get pollQuestion => 'Question';

  @override
  String get pollQuestionRequired => 'Enter a question.';

  @override
  String pollOption(int number) {
    return 'Option $number';
  }

  @override
  String get pollOptionRequired => 'Enter an option.';

  @override
  String get pollAddOption => 'Add option';

  @override
  String get pollRemoveOption => 'Remove option';

  @override
  String get pollMultipleAnswers => 'Allow multiple answers';

  @override
  String get pollHiddenResults => 'Hide results until the poll ends';

  @override
  String get pollSelectOption => 'Select at least one option.';

  @override
  String get pollUnsupported => 'Polls are not available in this conversation.';

  @override
  String get pollPermissionDenied => 'You cannot create or vote in this poll.';

  @override
  String get pollRateLimited => 'Too many poll requests. Try again later.';

  @override
  String get pollAmbiguous =>
      'The server may have accepted this action. Refresh the conversation before trying again.';

  @override
  String get pollFailed => 'The poll action failed.';

  @override
  String get pollSignInAgain => 'Sign in to this account again.';

  @override
  String get pollMenuAction => 'Poll';

  @override
  String get pollEndAction => 'End poll';

  @override
  String get pollEndConfirm =>
      'End this poll? Participants will no longer be able to vote.';

  @override
  String get pollClosed => 'Poll ended';

  @override
  String get pollExportAction => 'Export results';

  @override
  String get pollExportCsv => 'Export CSV';

  @override
  String get pollExportOds => 'Export ODS';

  @override
  String get pollExportSaved => 'Results saved';

  @override
  String get pollExportFailed => 'The results could not be saved.';

  @override
  String get pollDraftsTitle => 'Poll drafts';

  @override
  String get pollSaveDraft => 'Save draft';

  @override
  String get pollDraftSaved => 'Draft saved';

  @override
  String get pollEditDraft => 'Edit draft';

  @override
  String get pollNewDraft => 'New draft';

  @override
  String get pollPublishDraft => 'Publish as new poll';

  @override
  String get pollPublishDraftConfirm =>
      'This creates a new poll. The draft remains available.';

  @override
  String get pollDeleteDraft => 'Delete draft';

  @override
  String get pollDeleteDraftConfirm => 'Delete this reusable draft?';

  @override
  String get pollDraftsEmpty => 'No drafts in this conversation.';

  @override
  String get pollMaxVotes => 'Maximum votes';

  @override
  String get pollUnlimitedVotes => 'No limit';

  @override
  String get pollTextTooLong => 'The poll text is too long.';

  @override
  String get pollChecking => 'Checking poll support…';

  @override
  String get pollLoading => 'Loading poll…';

  @override
  String get pollReloadAction => 'Try again';

  @override
  String pollOpenAction(String name) {
    return 'Open poll $name';
  }

  @override
  String typingOne(String name) {
    return '$name is typing…';
  }

  @override
  String typingTwo(String first, String second) {
    return '$first and $second are typing…';
  }

  @override
  String typingThree(String first, String second, String third) {
    return '$first, $second and $third are typing…';
  }

  @override
  String typingOneOther(String first, String second, String third) {
    return '$first, $second, $third and 1 other are typing…';
  }

  @override
  String typingOthers(String first, String second, String third, int count) {
    return '$first, $second, $third and $count others are typing…';
  }

  @override
  String get certificateUnverifiedTitle => 'Unverified server certificate';

  @override
  String certificateUnverifiedBody(String host) {
    return '$host presented a certificate this device cannot verify. Continue only if the fingerprint below is the one your server shows.';
  }

  @override
  String get certificateFingerprintLabel => 'SHA-256 fingerprint';

  @override
  String get certificateTrustAction => 'Trust and continue';

  @override
  String get certificateChangedTitle => 'Server certificate changed';

  @override
  String certificateChangedBody(String host) {
    return '$host now presents a different certificate than the one this account trusts. If you replaced the certificate yourself, remove the account and add it again.';
  }

  @override
  String get attachFromServer => 'File from Nextcloud';

  @override
  String get remoteFilesTitle => 'Files';

  @override
  String get remoteFilesEmpty => 'This folder is empty.';

  @override
  String remoteFilesTruncated(int count) {
    return 'Showing the first $count items of this folder.';
  }

  @override
  String get remoteFilesLoadFailed => 'This folder could not be loaded.';

  @override
  String get remoteFilesSignInAgain => 'This account must be signed in again.';

  @override
  String get remoteFilesShareTitle => 'Share this file into the conversation?';

  @override
  String remoteFilesShareBody(String name) {
    return '$name stays on your server. Everyone in this conversation gets access to it until you remove the share in Files.';
  }

  @override
  String get remoteFilesShareAction => 'Share';

  @override
  String get remoteFilesShared => 'The file was shared into the conversation.';

  @override
  String get remoteFilesShareFailed => 'The file could not be shared.';

  @override
  String get remoteFilesShareForbidden =>
      'This account may not share that file here.';

  @override
  String get openConversations => 'Open conversations';

  @override
  String get openConversationsEmpty =>
      'This server publishes no open conversations.';

  @override
  String get openConversationsJoin => 'Join';

  @override
  String federationInvitationsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count invitations to conversations on other servers',
      one: '1 invitation to a conversation on another server',
    );
    return '$_temp0';
  }

  @override
  String get federationInvitationsShow => 'Show';

  @override
  String get federationInvitationsTitle => 'Federated invitations';

  @override
  String get federationInvitationsEmpty => 'No pending invitations.';

  @override
  String federationInvitationFrom(String inviter, String server) {
    return 'From $inviter on $server';
  }

  @override
  String get federationInvitationAccept => 'Accept';

  @override
  String get federationInvitationDecline => 'Decline';

  @override
  String get federationInvitationAccepted =>
      'Invitation accepted. The conversation is now in your list.';

  @override
  String get federationInvitationDeclined => 'Invitation declined.';

  @override
  String get federationInvitationGone =>
      'This invitation is no longer available.';

  @override
  String get federationInvitationFailed =>
      'The invitation could not be processed. Try again later.';

  @override
  String get openConversationsPasswordTitle =>
      'This conversation has a password';

  @override
  String get openConversationsPasswordLabel => 'Conversation password';

  @override
  String get openConversationsJoined => 'You joined the conversation.';

  @override
  String get newConversationErrorUnavailable =>
      'This conversation is no longer open.';

  @override
  String get newConversationErrorPasswordRejected =>
      'The conversation password is wrong.';

  @override
  String get reminderInboxTitle => 'Reminders';

  @override
  String get reminderInboxEmpty => 'No reminders are pending.';

  @override
  String get reminderInboxUnavailable => 'Reminders could not be read.';

  @override
  String reminderInboxAccountsUnavailable(String accounts) {
    return 'Reminders could not be read for: $accounts';
  }

  @override
  String reminderInboxDue(String time) {
    return 'Due $time';
  }

  @override
  String get reminderInboxRemoveFailed => 'The reminder could not be removed.';

  @override
  String get settingsBotsSection => 'Bots';

  @override
  String get settingsOpenBotAdmin => 'Installed bots';

  @override
  String get settingsOpenBotAdminSubtitle =>
      'Health of every bot on this server';

  @override
  String get botAdminEmpty => 'No bots are installed on this server.';

  @override
  String get botAdminNotAdministrator =>
      'This account is not an administrator of this server.';

  @override
  String get botAdminUnsupported => 'This server does not offer the bot list.';

  @override
  String get botAdminUnavailable => 'The bot list could not be read.';

  @override
  String get botAdminStateNoSetup => 'Not set up in any conversation';

  @override
  String get botAdminStateUnavailable => 'Unavailable, its app is not enabled';

  @override
  String botAdminWebhookHost(String host) {
    return 'Webhook host: $host';
  }

  @override
  String get botAdminWebhookHostUnknown => 'The webhook address cannot be read';

  @override
  String botAdminFailures(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count failures',
      one: '1 failure',
    );
    return '$_temp0';
  }

  @override
  String botAdminLastFailure(String time) {
    return 'Last failure $time';
  }

  @override
  String botAdminTruncated(int count) {
    return 'Only the first $count bots are shown.';
  }

  @override
  String get ownTalkSharedHeader => 'Appearance for everyone';

  @override
  String get ownTalkSharedIntro =>
      'Applies to everyone in this conversation. A colour set only on this device takes precedence.';

  @override
  String get ownTalkSharedReadOnly =>
      'Only moderators can change the shared appearance.';

  @override
  String get ownTalkSharedBackground => 'Chat background';

  @override
  String get ownTalkSharedOwnBubble => 'Your message bubbles';

  @override
  String get ownTalkSharedOwnText => 'Your message text';

  @override
  String get ownTalkSharedOtherBubble => 'Bubbles of other people';

  @override
  String get ownTalkSharedOtherText => 'Text of other people';

  @override
  String get ownTalkSharedQuickEmoji => 'Quick emoji';

  @override
  String get ownTalkSharedOwnGroup => 'Your messages';

  @override
  String get ownTalkSharedOtherGroup => 'Others’ messages';

  @override
  String get ownTalkSharedBubbleColor => 'Bubble colour';

  @override
  String get ownTalkSharedTextColor => 'Text colour';

  @override
  String get ownTalkSharedPreviewLabel => 'Message preview';

  @override
  String get ownTalkSharedPreviewOther => 'Hi!';

  @override
  String get ownTalkSharedPreviewOwn => 'Hi, how are you?';

  @override
  String get ownTalkLocalGroup => 'Only on this device';

  @override
  String get ownTalkLocalGroupHint =>
      'Takes precedence over the shared background.';

  @override
  String get ownTalkSharedThemeDefault => 'Follow the theme';

  @override
  String get ownTalkSharedColorLabel => 'Colour (#RRGGBB)';

  @override
  String get ownTalkEmojiCurrent => 'Current choice';

  @override
  String get ownTalkEmojiReset => 'Use theme default';

  @override
  String get ownTalkSharedReadOnlyMembership =>
      'This server cannot read Talk roles, so nobody can change the shared appearance of a group conversation.';

  @override
  String get ownTalkSharedClearHint => 'Leave empty to follow the theme.';

  @override
  String get ownTalkSharedInvalidValue => 'That value is not accepted.';

  @override
  String get ownTalkSharedSaved => 'Shared appearance saved.';

  @override
  String get ownTalkAppearanceChangedNotice =>
      '🎨 The conversation look has changed';

  @override
  String get ownTalkSharedSaveOffline =>
      'Cannot save without a connection. Try again when you are online.';

  @override
  String get ownTalkSharedSaveFailed =>
      'The shared appearance could not be saved.';

  @override
  String get ownTalkLocalBackgroundAction =>
      'Chat background, only on this device';

  @override
  String get ownTalkConflictTitle => 'Someone changed this meanwhile';

  @override
  String get ownTalkConflictBody =>
      'The conversation now uses these values for what you changed:';

  @override
  String ownTalkConflictLine(String field, String value) {
    return '$field: $value';
  }

  @override
  String get ownTalkConflictKeep => 'Keep theirs';

  @override
  String get ownTalkConflictApply => 'Apply mine';

  @override
  String get ownTalkQuickEmojiSend => 'Send emoji';

  @override
  String ownTalkQuickEmojiSendNamed(String name) {
    return 'Send emoji $name';
  }

  @override
  String get colorPaletteCustom => 'Custom…';

  @override
  String get colorNameWhite => 'White';

  @override
  String get colorNameLemon => 'Light yellow';

  @override
  String get colorNameMint => 'Mint';

  @override
  String get colorNameSky => 'Light blue';

  @override
  String get colorNamePink => 'Pink';

  @override
  String get colorNameBlue => 'Blue';

  @override
  String get colorNameNavy => 'Navy blue';

  @override
  String get colorNameForest => 'Forest green';

  @override
  String get colorNamePlum => 'Plum';

  @override
  String get colorNameBurgundy => 'Burgundy';

  @override
  String get colorNameGraphite => 'Graphite';

  @override
  String get colorNameBlack => 'Black';

  @override
  String get colorNameLavender => 'Lavender';

  @override
  String get colorNamePeach => 'Peach';

  @override
  String get colorNameAqua => 'Aqua';

  @override
  String get colorNameSage => 'Sage';

  @override
  String get colorNameSand => 'Sand';

  @override
  String get colorNameLightGrey => 'Light grey';

  @override
  String get colorNamePeriwinkle => 'Periwinkle';

  @override
  String get colorNameTeal => 'Teal';

  @override
  String get colorNameGreen => 'Green';

  @override
  String get colorNameOrange => 'Orange';

  @override
  String get colorNameRed => 'Red';

  @override
  String get colorNamePurple => 'Purple';

  @override
  String get colorNameIndigo => 'Indigo';

  @override
  String get colorNameCyan => 'Cyan';

  @override
  String get colorNameSteelBlue => 'Steel blue';

  @override
  String get colorNameSlate => 'Slate';

  @override
  String get colorNameMoss => 'Moss green';

  @override
  String get colorNameOlive => 'Olive';

  @override
  String get colorNameRose => 'Rose';

  @override
  String get colorNameMagenta => 'Magenta';

  @override
  String get colorNameCoral => 'Coral';

  @override
  String get colorNameTerracotta => 'Terracotta';

  @override
  String get colorNameGold => 'Gold';

  @override
  String get colorNameBrown => 'Brown';

  @override
  String get colorPickerHue => 'Hue';

  @override
  String get colorPickerShade => 'Saturation and brightness';

  @override
  String colorPickerPreview(String hex) {
    return 'Colour preview $hex';
  }

  @override
  String get ownTalkSharedBackgroundAll => 'Background for everyone';

  @override
  String get ownTalkBackgroundTabColor => 'Colour';

  @override
  String get ownTalkBackgroundTabPreset => 'Wallpaper';

  @override
  String get ownTalkBackgroundTabPhoto => 'Photo';

  @override
  String get ownTalkPresetAurora => 'Aurora';

  @override
  String get ownTalkPresetSunset => 'Sunset';

  @override
  String get ownTalkPresetForest => 'Forest';

  @override
  String get ownTalkPresetOcean => 'Ocean';

  @override
  String get ownTalkPresetDots => 'Dots';

  @override
  String get ownTalkPresetGrid => 'Grid';

  @override
  String get ownTalkPresetLavender => 'Lavender';

  @override
  String get ownTalkPresetPeach => 'Peach';

  @override
  String get ownTalkPresetMint => 'Mint';

  @override
  String get ownTalkPresetNebula => 'Nebula';

  @override
  String get ownTalkPresetBokeh => 'Bokeh';

  @override
  String get ownTalkPresetWaves => 'Waves';

  @override
  String get ownTalkPresetDunes => 'Dunes';

  @override
  String get ownTalkPresetTopo => 'Contours';

  @override
  String get ownTalkPresetStars => 'Stars';

  @override
  String get ownTalkPresetConfetti => 'Confetti';

  @override
  String get ownTalkBackgroundPhotoSet => 'Your photo';

  @override
  String get ownTalkBackgroundPhotoPick => 'Choose a photo';

  @override
  String get ownTalkBackgroundPhotoChange => 'Change photo';

  @override
  String get ownTalkBackgroundPhotoRemove => 'Remove photo';

  @override
  String ownTalkBackgroundPhotoHint(String size) {
    return 'JPEG, PNG or WebP, up to $size MB. The server scales it down.';
  }

  @override
  String get ownTalkBackgroundPhotoPreview => 'Preview of the background photo';

  @override
  String get ownTalkBackgroundUploading => 'Uploading the photo…';

  @override
  String get ownTalkPhotoRejectedType =>
      'The server accepts only JPEG, PNG or WebP photos.';

  @override
  String get ownTalkPhotoRejectedImage =>
      'That file could not be read as an image.';

  @override
  String get ownTalkPhotoTooLargeServer =>
      'The server rejected the photo as too large.';

  @override
  String get ownTalkPhotoQuota =>
      'The background storage on this server is full.';

  @override
  String get ownTalkPhotoRateLimited => 'Too many uploads. Try again later.';

  @override
  String get ownTalkPhotoUnreadable => 'The photo could not be read.';

  @override
  String ownTalkPhotoTooLargeLocal(String size) {
    return 'The photo could not be reduced below $size MB.';
  }

  @override
  String get ownTalkBackgroundSheetBarrier => 'Close the background picker';

  @override
  String get giphySaveFavorite => 'Save GIF to favorites';

  @override
  String get giphyRemoveFavorite => 'Remove GIF from favorites';

  @override
  String get giphyFavoritesError => 'Couldn\'t update favorite GIFs.';

  @override
  String get conversationFilterDrafts => 'Drafts';

  @override
  String get replyTemplates => 'Reply templates';

  @override
  String get newReplyTemplate => 'New template';

  @override
  String get replyTemplateName => 'Template name';

  @override
  String get replyTemplateText => 'Reply text';

  @override
  String get replyTemplatesEmpty => 'You have no reply templates yet.';

  @override
  String get personalCollectionError => 'Couldn\'t save the changes.';

  @override
  String get messageCollections => 'My collections';

  @override
  String get saveToCollection => 'Save to collection';

  @override
  String get newMessageCollection => 'New collection';

  @override
  String get messageCollectionName => 'Collection name';

  @override
  String get messageCollectionsEmpty => 'You have no collections yet.';

  @override
  String get messageCollectionEmpty => 'This collection has no messages yet.';

  @override
  String get personalCollectionLoadError => 'Could not load saved items.';

  @override
  String get conversationFilterUndelivered => 'Undelivered';

  @override
  String get undeliveredOpenConversation => 'Open conversation';

  @override
  String get sharedChecklist => 'Shared checklist';

  @override
  String get sharedChecklistTitle => 'List name';

  @override
  String get sharedChecklistItems => 'Items, one per line';

  @override
  String get sharedChecklistInsert => 'Insert into message';

  @override
  String get unansweredReminder => 'Remind me if nobody replies';

  @override
  String get roomToolFailure => 'Could not update this item. Try again.';

  @override
  String get roomToolLoadFailure => 'Could not load the current status.';

  @override
  String get giphyMyGifs => 'My GIFs';

  @override
  String get giphyMyGifsEmpty => 'Use the star on a result to save it here.';

  @override
  String get giphySearchMyGifs => 'Search my GIFs';

  @override
  String giphySendResult(String title) {
    return 'Send GIF: $title';
  }

  @override
  String get sharedItemsOpenSourceMessage => 'Open original message';

  @override
  String get searchMessagesSender => 'Sender';

  @override
  String get searchMessagesPeriod => 'Date range';

  @override
  String get searchMessagesFindPerson => 'Find a person';

  @override
  String get searchMessagesLoadMore => 'Load more results';

  @override
  String get searchMessagesLoadMoreError => 'Couldn\'t load more results.';

  @override
  String get searchMessagesPreviousMatch => 'Previous match';

  @override
  String get searchMessagesNextMatch => 'Next match';

  @override
  String get unansweredReminderAlreadyAnswered =>
      'A reply has already arrived.';

  @override
  String get photoPinsHide => 'Hide pins';

  @override
  String get photoPinsShow => 'Show pins';

  @override
  String get photoNotesUnread => 'Unread note';

  @override
  String photoPinsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pins',
      one: '1 pin',
    );
    return '$_temp0';
  }

  @override
  String photoPinRepliesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count replies',
      one: '1 reply',
      zero: 'no replies',
    );
    return '$_temp0';
  }

  @override
  String photoPinTold(String name, int number, String text) {
    return '$name added pin $number to the photo: $text';
  }

  @override
  String photoReplyTold(String name, int number, String text) {
    return '$name replied to pin $number: $text';
  }

  @override
  String photoNotesTold(String name, int count) {
    return '$name added $count notes to the photo';
  }

  @override
  String get photoNotes => 'Notes on photo';

  @override
  String get photoAddPin => 'Add pin';

  @override
  String get photoPickPoint => 'Tap a spot on the photo';

  @override
  String get photoMovePin => 'Tap another spot to move the pin';

  @override
  String get photoDraft => 'Draft';

  @override
  String get photoDiscardTitle => 'Discard unsent notes?';

  @override
  String get photoDiscard => 'Discard';

  @override
  String get photoSyncFailed => 'Couldn’t update notes. Retrying…';

  @override
  String get photoSendFailed => 'Couldn’t confirm delivery. Try sending again.';

  @override
  String get photoBackToPins => 'All pins';

  @override
  String get photoNoteText => 'What do you want to point out?';

  @override
  String get photoReplyText => 'Reply to this pin';

  @override
  String get photoNoPins => 'No pins yet';

  @override
  String get photoChoosePin => 'Choose a pin to see its replies';

  @override
  String get photoChanged =>
      'The photo changed. Open the current version to see its pins.';

  @override
  String get photoNoAccess => 'This photo is no longer available.';

  @override
  String get photoLoadAgain => 'Reload photo';

  @override
  String get photoPin => 'Pin';

  @override
  String get draftHandoffTitle => 'Drafts across devices';

  @override
  String get draftHandoffEnable => 'Share my drafts for this account';

  @override
  String get draftHandoffPrivacy =>
      'Your server stores the text and the ID of the quoted message.';

  @override
  String get draftHandoffEmpty => 'No drafts for this conversation yet.';

  @override
  String get draftHandoffVariants => 'Choose a draft version';

  @override
  String get draftHandoffUnavailable =>
      'Could not load drafts from other devices.';

  @override
  String get draftHandoffMissingQuote =>
      'The quoted message is no longer available. Remove the quote or choose another message.';

  @override
  String get draftHandoffThisDevice => 'On this device';

  @override
  String get photoNotesFull =>
      'This photo or conversation has reached its notes limit.';
}
