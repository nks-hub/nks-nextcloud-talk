// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Czech (`cs`).
class AppLocalizationsCs extends AppLocalizations {
  AppLocalizationsCs([String locale = 'cs']) : super(locale);

  @override
  String get dateHeaderToday => 'Dnes';

  @override
  String get dateHeaderYesterday => 'Včera';

  @override
  String get appTitle => 'OwnTalk';

  @override
  String get onboardingTitle => 'Všechny konverzace v jedné aplikaci';

  @override
  String get onboardingBody =>
      'Připojte libovolný podporovaný Nextcloud server. Účty, jejich uložená data i práce na pozadí zůstávají přísně oddělené.';

  @override
  String get multiServerTitle => 'Připraveno pro více serverů';

  @override
  String get multiServerBody =>
      'Přidejte osobní i pracovní účty bez nového sestavení aplikace a bez sdílení jejich dat.';

  @override
  String get secureTitle => 'Přihlašovací údaje zůstávají v zařízení';

  @override
  String get secureBody =>
      'Hesla aplikace se ukládají do systémového Keychainu nebo Keystoru, nikdy do databáze konverzací.';

  @override
  String get addServerTitle => 'Přidat Nextcloud server';

  @override
  String get reauthenticateAccountTitle => 'Znovu se přihlásit k tomuto účtu';

  @override
  String get serverAddressLabel => 'Adresa serveru';

  @override
  String get serverAddressHint => 'cloud.example.com';

  @override
  String get connect => 'Pokračovat';

  @override
  String get reauthenticateAccountAction => 'Přihlásit se znovu';

  @override
  String get checkingServer => 'Kontrola serveru…';

  @override
  String get openingLogin => 'Otevírá se bezpečné přihlášení…';

  @override
  String get waitingForLogin => 'Dokončete přihlášení v prohlížeči';

  @override
  String get waitingForLoginBody =>
      'Po schválení aplikace v Nextcloudu bude tato obrazovka automaticky pokračovat.';

  @override
  String get cancel => 'Zrušit';

  @override
  String get incomingShareTitle => 'Sdílet do konverzace';

  @override
  String get incomingShareAccount => 'Účet';

  @override
  String get incomingShareConversation => 'Konverzace';

  @override
  String get incomingShareNoFileTargets =>
      'Žádný z účtů nepřijímá přílohy. Jejich servery je mají vypnuté; text sdílet lze.';

  @override
  String get incomingShareSearch => 'Hledat konverzaci';

  @override
  String get incomingShareNoMatches => 'Tomu neodpovídá žádná konverzace.';

  @override
  String get incomingShareFile => 'Sdílíte soubor';

  @override
  String get incomingShareText => 'Sdílíte text';

  @override
  String get incomingShareSend => 'Odeslat';

  @override
  String get incomingShareNoTargets =>
      'Není dostupná žádná konverzace, do které lze psát.';

  @override
  String get incomingShareSendFailed =>
      'Položku se nepodařilo zařadit k odeslání. Zkontrolujte účet a zkuste to znovu.';

  @override
  String get incomingShareCleanupFailed =>
      'Položka byla odeslána, ale její dočasnou kopii se nepodařilo odstranit.';

  @override
  String get retry => 'Zkusit znovu';

  @override
  String get invalidServer => 'Zadejte platnou HTTPS adresu Nextcloud serveru.';

  @override
  String get serverUnavailable =>
      'Server se nepodařilo kontaktovat. Zkontrolujte adresu a připojení.';

  @override
  String get serverMaintenance => 'Server je právě v režimu údržby.';

  @override
  String get serverNotInstalled =>
      'Nextcloud na tomto serveru zatím není nainstalovaný.';

  @override
  String get serverUpgrade =>
      'Server musí nejdřív dokončit aktualizaci databáze.';

  @override
  String get invalidResponse =>
      'Server vrátil odpověď, kterou aplikace nemůže bezpečně použít.';

  @override
  String get browserUnavailable =>
      'Přihlašovací stránku se nepodařilo otevřít.';

  @override
  String get loginTimedOut =>
      'Požadavek na přihlášení vypršel. Spusťte jej znovu.';

  @override
  String get talkUnavailable => 'Nextcloud Talk není pro tento účet dostupný.';

  @override
  String get reauthenticateAccountMismatch =>
      'Přihlaste se ke stejnému účtu. Uložený účet nebyl změněn.';

  @override
  String get localPersistenceFailed =>
      'Účet se nepodařilo bezpečně uložit do tohoto zařízení.';

  @override
  String get pendingSignInCleanup =>
      'Zařízení ještě uklízí po dřívějších přihlášeních a odebraných účtech. Zkuste to znovu později.';

  @override
  String get scanLoginCode => 'Načíst přihlašovací kód';

  @override
  String get scanLoginCodeHint =>
      'Namiřte fotoaparát na QR kód, který server ukáže v Nastavení, Zabezpečení, Vytvořit nové heslo aplikace.';

  @override
  String get scanLoginCodeCameraDenied =>
      'Přístup k fotoaparátu je vypnutý. Povolte jej v nastavení systému, aby šlo kód načíst.';

  @override
  String get scanLoginCodeCameraUnavailable =>
      'Toto zařízení nemá fotoaparát, kterým by šlo kód načíst.';

  @override
  String get scanLoginCodeUnreadable =>
      'Tohle není přihlašovací kód Nextcloudu.';

  @override
  String get scannedLoginRejected =>
      'Načtený přihlašovací kód se nepodařilo použít. Vytvořte na serveru nový.';

  @override
  String get unexpectedError => 'Něco se nepodařilo. Data účtu nebyla změněna.';

  @override
  String get accounts => 'Účty';

  @override
  String get hideConversationList => 'Skrýt seznam konverzací';

  @override
  String get showConversationList => 'Zobrazit seznam konverzací';

  @override
  String get conversations => 'Konverzace';

  @override
  String get addAccount => 'Přidat účet';

  @override
  String get switchAccount => 'Přepnout účet';

  @override
  String get refresh => 'Obnovit';

  @override
  String get syncing => 'Synchronizace…';

  @override
  String get cached => 'Zobrazeny uložené konverzace';

  @override
  String get noConversations => 'Zatím žádné konverzace';

  @override
  String get noConversationsBody =>
      'Jakmile se na tomto Nextcloud účtu objeví konverzace, zobrazí se zde.';

  @override
  String get selectConversation => 'Vyberte konverzaci';

  @override
  String get selectConversationBody =>
      'Vyberte konverzaci a zobrazí se její údaje oddělené podle účtu.';

  @override
  String get conversationDetails => 'Podrobnosti konverzace';

  @override
  String get server => 'Server';

  @override
  String get signedInAs => 'Přihlášený účet';

  @override
  String unreadMessages(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nepřečtených zpráv',
      few: '$count nepřečtené zprávy',
      one: '1 nepřečtená zpráva',
      zero: 'Žádné nepřečtené zprávy',
    );
    return '$_temp0';
  }

  @override
  String get lastMessageUnavailable => 'Nová aktivita';

  @override
  String get syncCredentialMissing =>
      'K tomuto účtu se musíte znovu přihlásit.';

  @override
  String get syncTalkUnavailable => 'Talk už na tomto serveru není dostupný.';

  @override
  String get syncUnsupported =>
      'Server neposkytuje podporované rozhraní konverzací.';

  @override
  String get syncRateLimited =>
      'Server požádal aplikaci, aby chvíli počkala. Synchronizace se obnoví sama.';

  @override
  String get syncUnavailable =>
      'Synchronizace konverzací je dočasně nedostupná.';

  @override
  String get syncUpgradeRequired =>
      'Před synchronizací konverzací je nutné aktualizovat server.';

  @override
  String get syncInvalidResponse =>
      'Uložené konverzace zůstaly zachované, ale nová odpověď serveru byla odmítnuta.';

  @override
  String get syncNetwork =>
      'Jste offline. Uložené konverzace zůstávají dostupné.';

  @override
  String get close => 'Zavřít';

  @override
  String get chatEmpty => 'Zatím žádné zprávy';

  @override
  String get chatEmptyBody => 'Zprávy v této konverzaci se zobrazí zde.';

  @override
  String get messageHint => 'Napište zprávu';

  @override
  String get sendMessage => 'Odeslat zprávu';

  @override
  String get emojiAndGifs => 'Emoji, GIFy a nálepky';

  @override
  String get stickerMessageLabel => 'Nálepka';

  @override
  String get stickerUseInMessage => 'Použít ve zprávě';

  @override
  String get stickerCutoutStep => 'Výřez';

  @override
  String get stickerRemoveBackground => 'Odstranit pozadí';

  @override
  String get stickerFindingSubject => 'Hledám objekt…';

  @override
  String get stickerManualCutoutHint =>
      'Klepni na objekt nebo ho vyber štětcem.';

  @override
  String get stickerContinueToEffects => 'Pokračovat k efektům';

  @override
  String get stickerAddOwn => 'Přidat nálepku';

  @override
  String get stickerImportFile => 'Importovat hotovou nálepku';

  @override
  String get stickerImportHint => 'PNG, APNG, WebP nebo GIF';

  @override
  String get stickerImportError => 'Vyber PNG, WebP nebo GIF do 24 MB.';

  @override
  String get stickerEditorTitle => 'Vytvořit nálepku';

  @override
  String get stickerSelectObject => 'Vybrat objekt';

  @override
  String get stickerAddMask => 'Přidat štětcem';

  @override
  String get stickerRemoveMask => 'Odebrat štětcem';

  @override
  String get stickerMotionLive => 'Živá';

  @override
  String get stickerMotionStill => 'Fotografie';

  @override
  String get stickerMotionUnavailable =>
      'Pohyb se z této fotky nepodařilo načíst. Můžeš použít samotnou fotku.';

  @override
  String get stickerPickerDragHint =>
      'Klepnutím vložíš nálepku do zprávy. Přetáhni ji na bublinu a uprav její polohu.';

  @override
  String get stickerMouseWheelHint =>
      'Při přetahování měníš kolečkem velikost. Se Shiftem nálepku otáčíš.';

  @override
  String get stickerSeparateReplyHint =>
      'Tento server neumí přilepit nálepku na zprávu.';

  @override
  String get stickerSendAsReply => 'Poslat jako samostatnou odpověď';

  @override
  String get stickerSyncFailed =>
      'Sbírku nálepek se nepodařilo synchronizovat.';

  @override
  String get stickerEffectTitle => 'Efekt';

  @override
  String get stickerEffectOriginal => 'Původní';

  @override
  String get stickerEffectComic => 'Komiks';

  @override
  String get stickerEffectPuffy => 'Plastická';

  @override
  String get stickerEffectShiny => 'Lesklá';

  @override
  String get stickerDetails => 'Podrobnosti o nálepkách';

  @override
  String get stickerHideOnDevice => 'Skrýt na tomto zařízení';

  @override
  String get stickerShowHidden => 'Zobrazit skryté nálepky';

  @override
  String get stickerDetailsUnavailable => 'Údaje o odesílateli nejsou dostupné';

  @override
  String get stickerLayerGone => 'Tahle nálepka byla ze zprávy odebrána.';

  @override
  String get stickerRemoveFromMessage => 'Odebrat nálepku ze zprávy';

  @override
  String get stickerMyPack => 'Moje nálepky';

  @override
  String get stickerComposePreview => 'Vybraná nálepka';

  @override
  String get stickerCaptionUnsupported =>
      'Text zůstane rozepsaný. Tento server odesílá nálepky bez popisku.';

  @override
  String get stickerOutline => 'Bílý obrys';

  @override
  String get stickerCaption => 'Popisek';

  @override
  String get stickerSelectHint =>
      'Klepni na objekt, nebo kolem něj tahem nakresli rámeček. Výběr můžeš opravit štětcem.';

  @override
  String get stickerImageError => 'Obrázek se nepodařilo otevřít.';

  @override
  String get stickerUseSelection => 'Použít nálepku';

  @override
  String get stickerUndo => 'Zpět o krok';

  @override
  String get stickerEditorPreview => 'Náhled nálepky';

  @override
  String get stickerRemoveFailed => 'Nálepku se nepodařilo odlepit.';

  @override
  String get stickerDragOnlyHint => 'Přetáhni nálepku na zprávu.';

  @override
  String get stickerRemovePlacement => 'Odlepit ze zprávy';

  @override
  String get stickerTab => 'Nálepky';

  @override
  String get stickerCreateFromGallery => 'Vytvořit z fotky';

  @override
  String get stickerMakeVariant => 'Upravit kopii';

  @override
  String get stickerRemoveConfirm => 'Odebrat tuto nálepku z tvojí sbírky?';

  @override
  String get stickerLibraryEmpty => 'Tady najdeš svoje nálepky.';

  @override
  String get stickerLibraryFailed => 'Sbírku nálepek se nepodařilo otevřít.';

  @override
  String get stickerLibraryFull =>
      'Sbírka je plná. Uvolni místo odebráním nálepky.';

  @override
  String stickerItemLabel(int number) {
    return 'Nálepka $number';
  }

  @override
  String get stickerSave => 'Uložit do mých nálepek';

  @override
  String get stickerSaved => 'Uloženo do tvých nálepek';

  @override
  String get stickerPlace => 'Přilepit nálepku';

  @override
  String get stickerPlaceConfirm => 'Přilepit na zprávu';

  @override
  String get stickerSize => 'Velikost';

  @override
  String get stickerAngle => 'Otočení';

  @override
  String get stickerPlaceHint =>
      'Přetažením nálepku posuneš. Dvěma prsty nebo tahem za kulatý úchyt ji otočíš a změníš její velikost.';

  @override
  String get stickerPlacementFailed => 'Přilepení nálepky se nezdařilo.';

  @override
  String get stickerSendFailed => 'Nálepku se nepodařilo odeslat';

  @override
  String get stickerShowAgain => 'Znovu zobrazit nálepky';

  @override
  String get stickerEditPlacement => 'Upravit umístění nálepky';

  @override
  String get stickerReveal => 'Přečíst zprávu pod nálepkou';

  @override
  String get gifTab => 'GIFy';

  @override
  String get clipboardImageOfferTitle => 'Vložit obrázek ze schránky';

  @override
  String get clipboardImageLabel => 'Obrázek ze schránky';

  @override
  String get clipboardAddToMessage => 'Přidat ke zprávě';

  @override
  String get clipboardImageOfferAttach => 'Přidat obrázek ke zprávě';

  @override
  String get clipboardImageOfferDismiss => 'Skrýt obrázek ze schránky';

  @override
  String get clipboardImageOfferSend => 'Odeslat obrázek';

  @override
  String get pastedTextAttachFailed =>
      'Dlouhý text se nepodařilo přiložit jako soubor.';

  @override
  String get formatMenuTooltip => 'Formátování textu';

  @override
  String get formatBold => 'Tučně';

  @override
  String get formatItalic => 'Kurzíva';

  @override
  String get formatStrikethrough => 'Přeškrtnutí';

  @override
  String get formatInlineCode => 'Kód v řádku';

  @override
  String get formatCodeBlock => 'Blok kódu';

  @override
  String get emojiPickerTitle => 'Emoji';

  @override
  String get emojiPickerCloseTooltip => 'Zavřít výběr emoji';

  @override
  String get emojiManageFavorites => 'Spravovat oblíbené';

  @override
  String get emojiFinishManagingFavorites => 'Dokončit úpravy oblíbených';

  @override
  String get emojiFavoriteModeHint =>
      'Klepnutím na emoji ho přidáte do oblíbených nebo odeberete.';

  @override
  String get emojiAddFavoriteLabel => 'Přidat do oblíbených';

  @override
  String get emojiRemoveFavoriteLabel => 'Odebrat z oblíbených';

  @override
  String get emojiSearchHint => 'Vyhledat emoji';

  @override
  String get emojiNoResults => 'Žádné emoji nenalezeno';

  @override
  String get emojiNoRecents => 'Žádné nedávno použité emoji';

  @override
  String get emojiNoFavorites => 'Žádné oblíbené emoji';

  @override
  String get emojiComposerCategories => 'Kategorie emoji';

  @override
  String get emojiComposerDone => 'Hotovo';

  @override
  String get emojiComposerFavoriteError => 'Oblíbené se nepodařilo uložit.';

  @override
  String get emojiComposerSearchFavorites => 'Hledat v oblíbených';

  @override
  String get emojiCategoryFavorites => 'Oblíbené';

  @override
  String get emojiCategoryRecent => 'Nedávné';

  @override
  String get emojiCategorySmileys => 'Emotikony';

  @override
  String get emojiCategoryPeople => 'Lidé';

  @override
  String get emojiCategoryAnimals => 'Zvířata';

  @override
  String get emojiCategoryFood => 'Jídlo';

  @override
  String get emojiCategoryActivities => 'Aktivity';

  @override
  String get emojiCategoryTravel => 'Cestování';

  @override
  String get emojiCategoryObjects => 'Předměty';

  @override
  String get emojiCategorySymbols => 'Symboly';

  @override
  String get emojiCategoryFlags => 'Vlajky';

  @override
  String get mentionSuggestionsEmpty => 'Žádné shody';

  @override
  String get mentionSuggestionsError => 'Návrhy se nepodařilo načíst';

  @override
  String get giphyChecking => 'Kontrola dostupnosti GIFů…';

  @override
  String get giphyRetry => 'Zkusit znovu načíst GIFy';

  @override
  String get giphyUnavailable => 'GIFy nejsou na tomto serveru dostupné.';

  @override
  String get giphySearchHint => 'Hledat GIFy';

  @override
  String get giphyNoResults => 'Žádné GIFy nenalezeny';

  @override
  String get giphyLoadMore => 'Načíst další';

  @override
  String get giphyPoweredBy => 'Powered by GIPHY';

  @override
  String get messageTooLong => 'Zpráva je příliš dlouhá.';

  @override
  String get loadOlderMessages => 'Načíst starší zprávy';

  @override
  String get loadingOlderMessages => 'Načítání starších zpráv…';

  @override
  String get jumpToNewestMessages => 'Skočit na nejnovější zprávy';

  @override
  String get silentSendOff => 'Odeslat bez oznámení';

  @override
  String get silentSendOn => 'Odesílá se bez oznámení';

  @override
  String get chatHistoryGapNotice => 'Část zpráv zde chybí';

  @override
  String get readOnlyConversation => 'Tato konverzace je jen pro čtení.';

  @override
  String get noChatPermissionConversation =>
      'V této konverzaci nemáte oprávnění psát.';

  @override
  String get lobbyConversation =>
      'Konverzace zatím nezačala. Až ji moderátor otevře, budete moct psát.';

  @override
  String get deletedMessage => 'Zpráva byla smazána';

  @override
  String get outboxQueued => 'Čeká na odeslání';

  @override
  String get outboxSending => 'Odesílání…';

  @override
  String get outboxRetryable => 'Čeká na připojení';

  @override
  String get inboxMessages => 'Zprávy';

  @override
  String get composerTools => 'Nástroje zprávy';

  @override
  String get inboxAll => 'Vše';

  @override
  String get inboxNoActiveCalls => 'Žádné probíhající hovory';

  @override
  String get inboxThreadRooms => 'Vyberte konverzaci pro zobrazení vláken';

  @override
  String get replyInThread => 'Odpovědět ve vlákně';

  @override
  String get outboxAwaitingConfirmation => 'Čeká na potvrzení';

  @override
  String get outboxConfirmationMissing => 'Potvrzení nedorazilo';

  @override
  String get outboxSkip => 'Přeskočit zprávu';

  @override
  String get outboxSkipDescription =>
      'Zpráva zmizí z fronty a ostatní zprávy se budou moct odeslat. Pokud ji server později potvrdí, objeví se v konverzaci.';

  @override
  String get outboxSkipFailed => 'Zprávu se nepodařilo přeskočit.';

  @override
  String get outboxFailed => 'Zprávu se nepodařilo odeslat';

  @override
  String get messageSent => 'Odesláno';

  @override
  String get messageRead => 'Přečteno';

  @override
  String get retrySend => 'Zkusit odeslat znovu';

  @override
  String get resendMessage => 'Odeslat zprávu znovu';

  @override
  String get duplicateRiskTitle => 'Odeslat tuto zprávu znovu?';

  @override
  String get duplicateRiskBody =>
      'První pokus mohl dorazit na server. Opětovné odeslání může vytvořit duplicitní zprávu.';

  @override
  String get confirmResend => 'Odeslat znovu';

  @override
  String get chatUnsupported =>
      'Server neposkytuje podporované rozhraní chatu.';

  @override
  String get chatUnavailable =>
      'Chat je dočasně nedostupný. Uložené zprávy zůstávají viditelné.';

  @override
  String get chatInvalidResponse =>
      'Uložené zprávy zůstaly zachované, ale nová odpověď chatu byla odmítnuta.';

  @override
  String get thread => 'Vlákno';

  @override
  String threadReplies(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count odpovědí',
      few: '$count odpovědi',
      one: '1 odpověď',
    );
    return '$_temp0';
  }

  @override
  String get threadNoReplies => 'Zatím bez odpovědí';

  @override
  String get openThread => 'Otevřít vlákno';

  @override
  String get threadManagementTitle => 'Vlákna';

  @override
  String get threadManagementOpenTooltip => 'Spravovat vlákna';

  @override
  String get threadManagementRecentTab => 'Nedávná';

  @override
  String get threadManagementSubscribedTab => 'Sledovaná';

  @override
  String get threadManagementRecentEmpty => 'Žádná nedávná vlákna';

  @override
  String get threadManagementRecentEmptyBody =>
      'Odpověď na zprávu vlákno nezaloží. Vlákno vznikne, až ho z některé zprávy založíte, a pak se objeví tady.';

  @override
  String get threadManagementSubscribedEmpty => 'Žádná sledovaná vlákna';

  @override
  String get threadManagementSubscribedEmptyBody =>
      'Vlákna sledovaná v tomto účtu se zobrazí tady, i z jiných konverzací.';

  @override
  String get threadManagementConversationMissing =>
      'Tato konverzace zatím není v tomto zařízení dostupná.';

  @override
  String get threadManagementDetailTitle => 'Detail vlákna';

  @override
  String get threadManagementRenameDialogTitle => 'Přejmenovat vlákno';

  @override
  String get threadManagementRenameAction => 'Přejmenovat vlákno';

  @override
  String get threadManagementNameLabel => 'Název vlákna';

  @override
  String get threadManagementNameRequired => 'Zadejte název vlákna.';

  @override
  String get threadManagementActionsNeedConnection =>
      'Připojte se k serveru, aby aplikace ověřila dostupné akce vlákna.';

  @override
  String get threadManagementUnsupported =>
      'Tento server nepodporuje správu vláken.';

  @override
  String get threadManagementPermissionDenied =>
      'Nemáte oprávnění toto vlákno změnit.';

  @override
  String get threadManagementNotFound => 'Vlákno už na serveru není dostupné.';

  @override
  String get threadManagementAmbiguous =>
      'Server mohl změnu provést. Před dalším pokusem vlákno obnovte.';

  @override
  String get threadManagementOpenUnavailable =>
      'Vlákno se nepodařilo otevřít z ověřené odpovědi serveru.';

  @override
  String get edited => 'upraveno';

  @override
  String get attachment => 'Příloha';

  @override
  String get attachmentPreviewAction => 'Náhled';

  @override
  String get attachmentOpenAction => 'Otevřít';

  @override
  String get attachmentSaveAction => 'Uložit';

  @override
  String get attachmentShareAction => 'Sdílet';

  @override
  String get previewAttachment => 'Zobrazit náhled přílohy';

  @override
  String get openAttachment => 'Otevřít přílohu';

  @override
  String openLocation(String name) {
    return 'Otevřít polohu: $name';
  }

  @override
  String get shareLocation => 'Poloha';

  @override
  String get sharedLocationDefaultName => 'Sdílená poloha';

  @override
  String get locationConfirmTitle => 'Sdílet aktuální polohu?';

  @override
  String locationCoordinates(String latitude, String longitude) {
    return '$latitude, $longitude';
  }

  @override
  String get locationPermissionDenied => 'Přístup k poloze byl zamítnut.';

  @override
  String get locationPermissionDeniedForever =>
      'Přístup k poloze je vypnutý v nastavení systému.';

  @override
  String get openAppSettings => 'Otevřít nastavení';

  @override
  String get openAppSettingsFailed =>
      'Nastavení systému se nepodařilo otevřít.';

  @override
  String get locationServicesDisabled =>
      'Zapněte služby určování polohy a zkuste to znovu.';

  @override
  String get locationUnavailable => 'Aktuální polohu se nepodařilo zjistit.';

  @override
  String get locationShareFailed => 'Polohu se nepodařilo sdílet.';

  @override
  String get locationShareAmbiguous =>
      'Server mohl polohu přijmout. Než pokus zopakujete, zkontrolujte chat.';

  @override
  String get locationShared => 'Poloha byla sdílena.';

  @override
  String get locationPickerMenuAction => 'Poloha na mapě';

  @override
  String get locationPickerTitle => 'Vyberte místo';

  @override
  String get locationPickerUse => 'Použít toto místo';

  @override
  String get locationPickerName => 'Název';

  @override
  String get locationPickerLatitude => 'Zeměpisná šířka';

  @override
  String get locationPickerLongitude => 'Zeměpisná délka';

  @override
  String get locationPickerCoordinatesInvalid =>
      'Zadejte šířku od -90 do 90 a délku od -180 do 180.';

  @override
  String get locationPickerCoordinatesZero =>
      'Souřadnice 0, 0 je bod v oceánu, ne místo. Nejdřív vyberte konkrétní bod.';

  @override
  String get locationPickerCurrent => 'Použít aktuální polohu';

  @override
  String get locationPickerZoomIn => 'Přiblížit';

  @override
  String get locationPickerZoomOut => 'Oddálit';

  @override
  String get locationPickerLoadMap =>
      'Načíst podklad OpenStreetMap (odešle zobrazené souřadnice)';

  @override
  String get locationSearchHint => 'Najít místo';

  @override
  String get locationSearchSubmit => 'Hledat';

  @override
  String get locationSearchUnavailable =>
      'Vyhledávání míst není dostupné. Zadejte souřadnice ručně.';

  @override
  String get locationSearchNoResults => 'Tomuto názvu neodpovídá žádné místo.';

  @override
  String get locationSearchTooFast =>
      'Než budete hledat znovu, chvíli počkejte.';

  @override
  String outOfOffice(String user) {
    return '$user je mimo kancelář a nemusí odpovědět.';
  }

  @override
  String absencePeriod(String startDate, String endDate) {
    return 'Období nepřítomnosti: $startDate – $endDate';
  }

  @override
  String absenceReplacement(String name) {
    return 'Zástup: $name';
  }

  @override
  String get upcomingEventDefaultTitle => 'Nadcházející událost';

  @override
  String get dismissUpcomingEvent => 'Skrýt nadcházející událost';

  @override
  String get contactAttachment => 'Kontakt';

  @override
  String openContact(String name) {
    return 'Otevřít kontakt: $name';
  }

  @override
  String get imageAttachment => 'Obrázková příloha';

  @override
  String get openImage => 'Otevřít obrázek';

  @override
  String get loadingImage => 'Načítání obrázku…';

  @override
  String get imageLoadFailed => 'Obrázek se nepodařilo načíst.';

  @override
  String get imagePreviewUnavailable =>
      'Náhled není k dispozici. Klepnutím soubor otevřete.';

  @override
  String get zoomOut => 'Oddálit';

  @override
  String get resetZoom => 'Obnovit přiblížení';

  @override
  String get zoomIn => 'Přiblížit';

  @override
  String get attachImage => 'Připojit obrázek';

  @override
  String get preparingImage => 'Příprava přílohy…';

  @override
  String get imageUploadQueued => 'Čeká na nahrání';

  @override
  String get attachmentReadyToSend => 'Připraveno k odeslání se zprávou';

  @override
  String attachmentBatchTitle(int count) {
    return 'Přílohy: $count';
  }

  @override
  String attachmentBatchProgress(int sent, int total) {
    return 'Odesláno $sent z $total';
  }

  @override
  String get attachmentBatchSending => 'Odesílání příloh…';

  @override
  String get attachmentBatchDetails => 'Podrobnosti příloh';

  @override
  String get settingsUpdateCheckNow => 'Zkontrolovat nyní';

  @override
  String get previousAttachments => 'Předchozí přílohy';

  @override
  String get nextAttachments => 'Další přílohy';

  @override
  String get dropAttachmentsHere => 'Puštěním souborů přidáte přílohy';

  @override
  String preparingAttachments(int count) {
    return 'Připravuji přílohy ($count)…';
  }

  @override
  String get attachmentActionFailed =>
      'Stav přílohy se mezitím změnil. Zkuste akci znovu.';

  @override
  String get remove => 'Odebrat';

  @override
  String uploadingImage(int percent) {
    return 'Nahrávání… $percent %';
  }

  @override
  String get confirmingAttachment => 'Potvrzování přílohy…';

  @override
  String get cancellingUpload => 'Rušení nahrávání…';

  @override
  String get imageSent => 'Příloha byla odeslána';

  @override
  String get imageUploadFailed => 'Přílohu se nepodařilo odeslat.';

  @override
  String get imageUploadFailedQuota =>
      'Přílohu se nepodařilo odeslat: úložiště je zaplněné.';

  @override
  String get imageUploadFailedTooLarge =>
      'Přílohu se nepodařilo odeslat: server tak velké soubory nepřijímá.';

  @override
  String get imageUploadFailedPermission =>
      'Přílohu se nepodařilo odeslat: nemáte oprávnění sem nahrávat soubory.';

  @override
  String get uploadCancelled => 'Nahrávání bylo zrušeno';

  @override
  String get participantAvatarGuest => 'Host';

  @override
  String get participantAvatarBot => 'Bot';

  @override
  String get participantAvatarBridge => 'Účastník propojené služby';

  @override
  String get participantAvatarSystem => 'Systém';

  @override
  String get participantAvatarUnknown => 'Účastník';

  @override
  String get cancelReply => 'Zrušit odpověď';

  @override
  String replyingTo(Object name) {
    return 'Odpověď pro $name';
  }

  @override
  String get mediaCapabilityChecking => 'Ověřování podpory příloh…';

  @override
  String get mediaCapabilityUnavailable => 'Přílohy jsou dočasně nedostupné.';

  @override
  String get retryMediaCapabilities => 'Zkusit přílohy znovu';

  @override
  String get recordVoiceMessage => 'Nahrát hlasovou zprávu';

  @override
  String get stopVoiceRecording => 'Zastavit nahrávání';

  @override
  String get playVoiceMessage => 'Přehrát hlasovou zprávu';

  @override
  String get stopVoiceMessage => 'Zastavit hlasovou zprávu';

  @override
  String get playVoicePreview => 'Přehrát náhled hlasové zprávy';

  @override
  String get cancelVoiceMessage => 'Zrušit hlasovou zprávu';

  @override
  String get sendVoiceMessage => 'Odeslat hlasovou zprávu';

  @override
  String get voiceMessageQueued => 'Hlasová zpráva čeká na odeslání';

  @override
  String get voiceUnsupported => 'Tato konverzace nepodporuje hlasové zprávy.';

  @override
  String get voicePermissionDenied => 'Přístup k mikrofonu byl zamítnut.';

  @override
  String get voicePermissionPermanentlyDenied =>
      'Povolte přístup k mikrofonu v nastavení systému.';

  @override
  String get voicePermissionRequestFailed =>
      'Přístup k mikrofonu se nepodařilo ověřit.';

  @override
  String get voiceRecordingFailed => 'Hlasovou zprávu se nepodařilo nahrát.';

  @override
  String get voiceInvalidRecording => 'Nahrávka je prázdná nebo nepodporovaná.';

  @override
  String get voicePlaybackFailed => 'Náhled nahrávky se nepodařilo přehrát.';

  @override
  String get voiceMessagePlaybackFailed =>
      'Hlasovou zprávu se nepodařilo přehrát.';

  @override
  String voicePlaybackPosition(Object duration, Object position) {
    return '$position z $duration';
  }

  @override
  String get voiceSendFailed =>
      'Hlasovou zprávu se nepodařilo zařadit k odeslání.';

  @override
  String get voiceCleanupFailed => 'Nahrávku se nepodařilo bezpečně odstranit.';

  @override
  String get transcribeVoiceMessage => 'Přepsat';

  @override
  String get cancelVoiceTranscription => 'Zrušit přepis';

  @override
  String get voiceTranscriptionRunning => 'Přepis hlasové zprávy…';

  @override
  String get copyVoiceTranscript => 'Kopírovat přepis';

  @override
  String get voiceTranscriptCopied => 'Přepis zkopírován do schránky';

  @override
  String get voiceTranscriptionDenied =>
      'Přístup k rozpoznávání řeči byl zamítnut.';

  @override
  String get voiceTranscriptionRestricted =>
      'Rozpoznávání řeči je na tomto zařízení omezeno.';

  @override
  String get voiceTranscriptionUnavailable =>
      'Rozpoznávání řeči v zařízení není dostupné.';

  @override
  String get voiceTranscriptionInvalidFile =>
      'Tuto hlasovou zprávu nelze přepsat.';

  @override
  String get voiceTranscriptionFailed =>
      'Hlasovou zprávu se nepodařilo přepsat.';

  @override
  String get presenceOnline => 'Online';

  @override
  String get presenceAway => 'Pryč';

  @override
  String get presenceBusy => 'Nemám čas';

  @override
  String get presenceDoNotDisturb => 'Nerušit';

  @override
  String get roomDetailsOpenTooltip => 'Informace o konverzaci';

  @override
  String get roomDetailsTitle => 'Informace o konverzaci';

  @override
  String get roomDetailsDescriptionLabel => 'Popis';

  @override
  String get roomDetailsTypeLabel => 'Typ';

  @override
  String get roomDetailsTypeOneToOne => 'Soukromá konverzace';

  @override
  String get roomDetailsTypeGroup => 'Skupinová konverzace';

  @override
  String get roomDetailsTypePublic => 'Veřejný kanál';

  @override
  String get roomDetailsTypeChangelog => 'Přehled novinek';

  @override
  String get roomDetailsTypeFormerOneToOne => 'Bývalá soukromá konverzace';

  @override
  String get roomDetailsTypeNoteToSelf => 'Poznámky pro sebe';

  @override
  String get roomDetailsTypeUnknown => 'Neznámý';

  @override
  String get roomDetailsReadOnlyLabel => 'Pouze pro čtení';

  @override
  String get roomDetailsReadOnlyYes => 'Ano';

  @override
  String get roomDetailsReadOnlyNo => 'Ne';

  @override
  String get roomDetailsNotificationLabel => 'Oznámení';

  @override
  String get roomDetailsNotificationDefault => 'Výchozí';

  @override
  String get roomDetailsNotificationAlways => 'Všechny zprávy';

  @override
  String get roomDetailsNotificationMention => 'Jen zmínky';

  @override
  String get roomDetailsNotificationNever => 'Vypnuto';

  @override
  String get roomDetailsNotificationUnknown => 'Neznámé';

  @override
  String get roomDetailsCallNotificationsLabel => 'Oznámení hovorů';

  @override
  String get roomDetailsCallNotificationsSubtitle => 'Oznámit zahájení hovoru';

  @override
  String get roomDetailsMessageExpirationLabel => 'Expirace zpráv';

  @override
  String get roomDetailsMessageExpirationDialogTitle =>
      'Nastavit expiraci zpráv';

  @override
  String get roomDetailsMessageExpirationHint =>
      'Sdílené soubory už nebudou v této konverzaci dostupné, ale vlastníkovi se nesmažou.';

  @override
  String get roomDetailsMessageExpirationOff => 'Vypnuto';

  @override
  String get roomDetailsMessageExpirationOneHour => '1 hodina';

  @override
  String get roomDetailsMessageExpirationEightHours => '8 hodin';

  @override
  String get roomDetailsMessageExpirationOneDay => '1 den';

  @override
  String get roomDetailsMessageExpirationOneWeek => '1 týden';

  @override
  String get roomDetailsMessageExpirationFourWeeks => '4 týdny';

  @override
  String roomDetailsMessageExpirationCustom(int seconds) {
    return 'Vlastní ($seconds sekund)';
  }

  @override
  String get roomDetailsMessageExpirationRejected =>
      'Server toto nastavení expirace odmítl.';

  @override
  String get roomDetailsParticipantsHeader => 'Účastníci';

  @override
  String get roomDetailsAddParticipant => 'Přidat';

  @override
  String get roomDetailsAddParticipantTitle => 'Přidat do konverzace';

  @override
  String get roomDetailsAddParticipantSearch => 'Hledat osoby a skupiny';

  @override
  String get roomDetailsAddParticipantEmpty => 'Nikdo takový se nenašel';

  @override
  String roomDetailsAddParticipantAdded(String name) {
    return 'Přidáno: $name';
  }

  @override
  String roomDetailsParticipantsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count účastníků',
      few: '$count účastníci',
      one: '1 účastník',
    );
    return '$_temp0';
  }

  @override
  String get roomDetailsParticipantsEmpty => 'Žádní účastníci.';

  @override
  String get roomDetailsLoadError => 'Účastníky se nepodařilo načíst.';

  @override
  String get roomDetailsRoleOwner => 'Vlastník';

  @override
  String get roomDetailsRoleModerator => 'Moderátor';

  @override
  String get roomDetailsRoleUser => 'Uživatel';

  @override
  String get roomDetailsRoleGuest => 'Host';

  @override
  String get roomDetailsRoleGuestModerator => 'Moderátor (host)';

  @override
  String get roomDetailsRoleUnknown => 'Neznámá role';

  @override
  String get roomDetailsActionsHeader => 'Nastavení konverzace';

  @override
  String get roomDetailsRenameAction => 'Přejmenovat konverzaci';

  @override
  String get roomDetailsRenameDialogTitle => 'Přejmenovat konverzaci';

  @override
  String get roomDetailsRenameFieldLabel => 'Název';

  @override
  String get roomDetailsDescriptionEditAction => 'Upravit popis';

  @override
  String get roomDetailsDescriptionDialogTitle => 'Upravit popis';

  @override
  String get roomDetailsDescriptionFieldLabel => 'Popis';

  @override
  String get roomDetailsSave => 'Uložit';

  @override
  String get roomDetailsNotificationDialogTitle => 'Úroveň oznámení';

  @override
  String get roomDetailsFavoriteLabel => 'Oblíbená konverzace';

  @override
  String get roomDetailsImportantLabel => 'Důležitá konverzace';

  @override
  String get roomDetailsImportantSubtitle =>
      'Upozorňovat i při zapnutém režimu Nerušit';

  @override
  String get roomDetailsSensitiveLabel => 'Citlivá konverzace';

  @override
  String get roomDetailsSensitiveSubtitle =>
      'Skrýt poslední zprávu a náhledy v oznámeních';

  @override
  String get roomDetailsSensitiveClassifiedSubtitle =>
      'Povinné u konverzací s utajovaným obsahem';

  @override
  String get roomDetailsSensitiveRejected =>
      'U této konverzace musí náhledy zpráv zůstat skryté.';

  @override
  String get roomDetailsLeaveAction => 'Opustit konverzaci';

  @override
  String get roomDetailsLeaveDialogTitle => 'Opustit konverzaci?';

  @override
  String get roomDetailsLeaveDialogMessage =>
      'Přestanete dostávat nové zprávy z této konverzace, dokud vás do ní někdo znovu nepozve.';

  @override
  String get roomDetailsLeaveDialogConfirm => 'Opustit';

  @override
  String get roomDetailsActionErrorGeneric =>
      'Změnu se nepodařilo uložit. Zkuste to prosím znovu.';

  @override
  String get roomDetailsActionErrorReauth =>
      'Pro tuto změnu se prosím přihlaste znovu.';

  @override
  String get roomDetailsActionErrorForbidden => 'K této akci nemáte oprávnění.';

  @override
  String get roomDetailsActionErrorRoomMissing =>
      'Tato konverzace už neexistuje.';

  @override
  String get roomDetailsLeaveRejected =>
      'Nemůžete konverzaci opustit, dokud nepovýšíte jiného moderátora.';

  @override
  String get roomDetailsBotsTitle => 'Boti';

  @override
  String get roomDetailsBotsEmpty =>
      'Pro tuto konverzaci nejsou dostupní žádní boti.';

  @override
  String get roomDetailsBotEnabled => 'Zapnutý';

  @override
  String get roomDetailsBotDisabled => 'Vypnutý';

  @override
  String get roomDetailsBotEnable => 'Zapnout bota';

  @override
  String get roomDetailsBotDisable => 'Vypnout bota';

  @override
  String get roomDetailsBotUpdating => 'Aktualizace bota…';

  @override
  String get roomDetailsBotsLoadFailed => 'Seznam botů se nepodařilo načíst.';

  @override
  String get settingsTitle => 'Nastavení';

  @override
  String get settingsAccountsSection => 'Účty';

  @override
  String get settingsAccountSelected => 'Aktivní';

  @override
  String get settingsAccountsLoadFailed => 'Účty se nepodařilo načíst.';

  @override
  String get settingsAddAccount => 'Přidat účet';

  @override
  String get settingsProfileSection => 'Profil';

  @override
  String get settingsOpenProfile => 'Profil a stav';

  @override
  String get settingsOpenProfileSubtitle =>
      'Zobrazit profil a nastavit dostupnost';

  @override
  String get settingsRepliesSection => 'Odpovědi';

  @override
  String get settingsCallsSection => 'Hovory';

  @override
  String get settingsCallRelayOnly => 'Vždy použít přenosový server';

  @override
  String get settingsCallRelayOnlyDescription =>
      'Posílat hovory přes přenosový server, který nastavil správce vašeho Nextcloudu, místo přímého spojení. Je to pomalejší, ale projde to sítí, která přímé spojení blokuje. Projeví se u dalšího hovoru.';

  @override
  String get settingsReplyLayoutInline => 'V konverzaci';

  @override
  String get settingsReplyLayoutInlineDescription =>
      'Odpověď zůstává v konverzaci pod citací zprávy, na kterou reaguje.';

  @override
  String get settingsReplyLayoutThread => 'Ve vlákně';

  @override
  String get settingsReplyLayoutThreadDescription =>
      'Odpovědi se z konverzace přesunou do samostatného vlákna.';

  @override
  String get settingsThemeSection => 'Vzhled';

  @override
  String get settingsSecuritySection => 'Zabezpečení';

  @override
  String get settingsAppLock => 'Zámek aplikace';

  @override
  String get settingsAppLockSubtitle =>
      'Před zobrazením konverzací vyžadovat ověření zařízením.';

  @override
  String get settingsAppLockChangeFailed =>
      'Nastavení zámku aplikace se nepodařilo změnit.';

  @override
  String get appLockAuthenticationReason =>
      'Odemkněte své konverzace v OwnTalk';

  @override
  String get appLockAuthenticationCancelled =>
      'Ověření zařízením bylo zrušeno.';

  @override
  String get appLockLockedTitle => 'OwnTalk je zamčený';

  @override
  String get appLockLockedMessage =>
      'Pro pokračování se ověřte pomocí zařízení.';

  @override
  String get appLockLoadFailed =>
      'Nastavení zámku aplikace se nepodařilo bezpečně načíst. Zkuste to znovu.';

  @override
  String get appLockUnlock => 'Odemknout';

  @override
  String get settingsThemeSystem => 'Podle systému';

  @override
  String get settingsThemeLight => 'Světlý';

  @override
  String get settingsThemeDark => 'Tmavý';

  @override
  String get settingsDesktopSection => 'Počítač';

  @override
  String get settingsDesktopAutostart => 'Otevřít OwnTalk po přihlášení';

  @override
  String get settingsDesktopAutostartChecking =>
      'Kontrola systémového automatického spuštění…';

  @override
  String get settingsDesktopAutostartOnSubtitle =>
      'OwnTalk se po přihlášení otevře automaticky.';

  @override
  String get settingsDesktopAutostartOffSubtitle =>
      'OwnTalk zůstane zavřený, dokud ho neotevřete.';

  @override
  String get settingsDesktopAutostartFailed =>
      'Systémové automatické spuštění se nepodařilo změnit.';

  @override
  String get settingsUpdatesSection => 'Aktualizace';

  @override
  String get settingsUpdateCheck => 'Hlídat novější sestavení';

  @override
  String get settingsUpdateMark => 'Čeká nová verze';

  @override
  String get settingsUpdateCheckSubtitle =>
      'Nové verze se kontrolují automaticky. Aktualizaci nabídneme přímo v aplikaci; jedním kliknutím se stáhne, ověří a nainstaluje. Poté se OwnTalk restartuje.';

  @override
  String settingsUpdateCheckCurrentBuild(Object build) {
    return 'Toto sestavení je $build';
  }

  @override
  String get settingsUpdateCheckChecking => 'Dotaz na GitHub…';

  @override
  String get settingsUpdateCheckUpToDate => 'Nic novějšího zatím nevyšlo.';

  @override
  String settingsUpdateCheckAvailable(Object build, Object name) {
    return 'Vyšlo sestavení $build: $name';
  }

  @override
  String get settingsUpdateCheckFailed =>
      'GitHubu se nepodařilo zeptat. Zkuste to prosím později.';

  @override
  String settingsUpdateOfferTitle(String name) {
    return 'Je k dispozici $name';
  }

  @override
  String get settingsUpdateCheckOpen => 'Změny ve verzi';

  @override
  String get settingsUpdateManualDownload => 'Stáhnout ručně';

  @override
  String get settingsUpdateCheckOpenFailed =>
      'Stránku vydání se nepodařilo otevřít.';

  @override
  String get settingsUpdateCheckDownloadInstall => 'Nainstalovat aktualizaci';

  @override
  String get settingsUpdateCheckDownloadConfirmTitle => 'Stáhnout novou verzi?';

  @override
  String get settingsUpdateCheckDownloadConfirmBody =>
      'Stáhne se nová verze z GitHubu do dočasné složky a ověří se proti kontrolnímu součtu, který k ní GitHub zveřejnil. Zatím se nic nenainstaluje.';

  @override
  String get settingsUpdateCheckDownloadConfirmAction => 'Stáhnout';

  @override
  String get settingsUpdateCheckDownloadDismiss => 'Teď ne';

  @override
  String settingsUpdateCheckDownloadingProgress(Object percent) {
    return 'Stahuje se… $percent %';
  }

  @override
  String get settingsUpdateCheckDownloadingUnknown => 'Stahuje se…';

  @override
  String get settingsUpdateCheckDownloadCancel => 'Zrušit stahování';

  @override
  String get settingsUpdateCheckDownloadCancelled => 'Stahování zrušeno.';

  @override
  String get settingsUpdateCheckDownloadFailed =>
      'Novou verzi se nepodařilo stáhnout. Zkuste to prosím později.';

  @override
  String get settingsUpdateCheckVerificationFailed =>
      'Stažený soubor neodpovídá kontrolnímu součtu, který GitHub zveřejnil, proto byl odmítnut a smazán.';

  @override
  String get settingsUpdateCheckInstallNow => 'Nainstalovat';

  @override
  String get settingsUpdateCheckInstallConfirmTitle => 'Spustit instalaci?';

  @override
  String get settingsUpdateCheckInstallConfirmBody =>
      'Instalátor restartuje OwnTalk. Vaše konverzace a účty zůstanou uložené.';

  @override
  String get settingsUpdateCheckInstallConfirmAction => 'Nainstalovat';

  @override
  String get settingsUpdateCheckInstallDismiss => 'Teď ne';

  @override
  String get settingsUpdateCheckInstallStarted =>
      'Instaluje se. OwnTalk se zavře a zase otevře.';

  @override
  String get settingsUpdateCheckInstallStartFailed =>
      'Novou verzi se nepodařilo nainstalovat.';

  @override
  String get settingsPushSection => 'Push notifikace';

  @override
  String get settingsNotificationPermission => 'Systémové oprávnění notifikací';

  @override
  String get settingsNotificationPermissionGranted => 'Uděleno';

  @override
  String get settingsNotificationPermissionDenied => 'Zamítnuto';

  @override
  String get settingsNotificationPermissionNotDetermined => 'Zatím nevyžádáno';

  @override
  String get settingsNotificationPermissionChecking => 'Kontrola…';

  @override
  String get settingsNotificationPermissionRequest => 'Povolit';

  @override
  String get settingsNotificationPermissionFailed =>
      'O oprávnění notifikací se nepodařilo požádat.';

  @override
  String get settingsPushTransportProxy => 'Proxy aplikace';

  @override
  String get settingsPushTransportProxySubtitle =>
      'Notifikace jdou stejnou cestou jako na iOS, přes vlastní službu této aplikace.';

  @override
  String get settingsPushTransportWebPush => 'Web Push (záložní)';

  @override
  String get settingsPushTransportWebPushSubtitle =>
      'Vede přes veřejnou bránu UnifiedPush. Použijte, když proxy dělá potíže.';

  @override
  String get settingsPushTransportSwitchFailed =>
      'Přepnutí se nepovedlo. Platí dál původní registrace.';

  @override
  String get settingsDiagnosticsSection => 'Diagnostika';

  @override
  String get settingsOpenDiagnostics => 'Lokální diagnostika';

  @override
  String get settingsOpenDiagnosticsSubtitle => 'Lokální stav aktivního účtu';

  @override
  String get diagnosticsTitle => 'Lokální diagnostika';

  @override
  String get diagnosticsRefresh => 'Načíst znovu';

  @override
  String get diagnosticsLoading => 'Čtu, co je uloženo v tomto zařízení…';

  @override
  String get diagnosticsLoadFailed => 'Lokální stav se nepodařilo načíst.';

  @override
  String get diagnosticsAppSection => 'Aplikace';

  @override
  String get diagnosticsLicenses => 'Licence otevřeného softwaru';

  @override
  String get diagnosticsLicensesSubtitle =>
      'Licence knihoven, ze kterých je aplikace složená';

  @override
  String get diagnosticsLicensesLegalese =>
      'OwnTalk je svobodný software pod licencí GNU GPL-3.0-or-later. Obsahuje UnifiedPush embedded FCM distributor (LGPL-2.1) jako součást tohoto GPL díla podle LGPL, oddíl 3. Úplný odpovídající zdrojový kód tohoto sestavení dostane každý příjemce na vyžádání od toho, kdo mu sestavení předal.';

  @override
  String get diagnosticsAppVersion => 'Verze';

  @override
  String get diagnosticsAppBuild => 'Sestavení';

  @override
  String get diagnosticsPlatform => 'Platforma';

  @override
  String get diagnosticsDatabaseSection => 'Databáze';

  @override
  String get diagnosticsSchemaVersion => 'Uložená verze schématu';

  @override
  String get diagnosticsExpectedSchemaVersion => 'Očekávaná verze schématu';

  @override
  String get diagnosticsMigrationState => 'Stav migrace';

  @override
  String get diagnosticsMigrationUpToDate => 'Aktuální';

  @override
  String get diagnosticsMigrationUpgradeRequired => 'Vyžaduje migraci';

  @override
  String get diagnosticsMigrationNewerThanApp => 'Novější než aplikace';

  @override
  String get diagnosticsForeignKeyViolations => 'Porušení cizích klíčů';

  @override
  String get diagnosticsConversationRows => 'Konverzace v mezipaměti';

  @override
  String get diagnosticsMessageRows => 'Zprávy v mezipaměti';

  @override
  String get diagnosticsThreadRows => 'Vlákna v mezipaměti';

  @override
  String get diagnosticsTextOutboxRows => 'Texty v odchozí frontě';

  @override
  String get diagnosticsAttachmentOutboxRows => 'Přílohy v odchozí frontě';

  @override
  String get diagnosticsOutboxSection => 'Odchozí fronta';

  @override
  String get diagnosticsOutboxTextTitle => 'Textové zprávy';

  @override
  String get diagnosticsOutboxAttachmentsTitle => 'Přílohy';

  @override
  String get diagnosticsStalledAttachmentsSection => 'Nedokončené přílohy';

  @override
  String get diagnosticsStalledAttachmentsNone => 'Žádná nedokončená příloha';

  @override
  String get diagnosticsStalledAttachmentKindVoice => 'Hlasová zpráva';

  @override
  String get diagnosticsStalledAttachmentKindFile => 'Soubor';

  @override
  String get diagnosticsStalledAttachmentAttempts => 'Pokusů';

  @override
  String get diagnosticsStalledAttachmentAge => 'Stáří';

  @override
  String get diagnosticsStalledAttachmentCancel => 'Zrušit nahrávání';

  @override
  String get diagnosticsStalledAttachmentCancelTitle =>
      'Zrušit toto nahrávání?';

  @override
  String get diagnosticsStalledAttachmentCancelBody =>
      'Příloha se neodešle a její místní kopie se smaže. Vrátit to zpět nejde.';

  @override
  String get diagnosticsStalledAttachmentCancelConfirm => 'Zrušit nahrávání';

  @override
  String get diagnosticsStalledAttachmentCancelDismiss => 'Ponechat';

  @override
  String get diagnosticsStalledAttachmentCancelFailed =>
      'Nahrávání se nepodařilo zrušit.';

  @override
  String get diagnosticsStalledAttachmentLocked =>
      'Už předáno serveru, zrušit nelze';

  @override
  String get diagnosticsOutboxPending => 'Čeká';

  @override
  String get diagnosticsOutboxFailed => 'Selhalo';

  @override
  String get diagnosticsOutboxLastError => 'Poslední chyba';

  @override
  String get diagnosticsSyncSection => 'Synchronizace';

  @override
  String get diagnosticsSyncLastSuccess => 'Poslední úspěšná synchronizace';

  @override
  String get diagnosticsSyncLastError => 'Poslední chyba';

  @override
  String get diagnosticsPushSection => 'Push oznámení';

  @override
  String get diagnosticsPushTransport => 'Cesta oznámení';

  @override
  String get diagnosticsPushTransportProxy => 'Proxy';

  @override
  String get diagnosticsPushTransportWebPush => 'Web Push';

  @override
  String get diagnosticsPushRetryPhase => 'Opakuje se do fáze';

  @override
  String get diagnosticsPushErrorClass => 'Poslední chyba';

  @override
  String get diagnosticsPushProviderToken => 'Token zařízení';

  @override
  String get diagnosticsPushProviderTokenPresent => 'Přijat';

  @override
  String get diagnosticsPushProviderTokenAbsent => 'Nepřijat';

  @override
  String get diagnosticsPushRegistrationRevision => 'Revize registrace';

  @override
  String get diagnosticsPushEffectPending => 'Probíhá krok';

  @override
  String get diagnosticsPushEffectRunning => 'Ano';

  @override
  String get diagnosticsPushProxyNotRunning =>
      'Vybrána proxy, ale v tomto sestavení se nic neregistruje';

  @override
  String get diagnosticsPushPhase => 'Fáze';

  @override
  String get diagnosticsPushGeneration => 'Generace';

  @override
  String get diagnosticsPushNextGeneration => 'Příští generace';

  @override
  String get diagnosticsPushPendingEvents => 'Události ve frontě';

  @override
  String get diagnosticsPushLastReceived => 'Poslední příjem transportu';

  @override
  String get diagnosticsPushLastDecrypted => 'Poslední rozšifrování účtu';

  @override
  String get diagnosticsPushDisplayResult => 'Výsledek oznámení účtu';

  @override
  String get diagnosticsPushTransportError => 'Chyba doručení transportu';

  @override
  String get diagnosticsPushAccountError => 'Chyba doručení účtu';

  @override
  String diagnosticsPushValueAt(String value, String time) {
    return '$value v $time';
  }

  @override
  String get diagnosticsPushPlatformUnsupported =>
      'Na této platformě není k dispozici.';

  @override
  String diagnosticsPushReadFailed(String code) {
    return 'Nepodařilo se načíst ($code).';
  }

  @override
  String get diagnosticsCapabilitiesSection => 'Funkce Talku';

  @override
  String get diagnosticsTalkFeatureCount => 'Nahlášené funkce';

  @override
  String get diagnosticsValueNone => 'Nic';

  @override
  String get diagnosticsValueNever => 'Nikdy';

  @override
  String get diagnosticsValueYes => 'Ano';

  @override
  String get diagnosticsValueNo => 'Ne';

  @override
  String get profileTitle => 'Profil a stav';

  @override
  String get profileUserIdLabel => 'ID uživatele';

  @override
  String get profileEmailLabel => 'E-mail';

  @override
  String get profileServerLabel => 'Server';

  @override
  String get profileStatusSection => 'Dostupnost';

  @override
  String get profileStatusUnavailable =>
      'Server neuvádí podporu kompatibilního uživatelského stavu.';

  @override
  String get profileStatusOnline => 'Online';

  @override
  String get profileStatusAway => 'Pryč';

  @override
  String get profileStatusBusy => 'Nemám čas';

  @override
  String get profileStatusDoNotDisturb => 'Nerušit';

  @override
  String get profileStatusInvisible => 'Skrytý stav';

  @override
  String get profileStatusOffline => 'Offline';

  @override
  String get profileStatusIconLabel => 'Emoji stavu';

  @override
  String get profileStatusIconHelp =>
      'Použijte jedno emoji podporované serverem.';

  @override
  String get profileStatusMessageLabel => 'Zpráva stavu';

  @override
  String get textAttachmentTruncated =>
      'Zobrazen je jen začátek. Zbytek si přečtete v otevřeném souboru.';

  @override
  String get messagePinUntilTitle => 'Připnout do';

  @override
  String get messagePinUntilForever => 'Dokud to někdo neodepne';

  @override
  String get messagePinUntilHour => 'Na hodinu';

  @override
  String get messagePinUntilTomorrow => 'Do zítřejšího rána';

  @override
  String get messagePinUntilWeek => 'Na týden';

  @override
  String get messagePinExpiryInThePast => 'Ten okamžik už minul.';

  @override
  String get pinConversationToLauncher => 'Připnout na plochu';

  @override
  String get pinConversationRequested => 'Launcher dostal žádost o připnutí.';

  @override
  String get pinConversationRefused => 'Tenhle launcher zástupce nepřijal.';

  @override
  String get profileAbsenceTitle => 'Nepřítomnost';

  @override
  String get profileAbsenceNone => 'Nepřítomnost není nastavená.';

  @override
  String profileAbsenceRange(String first, String last) {
    return '$first až $last';
  }

  @override
  String profileAbsenceReplacement(String name) {
    return 'Zastupuje: $name';
  }

  @override
  String get profileAbsenceSet => 'Nastavit nepřítomnost';

  @override
  String get profileAbsenceEdit => 'Upravit nepřítomnost';

  @override
  String get profileAbsenceClear => 'Zrušit nepřítomnost';

  @override
  String get profileAbsenceDays => 'Dny';

  @override
  String get profileAbsenceStatusLabel => 'Krátký stav';

  @override
  String get profileAbsenceMessageLabel => 'Zpráva';

  @override
  String get profileAbsenceReplacementLabel =>
      'Zastupující kolega (jméno účtu)';

  @override
  String get profileAbsenceInvalidRange =>
      'Poslední den nemůže být před prvním.';

  @override
  String get profileStatusSave => 'Uložit stav';

  @override
  String get profileStatusClear => 'Smazat zprávu';

  @override
  String get profileStatusExpiryLabel => 'Vymazat stav';

  @override
  String get profileStatusExpiryNever => 'Nikdy';

  @override
  String get profileStatusExpiryHalfHour => 'Za 30 minut';

  @override
  String get profileStatusExpiryHour => 'Za hodinu';

  @override
  String get profileStatusExpiryFourHours => 'Za 4 hodiny';

  @override
  String get profileStatusExpiryToday => 'Dnes';

  @override
  String get profileStatusExpiryWeek => 'Tento týden';

  @override
  String get profileStatusSaved => 'Stav byl aktualizován.';

  @override
  String get profileErrorAccountMissing => 'Tento účet už není dostupný.';

  @override
  String get profileErrorReauth =>
      'Pro zobrazení nebo změnu profilu se přihlaste znovu.';

  @override
  String get profileErrorForbidden => 'Server tuto akci s profilem nepovolil.';

  @override
  String get profileErrorRateLimited =>
      'Příliš mnoho požadavků. Zkuste to za chvíli.';

  @override
  String get profileErrorUnavailable => 'Služba profilu je dočasně nedostupná.';

  @override
  String get profileErrorNetwork => 'Server je nedostupný.';

  @override
  String get profileErrorInvalidInput =>
      'Použijte nejvýše 80 znaků zprávy a jedno emoji stavu.';

  @override
  String get profileErrorInvalidResponse =>
      'Server poslal neočekávanou odpověď profilu.';

  @override
  String get conversationActionsTitle => 'Akce konverzace';

  @override
  String get conversationActionMarkUnread => 'Označit jako nepřečtené';

  @override
  String get conversationActionArchive => 'Archivovat konverzaci';

  @override
  String get conversationActionUnarchive => 'Zrušit archivaci konverzace';

  @override
  String get conversationFiltersLabel => 'Filtry konverzací';

  @override
  String get conversationFilterUnread => 'Nepřečtené';

  @override
  String get conversationFilterMentions => 'Zmínky';

  @override
  String get conversationFilterArchived => 'Archivované';

  @override
  String get conversationFilterNoResults => 'Žádné odpovídající konverzace';

  @override
  String get conversationFilterNoResultsBody =>
      'Změňte nebo zrušte filtr a zobrazí se další konverzace.';

  @override
  String conversationArchivedSectionShow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Archivováno ($count)',
      few: 'Archivováno ($count)',
      one: 'Archivováno (1)',
    );
    return '$_temp0';
  }

  @override
  String get conversationArchivedSectionHide => 'Zpět na konverzace';

  @override
  String get conversationActionErrorGeneric =>
      'Akci se nepodařilo dokončit. Zkuste to prosím znovu.';

  @override
  String get conversationActionErrorReauth =>
      'Pro tuto změnu se prosím přihlaste znovu.';

  @override
  String get messageActionReply => 'Odpovědět';

  @override
  String get messageActionCopy => 'Kopírovat text';

  @override
  String get messageActionEdit => 'Upravit';

  @override
  String get messageActionDelete => 'Smazat';

  @override
  String get messageActionReact => 'Reagovat';

  @override
  String get copySelection => 'Kopírovat výběr';

  @override
  String get openLink => 'Otevřít odkaz';

  @override
  String get copyLink => 'Kopírovat odkaz';

  @override
  String get openAttachmentFile => 'Otevřít soubor';

  @override
  String get messageCopied => 'Zkopírováno do schránky';

  @override
  String get editMessageTitle => 'Upravit zprávu';

  @override
  String get editMessageSave => 'Uložit';

  @override
  String get deleteMessageConfirmTitle => 'Smazat tuto zprávu?';

  @override
  String get deleteMessageConfirmBody => 'Tuto akci nelze vrátit zpět.';

  @override
  String get reactionPickerMore => 'Další emoji…';

  @override
  String get messageActionUnsupported => 'Tato akce zde není dostupná.';

  @override
  String get messageActionMessageMissing => 'Tato zpráva už není dostupná.';

  @override
  String get searchMessagesTooltip => 'Hledat ve zprávách';

  @override
  String get searchMessagesClear => 'Vymazat hledání';

  @override
  String get searchMessagesTitle => 'Hledat ve zprávách';

  @override
  String searchMessagesInConversation(String conversation) {
    return 'Hledat v $conversation';
  }

  @override
  String get searchInConversation => 'Hledat v konverzaci';

  @override
  String get searchMessagesHint => 'Hledat ve zprávách';

  @override
  String get searchMessagesPrompt => 'Zadejte hledaný text';

  @override
  String get searchMessagesNoResults => 'Nic nenalezeno';

  @override
  String get searchMessagesError => 'Hledání selhalo. Zkuste to znovu.';

  @override
  String get newConversationTitle => 'Nová konverzace';

  @override
  String get newConversationSearchLabel => 'Hledat lidi a skupiny';

  @override
  String get newConversationIdle =>
      'Začněte psát jméno a najděte, s kým chcete chatovat.';

  @override
  String get newConversationEmpty => 'Nenašli se žádní lidé ani skupiny.';

  @override
  String get newConversationNameDialogTitle =>
      'Pojmenujte skupinovou konverzaci';

  @override
  String get newConversationPublicNameDialogTitle =>
      'Pojmenujte veřejnou konverzaci';

  @override
  String get newConversationNameLabel => 'Název konverzace';

  @override
  String get newConversationCreate => 'Vytvořit';

  @override
  String get newConversationCreateGroupAction =>
      'Vytvořit skupinovou konverzaci';

  @override
  String get newConversationCreatePublicAction =>
      'Vytvořit veřejnou konverzaci';

  @override
  String get newConversationPresetLabel => 'Předvolba konverzace';

  @override
  String get roomDetailsPublicPasswordTitle => 'Povolit hosty';

  @override
  String get roomDetailsPublicPasswordRequired =>
      'Před povolením hostů nastavte heslo. Tento server ho vyžaduje.';

  @override
  String get roomDetailsPublicPasswordOptional =>
      'Nepovinné. Nechte prázdné, pokud mají hosté vstupovat bez hesla.';

  @override
  String get roomDetailsPublicPasswordRetained =>
      'Původní heslo je stále uložené. Nechte prázdné pro jeho zachování, nebo zadejte nové heslo.';

  @override
  String get roomDetailsPublicChangeUncertain =>
      'Server tuto změnu nepotvrdil. Před dalším pokusem obnovte nastavení konverzace.';

  @override
  String get newConversationPresetDefault => 'Výchozí nastavení serveru';

  @override
  String get newConversationSettingsSummary => 'Nastavení konverzace';

  @override
  String newConversationForcedSetting(String setting) {
    return '$setting (nastavuje server)';
  }

  @override
  String get newConversationTypeLabel => 'Typ konverzace';

  @override
  String get newConversationTypeGroup => 'Soukromá skupina';

  @override
  String get newConversationTypePublic => 'Veřejná konverzace';

  @override
  String get newConversationPasswordOptional => 'Heslo (nepovinné)';

  @override
  String get newConversationPasswordRequired => 'Heslo (povinné)';

  @override
  String get newConversationPasswordMissing =>
      'Zadejte heslo pro tuto veřejnou konverzaci.';

  @override
  String newConversationPartialInvitations(int count) {
    return 'Konverzace byla vytvořena, ale $count pozvánek se nepodařilo odeslat.';
  }

  @override
  String get newConversationCreationUncertain =>
      'Server nepotvrdil, zda konverzace vznikla. Před dalším pokusem zkontrolujte seznam konverzací.';

  @override
  String get newConversationPolicyChanged =>
      'Nastavení serveru se změnilo. Před vytvořením konverzace zkontrolujte nové nastavení.';

  @override
  String get newConversationPermissionsLabel => 'Oprávnění účastníků';

  @override
  String get newConversationMentionPermissionsLabel =>
      'Kdo může zmínit všechny';

  @override
  String get newConversationRecordingConsentLabel => 'Souhlas s nahráváním';

  @override
  String get newConversationRecordingConsentOptional => 'Není vyžadován';

  @override
  String get newConversationRecordingConsentRequired => 'Povinný';

  @override
  String get newConversationModeratorsOnly => 'Pouze moderátoři';

  @override
  String get newConversationPermissionStartCalls => 'Zahajovat hovory';

  @override
  String get newConversationPermissionJoinCalls => 'Připojovat se k hovorům';

  @override
  String get newConversationPermissionIgnoreLobby => 'Obcházet čekárnu';

  @override
  String get newConversationPermissionAudio => 'Mikrofon';

  @override
  String get newConversationPermissionVideo => 'Kamera';

  @override
  String get newConversationPermissionScreen => 'Sdílení obrazovky';

  @override
  String get newConversationPermissionChat => 'Posílat zprávy';

  @override
  String get newConversationPermissionReact => 'Reagovat na zprávy';

  @override
  String get newConversationPermissionsNone => 'Žádná oprávnění účastníků';

  @override
  String get newConversationDiscoveryLabel => 'Vyhledání konverzace';

  @override
  String get newConversationDiscoveryParticipants => 'Pouze účastníci';

  @override
  String get newConversationDiscoveryUsers => 'Uživatelé serveru';

  @override
  String get newConversationDiscoveryEveryone => 'Kdokoli';

  @override
  String get newConversationErrorAccountMissing =>
      'Tento účet už není dostupný.';

  @override
  String get newConversationErrorCredentialMissing =>
      'Přihlaste se znovu, abyste mohli hledat lidi a skupiny.';

  @override
  String get newConversationErrorInvalidSearchTerm => 'Zadejte hledaný výraz.';

  @override
  String get newConversationErrorRoomNameRequired =>
      'Konverzace potřebuje název.';

  @override
  String get newConversationErrorReauthenticationRequired =>
      'Pro pokračování se přihlaste znovu.';

  @override
  String get newConversationErrorOcsFailure => 'Server požadavek odmítl.';

  @override
  String get newConversationErrorRateLimited =>
      'Příliš mnoho požadavků. Zkuste to za chvíli.';

  @override
  String get newConversationErrorServiceUnavailable =>
      'Server je dočasně nedostupný.';

  @override
  String get newConversationErrorInvalidResponse =>
      'Server poslal neočekávanou odpověď.';

  @override
  String get newConversationErrorNetwork => 'Server je nedostupný.';

  @override
  String get roomDetailsParticipantActionsTooltip => 'Akce s účastníkem';

  @override
  String get roomDetailsPromoteModerator => 'Povýšit na moderátora';

  @override
  String get roomDetailsDemoteModerator => 'Odebrat práva moderátora';

  @override
  String get roomDetailsRemoveParticipant => 'Odebrat z konverzace';

  @override
  String get roomDetailsRemoveDialogTitle => 'Odebrat účastníka?';

  @override
  String roomDetailsRemoveDialogMessage(String name) {
    return '$name ztratí přístup do této konverzace, dokud nedostane novou pozvánku.';
  }

  @override
  String get roomDetailsRemoveDialogConfirm => 'Odebrat';

  @override
  String get roomDetailsParticipantActionRejected =>
      'Server tuto změnu u tohoto účastníka odmítl.';

  @override
  String get roomDetailsDefaultPermissionsAction =>
      'Výchozí oprávnění účastníků';

  @override
  String get roomDetailsDefaultPermissionsHint =>
      'Zvolte, co mohou účastníci dělat, pokud nemají vlastní nastavení.';

  @override
  String get roomDetailsMentionPermissionsAction => 'Kdo může zmínit všechny';

  @override
  String get roomDetailsMentionEveryone => 'Všichni účastníci';

  @override
  String get roomDetailsMentionModerators => 'Pouze moderátoři';

  @override
  String get roomDetailsEditPermissions => 'Upravit oprávnění';

  @override
  String roomDetailsParticipantPermissionsTitle(String name) {
    return 'Oprávnění pro $name';
  }

  @override
  String get roomDetailsPermissionInherit =>
      'Použít výchozí oprávnění konverzace';

  @override
  String get roomDetailsPermissionCustom => 'Použít vlastní oprávnění';

  @override
  String get roomDetailsPermissionManaged => 'Spravuje server';

  @override
  String get roomDetailsPermissionCallsDisabled =>
      'Hovory jsou na serveru vypnuté. Uložená oprávnění hovorů zůstanou zachována.';

  @override
  String get roomDetailsPermissionResetTitle => 'Obnovit vlastní oprávnění?';

  @override
  String get roomDetailsPermissionResetMessage =>
      'Uložení výchozích oprávnění odstraní vlastní nastavení všech účastníků.';

  @override
  String get roomDetailsPermissionResetConfirm => 'Uložit a obnovit';

  @override
  String get roomDetailsPermissionMembershipTitle =>
      'Změnit tohoto člověka na běžného člena?';

  @override
  String get roomDetailsPermissionMembershipMessage =>
      'Uložením se samostatně připojený účastník změní na běžného člena. Vypnutí přístupu hostů ho neodebere.';

  @override
  String get roomDetailsPermissionMembershipConfirm =>
      'Uložit a ponechat člena';

  @override
  String get roomDetailsPermissionChangeRejected =>
      'Server tuto změnu oprávnění odmítl.';

  @override
  String get roomDetailsPermissionPolicyChanged =>
      'Nastavení oprávnění se během úprav změnilo. Zkontrolujte je znovu.';

  @override
  String get callBannerTitle => 'Probíhá hovor';

  @override
  String callBannerRunningFor(String duration) {
    return 'Běží $duration';
  }

  @override
  String get callBannerJoin => 'Připojit se k hovoru';

  @override
  String get callStartAudio => 'Zahájit hovor';

  @override
  String get callStartVideo => 'Zahájit hovor s videem';

  @override
  String get callBannerLeave => 'Opustit hovor';

  @override
  String get callBannerMute => 'Ztlumit mikrofon';

  @override
  String get callBannerUnmute => 'Zapnout mikrofon';

  @override
  String get callBannerSpeakerOn => 'Přepnout na reproduktor';

  @override
  String get callBannerSpeakerOff => 'Přepnout na sluchátko';

  @override
  String get callBannerAudioRoute => 'Zvukový výstup';

  @override
  String get callAudioRouteSpeaker => 'Reproduktor';

  @override
  String get callAudioRouteEarpiece => 'Sluchátko telefonu';

  @override
  String get callAudioRouteBluetooth => 'Bluetooth';

  @override
  String get callAudioRouteWiredHeadset => 'Drátová sluchátka';

  @override
  String get callBannerRaiseHand => 'Zvednout ruku';

  @override
  String get callBannerLowerHand => 'Dát ruku dolů';

  @override
  String get callBannerReact => 'Poslat reakci';

  @override
  String get callBannerOpenCallView => 'Otevřít zobrazení hovoru';

  @override
  String callScreenTitle(int count) {
    return 'Hovor ($count)';
  }

  @override
  String get callScreenEnded => 'Hovor skončil.';

  @override
  String callScreenExpand(String name) {
    return 'Zvětšit video – $name';
  }

  @override
  String get callScreenCollapse => 'Zmenšit video';

  @override
  String get callBannerCameraOn => 'Zapnout kameru';

  @override
  String get callBannerCameraOff => 'Vypnout kameru';

  @override
  String get callBannerCameraDenied =>
      'Přístup ke kameře nebyl povolen. Hovor pokračuje bez videa.';

  @override
  String get callBannerCameraUnavailable =>
      'Kameru se nepodařilo spustit. Hovor pokračuje bez videa.';

  @override
  String get callRingAbsentTitle => 'Není v hovoru';

  @override
  String get callRingAction => 'Zazvonit';

  @override
  String callRingSent(String name) {
    return 'Na účastníka $name bylo zazvoněno';
  }

  @override
  String get callRingNoCall => 'Hovor už skončil.';

  @override
  String callRingFailed(String name) {
    return 'Na účastníka $name se nepodařilo zazvonit.';
  }

  @override
  String callParticipantsTitle(int count) {
    return 'V hovoru ($count)';
  }

  @override
  String get callParticipantsYou => 'Vy';

  @override
  String callScreenSharedBy(String name) {
    return '$name sdílí obrazovku';
  }

  @override
  String get callBannerShareScreen => 'Sdílet obrazovku';

  @override
  String get callBannerStopSharing => 'Ukončit sdílení obrazovky';

  @override
  String get callAttendanceExportAction => 'Exportovat účast';

  @override
  String get callAttendanceExportHint =>
      'Všichni, které server v tomto hovoru zaznamenal, včetně těch, kdo už odešli.';

  @override
  String get callAttendanceExportSaved => 'Účast uložena';

  @override
  String get callAttendanceExportNoCall =>
      'V této konverzaci neběží žádný hovor.';

  @override
  String get callAttendanceExportForbidden =>
      'Účast může exportovat jen moderátor.';

  @override
  String get callAttendanceExportFailed => 'Účast se nepodařilo exportovat.';

  @override
  String get callBannerStartRecording => 'Spustit nahrávání';

  @override
  String get callBannerStopRecording => 'Zastavit nahrávání';

  @override
  String get callParticipantConnected => 'Zvuk je spojený';

  @override
  String get callParticipantConnecting => 'Připojování…';

  @override
  String get callParticipantMuted => 'Ztlumeno';

  @override
  String get callParticipantHandRaised => 'Zvednutá ruka';

  @override
  String get callParticipantNotResponding => 'Neodpovídá';

  @override
  String get callBannerJoining => 'Připojování k hovoru…';

  @override
  String callBannerTransportReady(String transport) {
    return 'Hovor běží přes $transport.';
  }

  @override
  String get callBannerAudioNegotiating => 'Navazování zvuku…';

  @override
  String get callBannerAudioConnected => 'Zvuk je spojený';

  @override
  String get callBannerAudioWaiting => 'Čekání na ostatní účastníky…';

  @override
  String get callBannerMicrophoneDenied =>
      'Mikrofon byl odepřen. Povolte ho v nastavení systému a připojte se znovu.';

  @override
  String get callBannerMicrophoneUnavailable =>
      'Mikrofon se nepodařilo otevřít.';

  @override
  String get callBannerAudioFailed => 'Zvuk hovoru se nepodařilo navázat.';

  @override
  String get callBannerAudioSignalingLost =>
      'Spojení se serverem hovoru se přerušilo, zvuk se zastavil.';

  @override
  String get callBannerMcuUnsupported =>
      'Tento server vede hovory přes centrální přenosový server. K takovému hovoru se aplikace zatím neumí připojit.';

  @override
  String get callBannerJoinFailed => 'Připojení k hovoru se nezdařilo.';

  @override
  String get callBannerEncryptionUnsupported =>
      'Tato aplikace zatím nepodporuje hovory s koncovým šifrováním.';

  @override
  String get callBannerSignalingUnavailable =>
      'Server hovor v této konverzaci neotevřel, připojit se k němu nejde.';

  @override
  String get callBannerTransportChecking => 'Zjišťování, kudy hovor půjde…';

  @override
  String get callBannerTransportUnavailable =>
      'K hovoru se teď nedá připojit. Zkuste to za chvíli.';

  @override
  String get callBannerTransportReauth =>
      'Přihlaste se znovu, abyste se mohli k hovoru připojit.';

  @override
  String get callBannerTransportRoomUnavailable =>
      'Tato konverzace už na serveru není dostupná.';

  @override
  String get callTransportInternal => 'tento Nextcloud';

  @override
  String get callTransportExternalHpb => 'samostatný server pro hovory';

  @override
  String get messageActionNoteToSelf => 'Poslat do Poznámek pro sebe';

  @override
  String get messageActionForward => 'Přeposlat';

  @override
  String get messageActionPrivateReply => 'Odpovědět soukromě';

  @override
  String get privateReplyTitle => 'Soukromá odpověď';

  @override
  String get privateReplyHint => 'Napište odpověď';

  @override
  String get privateReplyExplanation =>
      'Odpověď se odešle do soukromé konverzace s autorem, ne sem.';

  @override
  String get privateReplySend => 'Odeslat';

  @override
  String privateReplySent(String author) {
    return 'Odpověď odeslána do soukromé konverzace s $author';
  }

  @override
  String get privateReplyFailed => 'Soukromou odpověď se nepodařilo odeslat.';

  @override
  String get privateReplyUnsupported => 'Server soukromé odpovědi nepodporuje.';

  @override
  String get forwardMessageTitle => 'Přeposlat do konverzace';

  @override
  String get forwardNoConversations =>
      'Žádná jiná konverzace není k dispozici.';

  @override
  String messageForwarded(String conversation) {
    return 'Zpráva přeposlána do $conversation';
  }

  @override
  String get messageForwardFailed => 'Zprávu se nepodařilo přeposlat.';

  @override
  String get cancelSend => 'Zrušit odeslání';

  @override
  String get outboxCancelAmbiguous =>
      'Zprávu už nelze zrušit, mohla dorazit na server.';

  @override
  String get draftMemoryOnly =>
      'Zprávu se nepodařilo uložit do zařízení. Před zavřením aplikace zkuste odeslání znovu.';

  @override
  String get roomDetailsDeleteAction => 'Smazat konverzaci';

  @override
  String get roomDetailsDeleteDialogTitle => 'Smazat konverzaci?';

  @override
  String get roomDetailsDeleteDialogMessage =>
      'Konverzace i všechny její zprávy se smažou všem účastníkům. Akci nelze vzít zpět.';

  @override
  String get roomDetailsDeleteDialogConfirm => 'Smazat';

  @override
  String get roomDetailsDeleteRejected =>
      'Tuto konverzaci nelze smazat. Soukromou konverzaci lze jen opustit.';

  @override
  String get saveImage => 'Uložit obrázek';

  @override
  String get shareImage => 'Sdílet obrázek';

  @override
  String get copyImage => 'Kopírovat obrázek';

  @override
  String get imageCopying => 'Kopírování obrázku…';

  @override
  String get imageCopied => 'Obrázek byl zkopírován do schránky.';

  @override
  String get imageCopyFailed => 'Obrázek se nepodařilo zkopírovat do schránky.';

  @override
  String get imageSavedToGallery => 'Obrázek byl uložen do galerie.';

  @override
  String get imageSavePermissionDenied =>
      'Uložení vyžaduje přístup do galerie. Povolte ho v nastavení systému a zkuste to znovu.';

  @override
  String get imageSaveOutOfSpace =>
      'V zařízení není dost volného místa pro uložení obrázku.';

  @override
  String get imageSaveFailed => 'Obrázek se nepodařilo uložit.';

  @override
  String get imageShareFailed => 'Obrázek se nepodařilo sdílet.';

  @override
  String get saveAttachment => 'Uložit přílohu';

  @override
  String get shareAttachment => 'Sdílet přílohu';

  @override
  String get attachmentSaved => 'Příloha byla uložena.';

  @override
  String get attachmentSaveFailed => 'Přílohu se nepodařilo uložit.';

  @override
  String get attachmentShareFailed => 'Přílohu se nepodařilo sdílet.';

  @override
  String get attachmentSaveCancelled => 'Ukládání bylo zrušeno.';

  @override
  String get attachmentDownloading => 'Stahování přílohy…';

  @override
  String attachmentDownloadingPercent(Object percent) {
    return 'Stahování přílohy… $percent %';
  }

  @override
  String get attachmentDownloadFailed => 'Přílohu se nepodařilo stáhnout.';

  @override
  String get attachmentReauthenticationRequired =>
      'Pro stažení přílohy se přihlaste znovu.';

  @override
  String get attachmentTooLarge => 'Tato příloha je pro export příliš velká.';

  @override
  String get attachmentInvalid => 'Tato příloha už není platná.';

  @override
  String get attachmentPermissionDenied =>
      'Vybrané umístění nedovoluje tento soubor uložit.';

  @override
  String get attachmentStorageFailed =>
      'Přílohu se nepodařilo zapsat do vybraného umístění.';

  @override
  String get jumpToOriginalMessage => 'Zobrazit původní zprávu';

  @override
  String get jumpToMessageNotFound =>
      'Tato zpráva už v konverzaci není dostupná.';

  @override
  String get jumpToMessageConversationMissing =>
      'Tato konverzace není v zařízení dostupná.';

  @override
  String get searchMessagesErrorAccountMissing =>
      'Tento účet už není dostupný.';

  @override
  String get searchMessagesErrorCredentialMissing =>
      'Pro hledání ve zprávách se přihlaste znovu.';

  @override
  String get searchMessagesErrorReauthentication =>
      'Vaše přihlášení vypršelo. Přihlaste se znovu.';

  @override
  String get searchMessagesErrorProviderMissing =>
      'Tento server hledání ve zprávách nenabízí.';

  @override
  String get searchMessagesErrorTransient =>
      'Server je vytížený. Zkuste to za chvíli.';

  @override
  String get searchMessagesErrorServer => 'Server hledání odmítl.';

  @override
  String get searchMessagesErrorInvalidResponse =>
      'Server poslal odpověď hledání, které aplikace nerozumí.';

  @override
  String get searchMessagesErrorNetwork => 'Server je nedostupný.';

  @override
  String get addAttachment => 'Přidat přílohu';

  @override
  String get attachFromGallery => 'Vybrat obrázek';

  @override
  String get attachFromCamera => 'Vyfotit';

  @override
  String get attachFromFile => 'Vybrat soubor';

  @override
  String get attachmentCameraDenied =>
      'Focení vyžaduje přístup ke kameře. Povolte ho v nastavení systému a zkuste to znovu.';

  @override
  String get attachmentCameraUnavailable =>
      'Toto zařízení nemá dostupný fotoaparát.';

  @override
  String get attachmentGalleryDenied =>
      'Výběr obrázku vyžaduje přístup ke galerii. Povolte ho v nastavení systému a zkuste to znovu.';

  @override
  String get attachmentGalleryUnavailable =>
      'Knihovna fotek není na tomto zařízení dostupná.';

  @override
  String get attachmentTypeUnsupported =>
      'Tento typ souboru sem nelze připojit.';

  @override
  String get pauseVoiceRecording => 'Pozastavit nahrávání';

  @override
  String get resumeVoiceRecording => 'Pokračovat v nahrávání';

  @override
  String get voiceRecordingLevel => 'Hlasitost nahrávání';

  @override
  String get voicePauseFailed => 'Nahrávání se nepodařilo pozastavit.';

  @override
  String get pauseVoiceMessage => 'Pozastavit hlasovou zprávu';

  @override
  String get voiceMessagePosition => 'Pozice přehrávání';

  @override
  String voiceMessageProgress(String position, String duration) {
    return '$position z $duration';
  }

  @override
  String get settingsRemoveAccount => 'Odebrat účet';

  @override
  String get settingsRemoveAccountDialogTitle => 'Odebrat tento účet?';

  @override
  String settingsRemoveAccountDialogMessage(
    Object loginName,
    Object serverUrl,
  ) {
    return 'Účet $loginName na $serverUrl bude z tohoto zařízení odebrán. Smažou se jeho konverzace, zprávy, rozepsané texty, čekající nahrávání, uložené náhledy i hlasové zprávy a uložené heslo. Aplikační heslo se odvolá na serveru.';
  }

  @override
  String get settingsRemoveAccountDialogConfirm => 'Odebrat';

  @override
  String get settingsRemoveAccountDone => 'Účet byl odebrán.';

  @override
  String get settingsRemoveAccountDoneNotRevoked =>
      'Účet byl z tohoto zařízení odebrán, ale server nepotvrdil odvolání aplikačního hesla. Aplikace to po připojení k serveru ještě nějakou dobu zkouší znovu; můžete ho také odvolat sami na serveru v Nastavení, Zabezpečení.';

  @override
  String get roomDetailsGuestsLabel => 'Hosté';

  @override
  String get roomDetailsGuestsAllowed => 'Připojí se každý, kdo má odkaz';

  @override
  String get roomDetailsGuestsBlocked => 'Jen pozvaní lidé';

  @override
  String get roomDetailsGuestsCloseDialogTitle => 'Zakázat hosty?';

  @override
  String get roomDetailsGuestsCloseDialogMessage =>
      'Odkaz přestane fungovat a hosté, kteří přes něj přišli, ztratí přístup. Pozvaných účastníků se to netýká.';

  @override
  String get roomDetailsGuestsCloseDialogConfirm => 'Zakázat hosty';

  @override
  String get roomDetailsInviteLinkAction => 'Sdílet odkaz pro hosty';

  @override
  String get roomDetailsInviteLinkSubtitle =>
      'Kdo má tento odkaz, připojí se jako host';

  @override
  String get roomDetailsInviteLinkShareSubject => 'Připojte se do konverzace';

  @override
  String get roomDetailsPasswordLabel => 'Heslo';

  @override
  String get roomDetailsPasswordSet => 'Hosté potřebují heslo';

  @override
  String get roomDetailsPasswordUnset => 'Bez hesla';

  @override
  String get roomDetailsPasswordDialogTitle => 'Heslo pro hosty';

  @override
  String get roomDetailsPasswordFieldLabel => 'Nové heslo';

  @override
  String get roomDetailsPasswordShow => 'Zobrazit heslo';

  @override
  String get roomDetailsPasswordHide => 'Skrýt heslo';

  @override
  String get roomDetailsPasswordRemoveAction => 'Odebrat heslo';

  @override
  String get roomDetailsPasswordRemoveDialogTitle => 'Zrušit heslo?';

  @override
  String get roomDetailsPasswordRemoveDialogMessage =>
      'Kdokoli s odkazem se pak připojí bez hesla.';

  @override
  String get roomDetailsPasswordRemoveDialogConfirm => 'Odebrat heslo';

  @override
  String get roomDetailsPasswordRejected => 'Server toto heslo odmítl.';

  @override
  String get roomDetailsLobbyLabel => 'Čekárna';

  @override
  String get roomDetailsBreakoutLabel => 'Oddělené místnosti';

  @override
  String get roomDetailsBreakoutNotConfigured => 'Zatím žádné';

  @override
  String get roomDetailsBreakoutStopped => 'Vytvořené, nespuštěné';

  @override
  String get roomDetailsBreakoutStarted => 'Spuštěné';

  @override
  String roomDetailsBreakoutAssistanceRequested(String rooms) {
    return 'Spuštěné — $rooms žádá moderátora';
  }

  @override
  String get roomDetailsBreakoutCreate => 'Vytvořit oddělené místnosti';

  @override
  String get roomDetailsBreakoutCreateDialogTitle =>
      'Kolik oddělených místností?';

  @override
  String get roomDetailsBreakoutFewer => 'O místnost méně';

  @override
  String get roomDetailsBreakoutMore => 'O místnost více';

  @override
  String get roomDetailsBreakoutModeAutomatic => 'Rozdělit všechny rovnoměrně';

  @override
  String get roomDetailsBreakoutModeManual => 'Přiřadit lidi ručně';

  @override
  String get roomDetailsBreakoutModeFree => 'Nechat lidi vybrat si místnost';

  @override
  String get roomDetailsBreakoutAssignTitle => 'Kdo kam patří';

  @override
  String roomDetailsBreakoutAssignRoom(int number) {
    return 'Místnost $number';
  }

  @override
  String get roomDetailsBreakoutAssignUnassigned => 'Bez přiřazení';

  @override
  String get roomDetailsBreakoutAssignConfirm => 'Vytvořit';

  @override
  String get roomDetailsBreakoutSwitch => 'Přejít do jiné místnosti';

  @override
  String get roomDetailsBreakoutSwitchTitle => 'Do které místnosti?';

  @override
  String get roomDetailsBreakoutSwitchEmpty =>
      'Žádná oddělená místnost teď není otevřená.';

  @override
  String roomDetailsBreakoutSwitched(String name) {
    return 'Jste teď v místnosti $name.';
  }

  @override
  String get roomDetailsBreakoutStart => 'Spustit oddělené místnosti';

  @override
  String get roomDetailsBreakoutStop => 'Ukončit oddělené místnosti';

  @override
  String get roomDetailsBreakoutBroadcast =>
      'Zpráva do všech oddělených místností';

  @override
  String get roomDetailsBreakoutBroadcastHint =>
      'Jedna zpráva, odeslaná do každé oddělené místnosti';

  @override
  String get roomDetailsBreakoutBroadcastSend => 'Odeslat';

  @override
  String get roomDetailsBreakoutRemove => 'Odstranit oddělené místnosti';

  @override
  String get roomDetailsBreakoutRemoveDialogTitle =>
      'Odstranit oddělené místnosti?';

  @override
  String get roomDetailsBreakoutRemoveDialogMessage =>
      'Oddělené místnosti i jejich chaty se smažou. Hlavní konverzace zůstane.';

  @override
  String get roomDetailsBreakoutRemoveDialogConfirm => 'Odstranit';

  @override
  String get roomDetailsBreakoutRequestAssistance =>
      'Požádat moderátora, aby přišel';

  @override
  String get roomDetailsBreakoutWithdrawAssistance =>
      'Stáhnout žádost o moderátora';

  @override
  String get roomDetailsLobbyOff => 'Zapojit se může každý';

  @override
  String get roomDetailsLobbyOn => 'Zapojit se mohou jen moderátoři';

  @override
  String roomDetailsLobbyOnUntil(String time) {
    return 'Jen moderátoři do $time';
  }

  @override
  String get roomDetailsLobbyDialogTitle => 'Zapnout čekárnu';

  @override
  String get roomDetailsLobbyDialogMessage =>
      'Dokud čekárna běží, mohou číst, psát a volat jen moderátoři. Vyberte, kdy se má otevřít, nebo ji nechte otevřít ručně.';

  @override
  String get roomDetailsLobbyTimerNone => 'Bez konce';

  @override
  String get roomDetailsLobbyTimerPick => 'Vybrat datum a čas';

  @override
  String get roomDetailsLobbyDialogConfirm => 'Zapnout čekárnu';

  @override
  String get roomDetailsSipLabel => 'Telefonické a SIP připojení';

  @override
  String get roomDetailsSipDisabled => 'Vypnuto';

  @override
  String get roomDetailsSipWithPin => 'Zapnuto s osobním PINem';

  @override
  String get roomDetailsSipWithoutPin => 'Zapnuto bez PINu';

  @override
  String get roomDetailsSipDialogTitle => 'Telefonické a SIP připojení';

  @override
  String get roomDetailsSipNotConfigured =>
      'SIP připojení není na tomto serveru nastavené.';

  @override
  String get roomDetailsSipDialInHeader => 'Údaje pro telefonické připojení';

  @override
  String get roomDetailsSipInstructionsLoadError =>
      'Pokyny pro telefonické připojení se nepodařilo načíst.';

  @override
  String get roomDetailsSipInstructionsUnavailable =>
      'Server neposkytl pokyny pro telefonické připojení.';

  @override
  String get roomDetailsSipMeetingId => 'ID schůzky';

  @override
  String get roomDetailsSipPersonalPin => 'Váš PIN';

  @override
  String get roomDetailsSipPinUnavailable => 'Server zatím váš PIN neposkytl.';

  @override
  String get roomDetailsMeetingAction => 'Naplánovat schůzku';

  @override
  String get roomDetailsMeetingHint => 'Založí událost a pozve účastníky';

  @override
  String get roomDetailsMeetingCalendarLabel => 'Kalendář';

  @override
  String get roomDetailsMeetingTitleLabel => 'Název';

  @override
  String get roomDetailsMeetingStartLabel => 'Začátek';

  @override
  String get roomDetailsMeetingDurationLabel => 'Trvání';

  @override
  String get roomDetailsMeetingConfirm => 'Naplánovat';

  @override
  String get roomDetailsMeetingScheduled => 'Schůzka je v kalendáři';

  @override
  String get roomDetailsMeetingNoCalendars =>
      'Tento účet nemá kalendář, kam zapsat.';

  @override
  String get roomDetailsMeetingCalendarRefused =>
      'Tento kalendář schůzku nepřijal. Zkuste jiný.';

  @override
  String get roomDetailsMeetingNoEmail =>
      'Váš účet nemá e-mailovou adresu, takže nelze nikoho pozvat.';

  @override
  String get roomDetailsMeetingStartInThePast =>
      'Zvolte okamžik v budoucnosti.';

  @override
  String get roomDetailsMeetingEndBeforeStart =>
      'Schůzka musí skončit až po začátku.';

  @override
  String get roomDetailsMeetingFailed => 'Schůzku se nepodařilo naplánovat.';

  @override
  String get roomDetailsMeetingAmbiguous =>
      'Odpověď nedorazila. Než to zkusíte znovu, podívejte se do kalendáře — druhý pokus by všechny pozval podruhé.';

  @override
  String roomDetailsMeetingDurationMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minut',
      few: '$minutes minuty',
      one: '1 minuta',
    );
    return '$_temp0';
  }

  @override
  String get roomDetailsUnbindAction => 'Zachovat konverzaci';

  @override
  String get roomDetailsUnbindHint =>
      'Odpojí ji od události, pro kterou vznikla, takže zůstane i potom';

  @override
  String get roomDetailsUnbindConfirm =>
      'Konverzace zůstane i poté, co událost, ke které patří, zmizí. Odsud to nejde vzít zpět.';

  @override
  String get roomDetailsUnbindDone => 'Konverzace teď stojí samostatně';

  @override
  String get roomDetailsUnbindKeptAsPhoneRoom =>
      'Konverzace je zachována jako trvalá telefonní místnost';

  @override
  String get roomDetailsListableLabel => 'Kdo konverzaci najde';

  @override
  String get roomDetailsListableParticipants => 'Jen její účastníci';

  @override
  String get roomDetailsListableRegular => 'Kdokoli s účtem';

  @override
  String get roomDetailsListableEveryone => 'Všichni včetně hostovských účtů';

  @override
  String get roomDetailsReadOnlyToggleLabel => 'Jen ke čtení';

  @override
  String get roomDetailsReadOnlyToggleOn => 'Nikdo nemůže psát ani volat';

  @override
  String get roomDetailsReadOnlyToggleOff => 'Psát může každý';

  @override
  String get roomDetailsReadOnlyDialogTitle => 'Uzamknout konverzaci?';

  @override
  String get roomDetailsReadOnlyDialogMessage =>
      'Nikdo nebude moci poslat zprávu ani zahájit hovor, dokud ji moderátor zase neodemkne.';

  @override
  String get roomDetailsReadOnlyDialogConfirm => 'Uzamknout';

  @override
  String get roomDetailsAvatarAction => 'Obrázek konverzace';

  @override
  String get roomDetailsAvatarDialogTitle => 'Obrázek konverzace';

  @override
  String get roomDetailsAvatarDialogMessage =>
      'Vyberte emoji, které bude sloužit jako obrázek konverzace.';

  @override
  String get roomDetailsAvatarSetAction => 'Použít toto emoji';

  @override
  String get roomDetailsAvatarColorLabel => 'Barva pozadí';

  @override
  String get roomDetailsAvatarColorDefault =>
      'Podle světlého nebo tmavého režimu';

  @override
  String get roomDetailsChatBackgroundAction => 'Pozadí konverzace';

  @override
  String roomDetailsAvatarColorSemantics(String color) {
    return 'Barva $color';
  }

  @override
  String get roomDetailsAvatarRemoveAction => 'Odebrat obrázek';

  @override
  String roomDetailsAvatarEmojiSemantics(String emoji) {
    return 'Emoji $emoji';
  }

  @override
  String get roomDetailsBanParticipant => 'Zabanovat v konverzaci';

  @override
  String get roomDetailsBanDialogTitle => 'Zabanovat účastníka?';

  @override
  String roomDetailsBanDialogMessage(String name) {
    return '$name ztratí přístup do konverzace a nepřipojí se zpět, dokud ban nezrušíte.';
  }

  @override
  String get roomDetailsBanNoteLabel => 'Důvod (uvidí ho jen moderátoři)';

  @override
  String get roomDetailsBanDialogConfirm => 'Zabanovat';

  @override
  String get roomDetailsBansAction => 'Zabanovaní účastníci';

  @override
  String get roomDetailsBansDialogTitle => 'Zabanovaní účastníci';

  @override
  String get roomDetailsBansEmpty => 'Nikdo není zabanovaný.';

  @override
  String get roomDetailsBansLoadError =>
      'Seznam zabanovaných účastníků se nepodařilo načíst.';

  @override
  String get roomDetailsUnbanAction => 'Zrušit ban';

  @override
  String get roomDetailsBanRejected => 'Server tento ban odmítl.';

  @override
  String get roomDetailsClearHistoryAction => 'Vymazat historii konverzace';

  @override
  String get roomDetailsClearHistoryDialogTitle =>
      'Vymazat historii konverzace?';

  @override
  String get roomDetailsClearHistoryDialogMessage =>
      'Tímto trvale smažete zprávy a vlákna všem v této konverzaci. Akci nelze vrátit zpět.';

  @override
  String get roomDetailsClearHistoryConfirm => 'Vymazat historii';

  @override
  String get roomDetailsClearHistorySucceeded =>
      'Historie konverzace byla vymazána.';

  @override
  String get roomDetailsClearHistoryExternalCopiesWarning =>
      'Historie konverzace zde byla vymazána. Externí služby mohou stále uchovávat kopie.';

  @override
  String get roomDetailsClearHistoryRefreshFailed =>
      'Historie konverzace byla vymazána, ale aktuální stav se zatím nepodařilo načíst. Pro obnovení konverzaci znovu otevřete.';

  @override
  String get roomDetailsEmailInvitationsAction =>
      'Pozvat e-mailem ze souboru CSV';

  @override
  String get roomDetailsEmailInvitationsFileTypeLabel => 'Soubor CSV';

  @override
  String roomDetailsEmailInvitationsFileTooLarge(int limit) {
    return 'Tento soubor je větší než $limit kB. Rozdělte seznam a importujte ho po částech.';
  }

  @override
  String get roomDetailsEmailInvitationsFileUnreadable =>
      'Tento soubor se nepodařilo přečíst.';

  @override
  String get roomDetailsEmailInvitationsPreviewTitle => 'Náhled importu';

  @override
  String get roomDetailsEmailInvitationsPreviewNothingSent =>
      'Zatím se nic neodeslalo. Toto je pouze náhled toho, co server v souboru našel.';

  @override
  String roomDetailsEmailInvitationsPreviewInvites(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bude pozváno $count adres',
      few: 'Budou pozvány $count adresy',
      one: 'Bude pozvána 1 adresa',
      zero: 'Žádná nová adresa k pozvání',
    );
    return '$_temp0';
  }

  @override
  String roomDetailsEmailInvitationsPreviewDuplicates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count adres je už pozvaných nebo se opakuje',
      few: '$count adresy jsou už pozvané nebo se opakují',
      one: '1 adresa je už pozvaná nebo se opakuje',
      zero: 'Žádný duplikát',
    );
    return '$_temp0';
  }

  @override
  String get roomDetailsEmailInvitationsSendConfirm => 'Odeslat pozvánky';

  @override
  String roomDetailsEmailInvitationsSent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bylo odesláno $count pozvánek.',
      few: 'Byly odeslány $count pozvánky.',
      one: 'Byla odeslána 1 pozvánka.',
    );
    return '$_temp0';
  }

  @override
  String roomDetailsEmailInvitationsInvalidRows(String lines) {
    return 'Server soubor odmítl a nic neimportoval. Neplatné řádky: $lines.';
  }

  @override
  String get roomDetailsEmailInvitationsFileRejected =>
      'Server tento soubor nepřečetl. První řádek musí být hlavička se sloupcem „email“.';

  @override
  String get roomDetailsEmailInvitationsUncertain =>
      'Spojení se přerušilo během odesílání pozvánek, takže není jisté, zda odešly. Než to zkusíte znovu, zkontrolujte seznam účastníků — nic se automaticky neopakovalo.';

  @override
  String get roomDetailsResendInvitationsAction =>
      'Znovu odeslat e-mailové pozvánky';

  @override
  String get roomDetailsResendInvitationsDialogTitle =>
      'Odeslat e-mailové pozvánky znovu?';

  @override
  String get roomDetailsResendInvitationsDialogMessage =>
      'Každý e-mailový účastník této konverzace dostane svou pozvánku znovu.';

  @override
  String get roomDetailsResendInvitationsConfirm => 'Odeslat znovu';

  @override
  String get roomDetailsResendInvitationsSent =>
      'Pozvánky byly odeslány znovu.';

  @override
  String get roomDetailsResendInvitation => 'Znovu odeslat pozvánku';

  @override
  String get roomDetailsResendInvitationSent => 'Pozvánka byla odeslána znovu.';

  @override
  String get roomDetailsConversationTagsAction => 'Štítky konverzace';

  @override
  String roomDetailsConversationTagsSelectedCount(int count) {
    return 'Vybráno: $count';
  }

  @override
  String get roomDetailsConversationTagsDialogTitle => 'Štítky konverzace';

  @override
  String get roomDetailsConversationTagsDialogHint =>
      'Vyberte štítky, podle kterých bude tato konverzace uspořádaná ve vašem účtu.';

  @override
  String get roomDetailsConversationTagsEmpty =>
      'Než zde štítek přiřadíte, vytvořte si vlastní štítek v Nextcloud Talk.';

  @override
  String get roomDetailsConversationTagsSave => 'Uložit štítky';

  @override
  String get roomDetailsConversationTagsSaved =>
      'Štítky konverzace byly aktualizovány.';

  @override
  String get roomDetailsConversationTagsUnsupported =>
      'Tento server už štítky konverzací nepodporuje.';

  @override
  String get roomDetailsAvatarPickImage => 'Vybrat obrázek';

  @override
  String get roomDetailsAvatarTypeRejected =>
      'Jako obrázek konverzace projde jen čtvercový PNG nebo JPEG.';

  @override
  String get roomDetailsAvatarTooLarge => 'Tento obrázek je příliš velký.';

  @override
  String get roomDetailsAvatarRejected => 'Server tento obrázek nepřijal.';

  @override
  String get messageActionPin => 'Připnout zprávu';

  @override
  String get messageActionUnpin => 'Odepnout zprávu';

  @override
  String get messagePinned => 'Zpráva připnuta';

  @override
  String get messageUnpinned => 'Zpráva odepnuta';

  @override
  String get pinnedMessageLabel => 'Připnutá zpráva';

  @override
  String pinnedMessageUntil(String moment) {
    return 'Připnuto do $moment';
  }

  @override
  String get pinnedMessageOpen => 'Zobrazit připnutou zprávu';

  @override
  String get pinnedMessageHide => 'Skrýt pro mě';

  @override
  String get messageActionRemind => 'Připomenout';

  @override
  String get reminderTitle => 'Připomenout tuto zprávu';

  @override
  String get reminderLaterToday => 'Později dnes';

  @override
  String get reminderTomorrow => 'Zítra ráno';

  @override
  String get reminderThisWeekend => 'O víkendu';

  @override
  String get reminderNextWeek => 'Příští týden';

  @override
  String get reminderCustom => 'Vybrat datum a čas';

  @override
  String get reminderRemove => 'Zrušit připomenutí';

  @override
  String reminderSet(String time) {
    return 'Připomenutí nastaveno na $time';
  }

  @override
  String get reminderRemoved => 'Připomenutí zrušeno';

  @override
  String reminderExisting(String time) {
    return 'Připomenutí nastaveno na $time';
  }

  @override
  String get scheduleMessage => 'Odeslat později';

  @override
  String get scheduleMessageTitle => 'Odeslat tuto zprávu později';

  @override
  String scheduleMessageSet(String time) {
    return 'Zpráva naplánována na $time';
  }

  @override
  String get scheduledMessagesTitle => 'Naplánované zprávy';

  @override
  String get scheduledMessagesOpen => 'Naplánované zprávy';

  @override
  String get scheduledMessagesEmpty =>
      'V této konverzaci není nic naplánováno.';

  @override
  String get scheduledMessageDelete => 'Smazat naplánovanou zprávu';

  @override
  String get scheduledMessageDeleted => 'Naplánovaná zpráva smazána';

  @override
  String get scheduleTimeInPast => 'Vyberte čas v budoucnosti.';

  @override
  String get roomDetailsSharedItemsAction => 'Sdílené položky';

  @override
  String get sharedItemsTitle => 'Sdílené položky';

  @override
  String get sharedItemsEmpty => 'V této kategorii zatím není nic sdíleného.';

  @override
  String get sharedItemsLoadMore => 'Načíst další';

  @override
  String get sharedItemsCategoryAudio => 'Zvuk';

  @override
  String get sharedItemsCategoryDeckCards => 'Karty Deck';

  @override
  String get sharedItemsCategoryFiles => 'Soubory';

  @override
  String get sharedItemsCategoryLocations => 'Polohy';

  @override
  String get sharedItemsCategoryMedia => 'Média';

  @override
  String get sharedItemsCategoryOther => 'Ostatní';

  @override
  String get sharedItemsCategoryPinned => 'Připnuté';

  @override
  String get sharedItemsCategoryPolls => 'Ankety';

  @override
  String get sharedItemsCategoryRecordings => 'Nahrávky';

  @override
  String get sharedItemsCategoryVoice => 'Hlasové zprávy';

  @override
  String get sharedItemsUnsupported =>
      'Sdílené položky nejsou pro tuto konverzaci dostupné.';

  @override
  String get sharedItemsLobbyRestricted =>
      'Sdílené položky jsou skryté, dokud čekáte v čekárně.';

  @override
  String get sharedItemsInvalidResponse =>
      'Server poslal neplatnou odpověď sdílených položek.';

  @override
  String get messageActionTranslate => 'Přeložit';

  @override
  String get translationTitle => 'Přeložit zprávu';

  @override
  String get translationFrom => 'Přeložit z';

  @override
  String get translationTo => 'Přeložit do';

  @override
  String get translationDetectLanguage => 'Rozpoznat jazyk';

  @override
  String get translationAction => 'Přeložit';

  @override
  String get translationAiNotice =>
      'Překlad vytvořila AI a může obsahovat chyby.';

  @override
  String get translationCopy => 'Zkopírovat přeložený text';

  @override
  String get translationCopied => 'Překlad zkopírován do schránky';

  @override
  String get translationCopyFailed => 'Překlad se nepodařilo zkopírovat.';

  @override
  String get translationUnavailable =>
      'Překlad zpráv není na tomto serveru dostupný.';

  @override
  String get translationInvalidInput =>
      'Tuto zprávu nebo zvolenou kombinaci jazyků nelze přeložit.';

  @override
  String get translationInvalidResponse =>
      'Server poslal neplatnou odpověď překladu.';

  @override
  String get pollCreateTitle => 'Vytvořit anketu';

  @override
  String get pollCreated => 'Anketa vytvořena';

  @override
  String get pollCreateAction => 'Vytvořit';

  @override
  String get pollVoteAction => 'Hlasovat';

  @override
  String get pollQuestion => 'Otázka';

  @override
  String get pollQuestionRequired => 'Zadejte otázku.';

  @override
  String pollOption(int number) {
    return 'Možnost $number';
  }

  @override
  String get pollOptionRequired => 'Zadejte možnost.';

  @override
  String get pollAddOption => 'Přidat možnost';

  @override
  String get pollRemoveOption => 'Odebrat možnost';

  @override
  String get pollMultipleAnswers => 'Povolit více odpovědí';

  @override
  String get pollHiddenResults => 'Skrýt výsledky do ukončení ankety';

  @override
  String get pollSelectOption => 'Vyberte alespoň jednu možnost.';

  @override
  String get pollUnsupported => 'Ankety nejsou v této konverzaci dostupné.';

  @override
  String get pollPermissionDenied =>
      'V této anketě nemůžete vytvářet ani hlasovat.';

  @override
  String get pollRateLimited =>
      'Příliš mnoho požadavků na anketu. Zkuste to později.';

  @override
  String get pollAmbiguous =>
      'Server mohl akci přijmout. Před dalším pokusem obnovte konverzaci.';

  @override
  String get pollFailed => 'Akce s anketou se nezdařila.';

  @override
  String get pollSignInAgain => 'Přihlaste se k tomuto účtu znovu.';

  @override
  String get pollMenuAction => 'Anketa';

  @override
  String get pollEndAction => 'Ukončit anketu';

  @override
  String get pollEndConfirm =>
      'Ukončit anketu? Účastníci už nebudou moci hlasovat.';

  @override
  String get pollClosed => 'Anketa ukončena';

  @override
  String get pollExportAction => 'Exportovat výsledky';

  @override
  String get pollExportCsv => 'Exportovat CSV';

  @override
  String get pollExportOds => 'Exportovat ODS';

  @override
  String get pollExportSaved => 'Výsledky uloženy';

  @override
  String get pollExportFailed => 'Výsledky se nepodařilo uložit.';

  @override
  String get pollDraftsTitle => 'Koncepty anket';

  @override
  String get pollSaveDraft => 'Uložit koncept';

  @override
  String get pollDraftSaved => 'Koncept uložen';

  @override
  String get pollEditDraft => 'Upravit koncept';

  @override
  String get pollNewDraft => 'Nový koncept';

  @override
  String get pollPublishDraft => 'Zveřejnit jako novou anketu';

  @override
  String get pollPublishDraftConfirm =>
      'Vznikne nová anketa. Koncept zůstane k dispozici.';

  @override
  String get pollDeleteDraft => 'Smazat koncept';

  @override
  String get pollDeleteDraftConfirm =>
      'Smazat tento opakovaně použitelný koncept?';

  @override
  String get pollDraftsEmpty => 'V této konverzaci nejsou žádné koncepty.';

  @override
  String get pollMaxVotes => 'Nejvýše hlasů';

  @override
  String get pollUnlimitedVotes => 'Bez omezení';

  @override
  String get pollTextTooLong => 'Text ankety je příliš dlouhý.';

  @override
  String get pollChecking => 'Ověřování podpory anket…';

  @override
  String get pollLoading => 'Načítání ankety…';

  @override
  String get pollReloadAction => 'Zkusit znovu';

  @override
  String pollOpenAction(String name) {
    return 'Otevřít anketu $name';
  }

  @override
  String typingOne(String name) {
    return '$name píše…';
  }

  @override
  String typingTwo(String first, String second) {
    return '$first a $second píší…';
  }

  @override
  String typingThree(String first, String second, String third) {
    return '$first, $second a $third píší…';
  }

  @override
  String typingOneOther(String first, String second, String third) {
    return '$first, $second, $third a někdo další píší…';
  }

  @override
  String typingOthers(String first, String second, String third, int count) {
    return '$first, $second, $third a $count dalších píší…';
  }

  @override
  String get certificateUnverifiedTitle => 'Neověřený certifikát serveru';

  @override
  String certificateUnverifiedBody(String host) {
    return 'Server $host předložil certifikát, který zařízení neumí ověřit. Pokračujte jen tehdy, když otisk níže odpovídá tomu, co ukazuje váš server.';
  }

  @override
  String get certificateFingerprintLabel => 'Otisk SHA-256';

  @override
  String get certificateTrustAction => 'Důvěřovat a pokračovat';

  @override
  String get certificateChangedTitle => 'Certifikát serveru se změnil';

  @override
  String certificateChangedBody(String host) {
    return 'Server $host nyní předkládá jiný certifikát, než kterému tento účet důvěřuje. Pokud jste certifikát vyměnili vy, účet odeberte a přidejte znovu.';
  }

  @override
  String get attachFromServer => 'Soubor z Nextcloudu';

  @override
  String get remoteFilesTitle => 'Soubory';

  @override
  String get remoteFilesEmpty => 'Tato složka je prázdná.';

  @override
  String remoteFilesTruncated(int count) {
    return 'Zobrazeno prvních $count položek této složky.';
  }

  @override
  String get remoteFilesLoadFailed => 'Složku se nepodařilo načíst.';

  @override
  String get remoteFilesSignInAgain =>
      'K tomuto účtu se musíte znovu přihlásit.';

  @override
  String get remoteFilesShareTitle => 'Sdílet soubor do konverzace?';

  @override
  String remoteFilesShareBody(String name) {
    return 'Soubor $name zůstane na vašem serveru. Všichni v této konverzaci k němu získají přístup, dokud sdílení nezrušíte v Souborech.';
  }

  @override
  String get remoteFilesShareAction => 'Sdílet';

  @override
  String get remoteFilesShared => 'Soubor byl sdílen do konverzace.';

  @override
  String get remoteFilesShareFailed => 'Soubor se nepodařilo sdílet.';

  @override
  String get remoteFilesShareForbidden =>
      'Tento účet tady ten soubor sdílet nemůže.';

  @override
  String get openConversations => 'Otevřené konverzace';

  @override
  String get openConversationsEmpty =>
      'Tento server žádné otevřené konverzace nenabízí.';

  @override
  String get openConversationsJoin => 'Připojit se';

  @override
  String federationInvitationsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pozvánek do konverzací na jiných serverech',
      few: '$count pozvánky do konverzací na jiných serverech',
      one: '1 pozvánka do konverzace na jiném serveru',
    );
    return '$_temp0';
  }

  @override
  String get federationInvitationsShow => 'Zobrazit';

  @override
  String get federationInvitationsTitle => 'Federované pozvánky';

  @override
  String get federationInvitationsEmpty => 'Žádné čekající pozvánky.';

  @override
  String federationInvitationFrom(String inviter, String server) {
    return 'Od $inviter na $server';
  }

  @override
  String get federationInvitationAccept => 'Přijmout';

  @override
  String get federationInvitationDecline => 'Odmítnout';

  @override
  String get federationInvitationAccepted =>
      'Pozvánka přijata. Konverzace je teď v seznamu.';

  @override
  String get federationInvitationDeclined => 'Pozvánka odmítnuta.';

  @override
  String get federationInvitationGone => 'Tato pozvánka už není k dispozici.';

  @override
  String get federationInvitationFailed =>
      'Pozvánku se nepodařilo zpracovat. Zkuste to později.';

  @override
  String get openConversationsPasswordTitle => 'Konverzace má heslo';

  @override
  String get openConversationsPasswordLabel => 'Heslo konverzace';

  @override
  String get openConversationsJoined => 'Připojili jste se ke konverzaci.';

  @override
  String get newConversationErrorUnavailable =>
      'Tato konverzace už není otevřená.';

  @override
  String get newConversationErrorPasswordRejected =>
      'Heslo konverzace nesouhlasí.';

  @override
  String get reminderInboxTitle => 'Připomínky';

  @override
  String get reminderInboxEmpty => 'Nemáte naplánovanou žádnou připomínku.';

  @override
  String get reminderInboxUnavailable => 'Připomínky se nepodařilo načíst.';

  @override
  String reminderInboxAccountsUnavailable(String accounts) {
    return 'Nepodařilo se načíst připomínky účtů: $accounts';
  }

  @override
  String reminderInboxDue(String time) {
    return 'Termín $time';
  }

  @override
  String get reminderInboxRemoveFailed => 'Připomínku se nepodařilo odebrat.';

  @override
  String get settingsBotsSection => 'Boti';

  @override
  String get settingsOpenBotAdmin => 'Nainstalovaní boti';

  @override
  String get settingsOpenBotAdminSubtitle => 'Stav všech botů na tomto serveru';

  @override
  String get botAdminEmpty => 'Na tomto serveru není nainstalovaný žádný bot.';

  @override
  String get botAdminNotAdministrator =>
      'Tento účet není správcem tohoto serveru.';

  @override
  String get botAdminUnsupported => 'Tento server seznam botů nenabízí.';

  @override
  String get botAdminUnavailable => 'Seznam botů se nepodařilo načíst.';

  @override
  String get botAdminStateNoSetup => 'Není nastavený v žádné konverzaci';

  @override
  String get botAdminStateUnavailable =>
      'Nedostupný, jeho aplikace není zapnutá';

  @override
  String botAdminWebhookHost(String host) {
    return 'Host webhooku: $host';
  }

  @override
  String get botAdminWebhookHostUnknown => 'Adresu webhooku nelze přečíst';

  @override
  String botAdminFailures(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count selhání',
      few: '$count selhání',
      one: '1 selhání',
    );
    return '$_temp0';
  }

  @override
  String botAdminLastFailure(String time) {
    return 'Poslední selhání $time';
  }

  @override
  String botAdminTruncated(int count) {
    return 'Zobrazeno je jen prvních $count botů.';
  }

  @override
  String get ownTalkSharedHeader => 'Vzhled pro všechny';

  @override
  String get ownTalkSharedIntro =>
      'Platí pro všechny v této konverzaci. Barva nastavená jen na tomto zařízení má přednost.';

  @override
  String get ownTalkSharedReadOnly =>
      'Sdílený vzhled smějí měnit jen moderátoři.';

  @override
  String get ownTalkSharedBackground => 'Pozadí chatu';

  @override
  String get ownTalkSharedOwnBubble => 'Bubliny vašich zpráv';

  @override
  String get ownTalkSharedOwnText => 'Text vašich zpráv';

  @override
  String get ownTalkSharedOtherBubble => 'Bubliny ostatních';

  @override
  String get ownTalkSharedOtherText => 'Text ostatních';

  @override
  String get ownTalkSharedQuickEmoji => 'Rychlé emoji';

  @override
  String get ownTalkSharedOwnGroup => 'Vaše zprávy';

  @override
  String get ownTalkSharedOtherGroup => 'Zprávy ostatních';

  @override
  String get ownTalkSharedBubbleColor => 'Barva bubliny';

  @override
  String get ownTalkSharedTextColor => 'Barva textu';

  @override
  String get ownTalkSharedPreviewLabel => 'Náhled zpráv';

  @override
  String get ownTalkSharedPreviewOther => 'Ahoj!';

  @override
  String get ownTalkSharedPreviewOwn => 'Ahoj, jak se máš?';

  @override
  String get ownTalkLocalGroup => 'Jen na tomto zařízení';

  @override
  String get ownTalkLocalGroupHint => 'Má přednost před sdíleným pozadím.';

  @override
  String get ownTalkSharedThemeDefault => 'Podle motivu';

  @override
  String get ownTalkSharedColorLabel => 'Barva (#RRGGBB)';

  @override
  String get ownTalkEmojiCurrent => 'Aktuální volba';

  @override
  String get ownTalkEmojiReset => 'Podle motivu';

  @override
  String get ownTalkSharedReadOnlyMembership =>
      'Server nezjistí role v Talku, proto sdílený vzhled skupinové konverzace nikdo nezmění.';

  @override
  String get ownTalkSharedClearHint => 'Prázdné pole znamená podle motivu.';

  @override
  String get ownTalkSharedInvalidValue => 'Tuto hodnotu nelze použít.';

  @override
  String get ownTalkSharedSaved => 'Sdílený vzhled je uložený.';

  @override
  String get ownTalkAppearanceChangedNotice => '🎨 Vzhled konverzace se změnil';

  @override
  String get ownTalkSharedSaveOffline =>
      'Bez připojení nelze uložit. Zkuste to znovu, až budete online.';

  @override
  String get ownTalkSharedSaveFailed => 'Sdílený vzhled se nepodařilo uložit.';

  @override
  String get ownTalkLocalBackgroundAction =>
      'Pozadí chatu jen na tomto zařízení';

  @override
  String get ownTalkConflictTitle => 'Mezitím to změnil někdo jiný';

  @override
  String get ownTalkConflictBody =>
      'Pro položky, které jste měnili, teď platí tyto hodnoty:';

  @override
  String ownTalkConflictLine(String field, String value) {
    return '$field: $value';
  }

  @override
  String get ownTalkConflictKeep => 'Ponechat jejich';

  @override
  String get ownTalkConflictApply => 'Použít moje';

  @override
  String get ownTalkQuickEmojiSend => 'Odeslat emoji';

  @override
  String ownTalkQuickEmojiSendNamed(String name) {
    return 'Odeslat emoji $name';
  }

  @override
  String get colorPaletteCustom => 'Vlastní…';

  @override
  String get colorNameWhite => 'Bílá';

  @override
  String get colorNameLemon => 'Světle žlutá';

  @override
  String get colorNameMint => 'Mátová';

  @override
  String get colorNameSky => 'Světle modrá';

  @override
  String get colorNamePink => 'Růžová';

  @override
  String get colorNameBlue => 'Modrá';

  @override
  String get colorNameNavy => 'Námořnická modrá';

  @override
  String get colorNameForest => 'Lesní zelená';

  @override
  String get colorNamePlum => 'Švestková';

  @override
  String get colorNameBurgundy => 'Vínová';

  @override
  String get colorNameGraphite => 'Grafitová';

  @override
  String get colorNameBlack => 'Černá';

  @override
  String get colorNameLavender => 'Levandulová';

  @override
  String get colorNamePeach => 'Broskvová';

  @override
  String get colorNameAqua => 'Světle tyrkysová';

  @override
  String get colorNameSage => 'Šalvějová';

  @override
  String get colorNameSand => 'Písková';

  @override
  String get colorNameLightGrey => 'Světle šedá';

  @override
  String get colorNamePeriwinkle => 'Pomněnková';

  @override
  String get colorNameTeal => 'Tyrkysová';

  @override
  String get colorNameGreen => 'Zelená';

  @override
  String get colorNameOrange => 'Oranžová';

  @override
  String get colorNameRed => 'Červená';

  @override
  String get colorNamePurple => 'Fialová';

  @override
  String get colorNameIndigo => 'Indigová';

  @override
  String get colorNameCyan => 'Azurová';

  @override
  String get colorNameSteelBlue => 'Ocelová modř';

  @override
  String get colorNameSlate => 'Břidlicová';

  @override
  String get colorNameMoss => 'Mechová';

  @override
  String get colorNameOlive => 'Olivová';

  @override
  String get colorNameRose => 'Malinová';

  @override
  String get colorNameMagenta => 'Purpurová';

  @override
  String get colorNameCoral => 'Korálová';

  @override
  String get colorNameTerracotta => 'Cihlová';

  @override
  String get colorNameGold => 'Zlatá';

  @override
  String get colorNameBrown => 'Hnědá';

  @override
  String get colorPickerHue => 'Odstín';

  @override
  String get colorPickerShade => 'Sytost a jas';

  @override
  String colorPickerPreview(String hex) {
    return 'Náhled barvy $hex';
  }

  @override
  String get ownTalkSharedBackgroundAll => 'Pozadí pro všechny';

  @override
  String get ownTalkBackgroundTabColor => 'Barva';

  @override
  String get ownTalkBackgroundTabPreset => 'Tapeta';

  @override
  String get ownTalkBackgroundTabPhoto => 'Fotka';

  @override
  String get ownTalkPresetAurora => 'Polární záře';

  @override
  String get ownTalkPresetSunset => 'Západ slunce';

  @override
  String get ownTalkPresetForest => 'Les';

  @override
  String get ownTalkPresetOcean => 'Oceán';

  @override
  String get ownTalkPresetDots => 'Tečky';

  @override
  String get ownTalkPresetGrid => 'Mřížka';

  @override
  String get ownTalkPresetLavender => 'Levandule';

  @override
  String get ownTalkPresetPeach => 'Broskev';

  @override
  String get ownTalkPresetMint => 'Máta';

  @override
  String get ownTalkPresetNebula => 'Mlhovina';

  @override
  String get ownTalkPresetBokeh => 'Světýlka';

  @override
  String get ownTalkPresetWaves => 'Vlny';

  @override
  String get ownTalkPresetDunes => 'Duny';

  @override
  String get ownTalkPresetTopo => 'Vrstevnice';

  @override
  String get ownTalkPresetStars => 'Hvězdy';

  @override
  String get ownTalkPresetConfetti => 'Konfety';

  @override
  String get ownTalkBackgroundPhotoSet => 'Vlastní fotka';

  @override
  String get ownTalkBackgroundPhotoPick => 'Vybrat fotku';

  @override
  String get ownTalkBackgroundPhotoChange => 'Změnit fotku';

  @override
  String get ownTalkBackgroundPhotoRemove => 'Odebrat fotku';

  @override
  String ownTalkBackgroundPhotoHint(String size) {
    return 'JPEG, PNG nebo WebP, nejvýše $size MB. Server fotku zmenší.';
  }

  @override
  String get ownTalkBackgroundPhotoPreview => 'Náhled fotky na pozadí';

  @override
  String get ownTalkBackgroundUploading => 'Nahrávám fotku…';

  @override
  String get ownTalkPhotoRejectedType =>
      'Server přijímá jen fotky ve formátu JPEG, PNG nebo WebP.';

  @override
  String get ownTalkPhotoRejectedImage =>
      'Soubor se nepodařilo přečíst jako obrázek.';

  @override
  String get ownTalkPhotoTooLargeServer =>
      'Server fotku odmítl, je příliš velká.';

  @override
  String get ownTalkPhotoQuota => 'Úložiště pro pozadí na serveru je plné.';

  @override
  String get ownTalkPhotoRateLimited =>
      'Příliš mnoho nahrávání. Zkuste to později.';

  @override
  String get ownTalkPhotoUnreadable => 'Fotku se nepodařilo načíst.';

  @override
  String ownTalkPhotoTooLargeLocal(String size) {
    return 'Fotku se nepodařilo zmenšit pod $size MB.';
  }

  @override
  String get ownTalkBackgroundSheetBarrier => 'Zavřít výběr pozadí';

  @override
  String get giphySaveFavorite => 'Uložit GIF do oblíbených';

  @override
  String get giphyRemoveFavorite => 'Odebrat GIF z oblíbených';

  @override
  String get giphyFavoritesError => 'Oblíbené GIFy se nepodařilo aktualizovat.';

  @override
  String get conversationFilterDrafts => 'Rozepsané zprávy';

  @override
  String get replyTemplates => 'Šablony odpovědí';

  @override
  String get newReplyTemplate => 'Nová šablona';

  @override
  String get replyTemplateName => 'Název šablony';

  @override
  String get replyTemplateText => 'Text odpovědi';

  @override
  String get replyTemplatesEmpty => 'Zatím nemáte žádné vlastní šablony.';

  @override
  String get personalCollectionError => 'Změny se nepodařilo uložit.';

  @override
  String get messageCollections => 'Moje kolekce';

  @override
  String get saveToCollection => 'Uložit do kolekce';

  @override
  String get newMessageCollection => 'Nová kolekce';

  @override
  String get messageCollectionName => 'Název kolekce';

  @override
  String get messageCollectionsEmpty => 'Zatím nemáte žádné kolekce.';

  @override
  String get messageCollectionEmpty =>
      'V této kolekci zatím nejsou žádné zprávy.';

  @override
  String get personalCollectionLoadError =>
      'Uložené položky se nepodařilo načíst.';

  @override
  String get conversationFilterUndelivered => 'Nedoručené';

  @override
  String get undeliveredOpenConversation => 'Otevřít konverzaci';

  @override
  String get sharedChecklist => 'Společný seznam';

  @override
  String get sharedChecklistTitle => 'Název seznamu';

  @override
  String get sharedChecklistItems => 'Položky, každá na vlastní řádek';

  @override
  String get sharedChecklistInsert => 'Vložit do zprávy';

  @override
  String get unansweredReminder => 'Připomenout, pokud nikdo neodpoví';

  @override
  String get roomToolFailure => 'Změnu se nepodařilo uložit. Zkuste to znovu.';

  @override
  String get roomToolLoadFailure => 'Aktuální stav se nepodařilo načíst.';

  @override
  String get giphyMyGifs => 'Moje GIFy';

  @override
  String get giphyMyGifsEmpty => 'GIFy uložíte hvězdou u výsledku.';

  @override
  String get giphySearchMyGifs => 'Hledat v mých GIFech';

  @override
  String giphySendResult(String title) {
    return 'Odeslat GIF: $title';
  }

  @override
  String get sharedItemsOpenSourceMessage => 'Otevřít původní zprávu';

  @override
  String get searchMessagesSender => 'Odesílatel';

  @override
  String get searchMessagesPeriod => 'Období';

  @override
  String get searchMessagesFindPerson => 'Najít osobu';

  @override
  String get searchMessagesLoadMore => 'Načíst další shody';

  @override
  String get searchMessagesLoadMoreError => 'Další shody se nepodařilo načíst.';

  @override
  String get searchMessagesPreviousMatch => 'Předchozí shoda';

  @override
  String get searchMessagesNextMatch => 'Další shoda';

  @override
  String get unansweredReminderAlreadyAnswered => 'Odpověď už přišla.';

  @override
  String get photoPinsHide => 'Skrýt značky';

  @override
  String get photoPinsShow => 'Zobrazit značky';

  @override
  String get photoNotesUnread => 'Nepřečtená poznámka';

  @override
  String photoPinsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count značek',
      few: '$count značky',
      one: '1 značka',
    );
    return '$_temp0';
  }

  @override
  String photoPinRepliesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count odpovědí',
      few: '$count odpovědi',
      one: '1 odpověď',
      zero: 'bez odpovědí',
    );
    return '$_temp0';
  }

  @override
  String photoPinTold(String name, int number, String text) {
    return '$name přidal(a) k fotce značku $number: $text';
  }

  @override
  String photoReplyTold(String name, int number, String text) {
    return '$name odpověděl(a) u značky $number: $text';
  }

  @override
  String photoNotesTold(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count poznámek',
      few: '$count poznámky',
    );
    return '$name přidal(a) k fotce $_temp0';
  }

  @override
  String get photoNotes => 'Poznámky na fotce';

  @override
  String get photoAddPin => 'Přidat značku';

  @override
  String get photoPickPoint => 'Klepni na místo na fotce';

  @override
  String get photoMovePin => 'Klepnutím na jiné místo značku přesuneš';

  @override
  String get photoDraft => 'Rozepsáno';

  @override
  String get photoDiscardTitle => 'Zahodit neodeslané poznámky?';

  @override
  String get photoDiscard => 'Zahodit';

  @override
  String get photoSyncFailed => 'Poznámky se nenačetly. Zkouším to znovu…';

  @override
  String get photoSendFailed =>
      'Odeslání se nepodařilo potvrdit. Zkus to znovu.';

  @override
  String get photoBackToPins => 'Všechny značky';

  @override
  String get photoNoteText => 'Na co chceš upozornit?';

  @override
  String get photoReplyText => 'Odpovědět u této značky';

  @override
  String get photoNoPins => 'Zatím tu nejsou žádné značky';

  @override
  String get photoChoosePin => 'Vyber značku a zobrazí se její odpovědi';

  @override
  String get photoChanged =>
      'Fotka se změnila. Otevři aktuální verzi a uvidíš její značky.';

  @override
  String get photoNoAccess => 'Tahle fotka už není dostupná.';

  @override
  String get photoLoadAgain => 'Načíst fotku znovu';

  @override
  String get photoPin => 'Značka';

  @override
  String get draftHandoffTitle => 'Koncepty mezi zařízeními';

  @override
  String get draftHandoffEnable => 'Sdílet moje koncepty v tomto účtu';

  @override
  String get draftHandoffPrivacy =>
      'Text a číslo citované zprávy se uloží na váš server.';

  @override
  String get draftHandoffEmpty =>
      'Pro tuto konverzaci zde zatím žádný koncept není.';

  @override
  String get draftHandoffVariants => 'Vyberte verzi konceptu';

  @override
  String get draftHandoffUnavailable =>
      'Koncepty mezi zařízeními se nepodařilo načíst.';

  @override
  String get draftHandoffMissingQuote =>
      'Citovaná zpráva už není dostupná. Odeberte citaci nebo vyberte jinou zprávu.';

  @override
  String get draftHandoffThisDevice => 'Na tomto zařízení';

  @override
  String get photoNotesFull =>
      'U této fotky nebo značky už byl vyčerpán počet příspěvků.';
}
