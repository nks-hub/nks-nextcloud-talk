# Changelog

The releases that reached the testers. The numbers in brackets are the build number, that is the `versionCode` on Android and the `CFBundleVersion` on the Apple platforms; both sides hold the same number so that reports from testers can be paired across platforms.

The source of truth about the version is `apps/mobile/pubspec.yaml`; `apps/mobile/lib/core/app_version.dart` mirrors it and a test guards that the two do not diverge.

Builds 17 to 19 have no tag and will not get one: on Play they were replaced by build 20 before approval and they never reached TestFlight at all. A tag holds only what really reached the testers.

Builds 1 and 3 came into being before the closed testing on Play and went only to TestFlight. Their content cannot be broken down item by item: at that time the build number was not raised by a commit, so no boundary in the history leads to them. Only what is documented from App Store Connect is stated for them.

## 1.4.6 (152) - 29 December 2026

- On iPhone and iPad, a message that arrives while OwnTalk is open now shows a notification and plays its sound. Until now iOS showed and played nothing as long as the app was on the screen, even when you were in a different conversation. The conversation you have open still stays quiet.

## 1.4.5 (150) - 26 December 2026

- On a computer, the unread number on the app icon changes while the OwnTalk window is minimized or hidden. It used to wait until the window was opened again, so a new message left the icon without a number.
- On Windows, the number stays on the taskbar button after the window is hidden to the notification area and shown again. The same goes for a restart of the taskbar.

## 1.4.4 (148) - 25 December 2026

- On Android, the clipboard image suggestion keeps its preview after OwnTalk is updated or force-stopped. Android takes the access to the copied picture back at that moment and does not give it again, so the suggestion stayed without a preview and without the send button until something else was copied. The copy OwnTalk keeps for this goes once the suggestion is answered or the clipboard is emptied, and a picture its source marked as sensitive is not kept at all.
- On older Samsung phones, checked on Android 10, a screenshot is offered as a clipboard image. Samsung keeps it in its own clipboard there, where OwnTalk did not look.
- On Android 10 phones with a Mali graphics chip, such as the Galaxy S9, OwnTalk no longer closes by itself shortly after launch. A fault in the graphics driver stopped the app while it was loading pictures.
- If the connection drops while conversation details are loading, the app no longer reports a crash. The section that failed still shows the error and can be loaded again.

## 1.4.3 (146) - 23 December 2026

- On Android, sharing into OwnTalk or opening a conversation link reuses the window that owns the attachment queue. A second window could leave attachments unavailable until the first one closed.
- The attachment check retries if the device stops answering a credential request. A late answer cannot undo the retry.

## 1.4.2 (144) - 22 December 2026

- A slow or refused answer from the server no longer closes notes on a photo and deletes the text you were writing. In a conversation that was locked meanwhile, the text stays and the notes become read-only.
- If you lose access to the photo or somebody replaces it, the notes disappear but your unsent text stays on the screen. Load the photo again and you can carry on with it.
- If the answer to a sent note is lost and you then edit the text or move the pin, the app first checks whether the server saved the note. The same note is no longer saved twice.
- On a phone held sideways, a reply keeps its line breaks and a failed send no longer pushes the field under the keyboard. The keyboard stays open after sending, and on small tablets it no longer closes as soon as it opens.
- Notes on a photo keep updating after two minutes without touching the app. They count as read once you are back.
- Pins stay on the photo while a menu is open over it, and an update no longer moves a photo you have zoomed and panned. Pins also come back after the photo was briefly unavailable.
- On iOS, swiping from the edge works with a pin open, unless you have unsent text.
- Notes that failed to load no longer say "No pins yet".
- Escape closes an open text menu first, and only then the preview, the pin or the clipboard image suggestion. It also works right after notes on a photo open.
- A file sent without a caption shows its name once. The link to the file on the server is a button beside the name.
- Crash reports no longer contain log lines or server names.

## 1.4.1 (142) - 15 December 2026

- Escape closes a text or Markdown preview. While typing, Escape dismisses the clipboard image suggestion before cancelling a reply.
- File buttons now say Preview for text and Markdown, or Open for other files. Save and Share stay beside them or move into a single column when space is tight.
- Tap a spot on a photo to start a note. Tap another spot to move the pin before sending it.
- Switch between pins without losing a reply you are writing. The reply field stays above the keyboard, even in a long discussion.
- New replies appear while you type. If you scroll up to read older replies, a counter shows how many have arrived.
- OwnTalk Extensions 0.12 with notify_push tells the app when photo notes change. On older servers, an open discussion checks for updates every four seconds.
- A slow refresh no longer blocks sending. After a network interruption, the app checks whether the server received your note.

## 1.4.0 (140) - 15 December 2026

- A photo with notes shows it in the conversation: the number of pins and replies, the newest note and a dot while it is unread. A tap opens that note. In an album the numbers are on the photo they belong to.
- Pins are drawn over the photo when you open it, and you can hide them.
- A new pin or reply appears as a line in the conversation and opens the photo at that pin. People on the web and in other Talk apps get it as a message quoting the photo. This and the numbers need OwnTalk Extensions 0.11 on the server.
- An edited reply keeps the message it quotes.
- A photo no longer stops opening after somebody replies to it. Photos that already did are repaired when you tap them.
- In the message menu, reply and reaction come first, stickers are near the end and deleting is last.

## 1.3.6 (138) - 13 December 2026

- On iOS and macOS, message previews work again with Nextcloud 35. Notifications can show the message text and offer Reply and Mark as Read. Sensitive conversations still hide the text.

## 1.3.5 (137) — 12 December 2026

- On Talk 25, channel members can open conversation details without an error about the participant list. Moderators can still see the list.
- Conversation details hide actions that Talk blocks for preserved or classified conversations, including changes to guest access and visibility.
- You can retry a call in the same chat after a failed reconnection. A change to the system clock no longer leaves the next connection attempt waiting indefinitely.
- If a secure connection fails during an upload, OwnTalk treats it as a network error and can retry the transfer.

## 1.3.4 (136) — 2 December 2026

- When sharing or forwarding, preview the content, search for a conversation by name and confirm the recipient before sending.
- Avatars now appear in mentions, contact and participant lists, chat notifications and Android sharing shortcuts.
- Choose whether to attach a clipboard image or send it immediately. The clipboard offer also works on Linux and lets you retry if the image could not be read.
- On desktop, right-click a message, image or conversation to open a compact menu at the pointer. The conversation header uses the same compact rows.

## 1.3.4 (135) — 2 December 2026

- Internal TestFlight testers received the sharing and clipboard changes listed for build 136. Build 136 also checks which image actions are available on each platform.

## 1.3.3 (134) — 1 December 2026

- A sticker placed on a message can reach past its edge and be as wide as the message. Its centre stays on the message, and the placement dialog leaves room around the message so you can see the overhang.
- A GIF, a WebP or an animated PNG longer than 32 frames can be imported as a sticker. The import drops frames evenly and keeps the original length.
- The app icon is now two speech bubbles on the dark tile that OwnNotes uses. Android 13 and later can tint it to match the system theme.

## 1.3.2 (133) — 30 November 2026

- Move, resize or rotate a sticker before placing it. Picking a sticker while replying attaches it to the message you are replying to. If the server does not support sticker layers, you can choose to send it as a separate reply.
- On desktop, click the update notice or open the update in Settings. The dialog lets you install the update or open the release page. On Windows and Linux, you can track or cancel the download there.

## 1.3.1 (132) — 29 November 2026

- Drag a sticker from the picker onto a message to attach it there. Tap it to see who placed it, save it to your collection or adjust one of your own. Tap a sticker in the picker and press Send to post it as a separate message.
- Import a transparent or animated sticker, or take a photo and cut out the subject on your device. Supported Apple devices can also make animated stickers from Live Photos.
- OwnTalk Extensions 0.10.0 lets devices share a personal sticker collection and attach stickers without adding replies to the conversation. Retrying an interrupted placement keeps a single sticker on the original message.

## 1.3.0 (131) — 29 November 2026

- Make a sticker from a photo on your device or in a chat. Tap the subject or draw a box around it, touch up the edges with a brush, and add a caption or a white outline.
- Open Stickers beside emoji and GIFs to send a sticker as an image. You can save a sticker someone sends you or edit a copy of one in your collection. The collection stays on this device and belongs to the current account.
- On servers with sticker placement enabled in OwnTalk Extensions, you can put a sticker on a message or an individual photo in an album. Drag it into place, set its size and angle, or tap a placed sticker to reveal the original.

## 1.2.3 (130) — 28 November 2026

- With draft sharing enabled on both devices, an open conversation picks up changes from the other device and checks again as soon as you return to the app. Quoted messages stay attached. If both devices edit at the same time, the chat offers both drafts and keeps the message field accessible.
- On Android, returning from another app restores the chat to the available screen height even if the keyboard animation finishes late.

## 1.2.2 (129) — 28 November 2026

- Android now accepts the optional link that Nextcloud Notifications 34.0.6 includes in Talk reminders. Tapping a reminder opens its conversation in the receiving account.
- Attachment checks recover automatically after a temporary failure. If the server accepts a message but its reply is lost, the next history update matches the saved copy to the outgoing message.
- The emoji and GIF picker remembers each tab. Star a GIF, find drafts and undelivered messages from the inbox, or open a photo’s original message from the gallery.
- The chat composer, saved replies, collections and search filters remain usable above the keyboard in landscape.
- OwnTalk Extensions 0.7.0 can sync favourite GIFs, hand off a draft with its quoted message, and attach replies to a spot on a photo.

## 1.2.1 (128) — 28 November 2026

- Search results, filters and the person picker scroll when the keyboard leaves little room. You can still select a person and date range with the phone on its side.
- In short landscape windows, the chat composer stays within reach above the keyboard. Saved replies and message collections keep their actions and scrollable lists accessible.
- Leaving a conversation now cancels late read and connectivity updates. Closing the application while attachments are starting also cancels that startup.
- Removing an account waits for its cached preview files to close before deleting them on Windows.
- Star GIFs, find drafts and undelivered messages, save messages to collections, and browse a conversation's media gallery. In message search you can filter by person and date and move between matches.
- With OwnTalk Extensions 0.7.0 you can sync favourite GIFs, continue a draft on another device, and reply to a spot on a photo. Build 127 first delivered these changes to internal TestFlight testers.

## 1.2.0 (127) — 27 November 2026

- Save favourite GIFs from the picker. Switching between GIFs and emoji keeps the search and scroll position for each tab. Czech emoji searches also work without accents.
- Find drafts and undelivered messages from the conversation list. Open a draft in its original room or thread, insert one of your saved replies, or save a message to a personal collection.
- Filter message searches by author and date when the server supports it. Move between matches inside the chat, including across result pages. Browse conversation photos in Shared media and jump back to the original message.
- With OwnTalk Extensions, members can check off items in a shared list or ask for a reminder if nobody replies. Version 0.7.0 adds GIF favourites across devices, private draft handoff that preserves conflicting edits, and replies pinned to a spot on a photo.
- A stalled send can be skipped. Android retries temporary delivery failures in the background. Message links and Windows notifications open at the target message. Voice recording controls recover from a refused pause and calls retry a pending offer after reconnection.

## 1.1.5 (126) — 27 November 2026

- Recently used emoji appear in one row above the catalogue. Use the star beside search to filter your favourites. Your search stays in place when you switch to GIFs and back.
- On desktop, Escape closes the emoji picker and returns the cursor to your draft. If you are replying, the quote stays in place.
- The desktop conversation list keeps search, Note to self and filters on one row, leaving more space for conversations in narrow windows.

## 1.1.4 (125) — 27 November 2026

- The smiley button beside the message field opens both emoji and GIFs. Sending a GIF keeps your draft.
- On phones, search and favourite conversation shortcuts share one row. Note to self opens from that row.
- Chats and threads leave space below the newest message when you open them, including after an image preview loads.

## 1.1.3 (124) — 27 November 2026

- The conversation list has new navigation and room avatars. The chat shows the sender and time above each group of incoming messages. On desktop, short reply threads expand inside the conversation.
- The composer groups message tools and shows the send button when you start typing. On desktop, the attachment, emoji and send controls stay aligned when a draft grows to several lines.
- The desktop voice player opens from its play button or label. Playback controls, the waveform for WAV recordings and the elapsed time sit on one row. Before sending a recording, you can see its duration, listen to it or discard it.

## 1.1.2 (123) — 27 November 2026

- The composer stops waiting after 30 seconds if attachment setup stalls. It retries temporary failures after 10 seconds or as soon as the connection comes back or the app returns to the foreground.
- When a send confirmation is missing, OwnTalk checks the conversation history for the original message.
- On Android, the chat returns to full height after the keyboard closes, even when the closing animation has no end signal.

## 1.1.1 (121) — 23 November 2026

- A search result from far back in a conversation opens the message itself. It used to say the message was no longer available once more than about a thousand newer messages followed it. The app loads the messages around it in one request, about 1.5 s on a Galaxy S9+; on a server without that request it loads the history until it reaches the message, with a progress bar.
- After such a jump the chat shows only the messages around the target. Scrolling up loads older ones and scrolling down loads newer ones until they meet the latest messages, without the screen jumping. Jump to newest returns to the latest messages, and messages that arrive meanwhile are counted on that button.
- The message a jump lands on is marked with a two-tone ring that stays visible on your own filled bubbles and in dark mode.
- A jump interrupted by switching to another window finishes when you come back instead of reporting the message as unavailable.
- The send button is a plain arrow in the theme colour, and with an empty field the quick emoji sits in the same row as the other composer icons. Holding the emoji to send it larger and long-pressing the arrow for silent or scheduled sending work as before.
- On the desktop, new conversation and refresh sit next to the title of the chat list, the search field spans the whole width and the filters are roomier pills that wrap to a second line in a narrow sidebar.
- On the desktop, a right click on an opened picture or on a picture in the gallery offers Copy image, Save image, Open file and Forward for the picture shown. A right click with a pen button or over a remote desktop session opens the picture menu too.

## 1.1.0 (120) — 22 November 2026

- The chat list and the chat have a new look. Bubbles are rounder and join up within a run of messages, your own messages are filled with the theme colour, and an incoming run shows the avatar on its last message. Unread conversations stand out in bold on a tinted row, and avatars are larger with presence shown as a dot.
- Thread lists show the reply count as a label, and an open thread sets its first message apart from the replies.
- The colour palette has 36 colours instead of 24. Each new colour stays readable on light and dark backgrounds. Without a server colour the app uses blue tones only.
- Moderators can set the default participant permissions of a conversation, choose who may mention everyone and give one participant individual permissions in the conversation details.
- Diagnostics show when push last arrived, when it was last decrypted for the account, what happened to the notification and the last delivery error. No message content or token is stored.
- A browser login that was cancelled, or cut off by closing the app, is finished or expired after a restart, and an app password the app can no longer use is revoked. While earlier sign-ins or removed accounts are still being cleaned up, adding or removing an account says so instead of reporting a storage error.
- Removing an account revokes its app password on the server even when the app closes halfway through. A removal that fails keeps the account and its attachments usable. A revocation that a server gone for good keeps refusing is given up after 20 attempts and 14 days, so it no longer blocks adding or removing accounts.
- A file shared a moment before the server could resolve it for the recipient appears as the file once the server can, instead of staying as "a file which is no longer available".
- Joining a call while Android asks for the microphone no longer leaves the other person stuck at "Connecting…".
- On Android, the other person's video keeps playing after you turn on your own camera in a call. It used to freeze on the phone that started the connection.
- In a call, a screen share the other side rejected is offered again without dropping the call. The camera and the connections are released when the call setup fails, and leaving stops all media work.
- At most four attachments transfer at once, three per conversation. On Android, an upload cut off in the background is finished by the app in the foreground.
- Inline code formatting no longer drops the characters at its edges. Recognising 10 MiB of pasted text takes 12 ms instead of 1.9 s on a Galaxy S9+.
- Saving the conversation list after a sync takes 307 ms instead of 719 ms on a Galaxy S9+ and 114 ms instead of 226 ms on a Galaxy S21.

## 1.0.40 (108) — 18 November 2026

- On macOS, OwnTalk offers an image copied to the clipboard above the message field. Tap the card to attach the image.
- On iPhone and iPad, the clipboard image offer appears while the chat is open, including when the keyboard is closed.
- A rejected attachment leaves the image available for retry. A card that is fading out cannot attach the image that replaced it.

## 1.0.39 (107) — 16 November 2026

- The conversation list marks the last message you wrote: one tick once the server stored it, two once everyone in the conversation read it.
- On the desktop, a right click on a picture in the chat offers Copy image, Save image, Open image, Open file and Forward. In an album the commands apply to the picture clicked.
- The clipboard image suggestion on Windows shows the newest screenshot. It used to show the one before when the screenshot tool handed the window its focus back before writing the clipboard. It follows the clipboard while the window is on screen without the focus, and a screenshot taken while a message is being sent is offered once the send is done.
- The suggestion tile takes the shape of the picture and no more than its own size, within 220 by 160 points, and stays below the top bar when little room is left above the message field.
- The clipboard image suggestion works on iOS. iOS asks before an app may read what another app copied, so the tile shows no preview and the picture is read only when the tile is tapped.
- Ctrl+V on Windows pastes a copied spreadsheet range or document passage as text only, without attaching the picture of it the source puts on the clipboard. A picture pasted with Ctrl+V, or inserted from the keyboard, is not offered again by the tile.
- Send on the suggestion tile no longer sends the typed text on its own when the picture could not be prepared.
- A reply sent from the conversation no longer stays as "Waiting to send" under the delivered message until the app is restarted.

## 1.0.38 (106) — 15 November 2026

- On Android in battery saver, a message that is still waiting to be sent goes out when the next notification arrives, without the app being opened. Until now it waited for the app to be opened.

## 1.0.37 (105) — 15 November 2026

- On Android, a message sent just before leaving the app is still delivered. The app stays reachable until the message is out, for at most three minutes when there is no network. If the message is still unsent after that, a notification says so and the message goes out when the app is opened.
- A message the server may or may not have received is no longer left for the sender to sort out. The app reads the conversation, and when the message is not there it sends it again by itself, up to three times.
- Closing the app right after tapping Send no longer leaves the same text both sent and waiting in the message field.
- On Android and Windows, an image copied to the clipboard is offered as a small preview above the message field, with one button to send it and one to dismiss it.
- The Send button is round and filled, and the quick emoji shares its place. It changes to Send as soon as an attachment is added.
- An open conversation holds its newest 300 messages and loads older ones while scrolling back.
- "Jump to the newest messages" lands on the newest message even when messages arrived while the app was in the background, and the list follows new messages again afterwards.
- The replies chip on a reply inside a thread opens that thread.
- On a phone in battery saver, signing in no longer stays on "Finish signing in in the browser" after access was granted.

## 1.0.36 (104) — 14 November 2026

- Holding the quick emoji button sends the emoji enlarged: the longer the hold, the bigger it grows, in three steps. OwnTalk shows it at that size to everyone in the conversation; other Talk clients show an ordinary emoji. The shared quick emoji is now chosen from the full emoji picker.
- The shared look of a conversation offers ten more painted wallpapers (with the OwnTalk Extensions 0.5.0 server app), a palette of 24 colours and a colour picker with a shade field and a hue bar. The background now also runs behind the conversation header, under a veil that keeps the title readable.
- On Android, the emoji picker leaves out emoji the phone's font cannot draw, so older phones no longer show empty boxes.
- On a phone held sideways, the emoji panel keeps at least two rows of emoji with the full search hint, the colour palette shows its options without scrolling, and a vertical drag in the colour picker picks a shade instead of scrolling the dialog.

## 1.0.35 (103) — 13 November 2026

- A change to the shared look of a conversation reaches the other participants at once. With the OwnTalk Extensions 0.4.0 server app and `notify_push`, their app reloads the settings as soon as the change is saved. The person who made the change also sends a silent "🎨 The conversation look has changed" message, which tells the others and refreshes OwnTalk even without `notify_push`.
- Saving the shared look on a desktop no longer reports "Cannot save without a connection" for a change the server had already saved. Opening the conversation details re-enters the room, and the answer to a save in progress was thrown away; the next save then met its own change as a conflict.

## 1.0.34 (102) — 13 November 2026

- Messages typed one after another no longer wait for the previous one to be sent. Each shows up at once as "Waiting to send" and they go out in the order they were typed. The keyboard stays open after sending, also when the send button is clicked with a mouse or pen.
- With the OwnTalk Extensions app installed on the Nextcloud server, everyone in a conversation sees the same look: a background colour, one of six wallpapers or a photo, bubble colours and a quick emoji button. Colours are picked from a palette or entered as a code. Owners and moderators change them in a group, both people in a one-to-one chat. Without the server app nothing changes.
- The settings button in the image viewer no longer fails after the viewer was closed.

## 1.0.33 (101) — 31 October 2026

- On iOS, signing in now opens inside the app in a Safari sheet instead of sending you to the browser app. The sheet closes by itself when the sign-in finishes or is cancelled.

## 1.0.32 (100) — 27 October 2026

- Signing in no longer sits on a spinner when the browser opens in its own window, as it does on an iPad. The app starts checking for the login as soon as the browser is launched instead of waiting for itself to be hidden and shown again, and a network error during that check is retried instead of ending the sign-in.

## 1.0.31 (99) — 18 October 2026

- A GIF from Giphy whose original is larger than 16 MB no longer shows "The image could not be loaded" with a retry that never helps. The app loads Giphy's largest downsized cut that fits instead.
- Clicking a notification on the Mac brings the chat window to the front, also when it was minimized or the app was hidden.
- The Mac app no longer freezes on returning to the foreground while another device or app holds the clipboard. Text fields no longer ask the pasteboard whether there is something to paste every time the app comes back.

## 1.0.30 (98) — 13 October 2026

- Copying a message with a bulleted list no longer runs the items together into one line. "Copy" puts the message on the clipboard as its author wrote it, with its list markers and line breaks and with mentions and files by name; forwarding sends the same text. A mouse selection across paragraphs, list items or several messages copies them on separate lines, without the avatar initials, times and day headings that used to be glued in between.
- The right-click menu no longer offers "Copy selection" for text selected in the room you just left.
- Nested lists and quotes with several paragraphs show each part on its own line instead of running them together, and the quote above a reply shows a quoted list item by item.
- The Mac app no longer crashes while quitting. The database stayed open while the app shut down and its cleanup touched memory that was already freed.

## 1.0.29 (97) — 13 October 2026

- A quick double tap on "Scan a login code" on Android no longer opens two cameras, which crashed the app when the scanner closed. Closing the scanner also no longer crashes when the camera fails to shut down cleanly.
- iOS and macOS create the push encryption key in the background. On a Mac the first key could freeze the window for over two seconds.

## 1.0.28 (96) — 9 October 2026

- A right click on a message no longer opens a second "Select all" toolbar on top of the message menu. The text selection kept its own toolbar, which appeared beside the menu once the button was held a moment.

## 1.0.27 (95) — 9 October 2026

- On desktop, a right click on a message opens a menu at the pointer instead of the bottom sheet. It starts with what was clicked: copying the selected text, opening or copying a link, opening a picture or its file. The message actions follow.
- Dragging the mouse along a message selects its text again; the reply swipe answers only to a finger or a stylus. Ctrl+C copies the selection.

## 1.0.26 (94) — 9 October 2026

- Opening a large picture in full screen no longer ends in "The image could not be loaded". The server generates the 2048 preview of a big screenshot anew on every request and it did not arrive within the timeout; the viewer now asks for it once and falls back to the chat preview and then the original instead of retrying and giving up.

## 1.0.25 (93) — 8 October 2026

- A picture the server has no preview of is shown even when its original is over the 8 MB inline budget: originals up to 32 MB are shrunk to the 1024 preview box on the device before they are cached. Nextcloud 34.0.3 deletes its own stored preview when two requests generate it at the same moment and then answers 404 for every new size, which left large screenshots as a tile that only opened the file.

## 1.0.24 (92) — 7 October 2026

- Images can be copied as image data from the message menu and fullscreen gallery on platforms that support image clipboard writing. Copying uses the original attachment and reports download or clipboard failures.
- A picture the server made no preview of, and that is too large to show inline, appears as a tile that opens the file. It no longer says the image could not be loaded with a retry that cannot succeed.
- Such an oversized original is no longer downloaded in full only to be discarded.

## 1.0.23 (91) — 4 October 2026

- Attachment uploads keep running while the app is in the background or behind the photo picker. Android shows a quiet "Sending attachment" notification for as long as an upload is in progress.
- An upload whose connection could not be opened, for example right after the phone came back online, no longer stays in "Sending" until the app is restarted. It fails over to the usual automatic retry.
- Scrolling up past attachments that are still sending follows the finger instead of jumping back and forth, and "Jump to newest" lands below the sending attachments.
- Upload failure reports carry the specific failure code.

## 1.0.22 (90) — 3 October 2026

- Desktop update checks run every 15 minutes, retry failed checks after 2 minutes, and refresh after returning to the app or reconnecting. Server rate limits and the automatic-check preference are respected. Settings also provide a Check now button.
- Attachment previews show the total count, visible scrolling controls and a scrollbar, so files outside the visible strip are easier to find.
- Dragging files over an open chat highlights the drop area. A preparation indicator stays visible while the dropped files are copied into the composer.

## 1.0.21 (89) — 3 October 2026

- Selected attachments appear in a compact horizontal preview strip. After sending, uploads move into the conversation with progress, per-file details, retry and cancel actions; typing and navigation remain available.
- Pending photo albums survive leaving the conversation or restarting the app. Photos already sent remain accessible when another photo in the batch fails.
- Attachments upload up to three at a time while preserving message order. Cancelling one upload no longer waits for the others.
- Sending multiple attachments notifies recipients only for the first attachment when the server supports silent sending. Photos remain grouped as an album in OwnTalk; other clients still receive individual file messages.

## 1.0.20 (88) — 2 October 2026

- Android photo selection now opens the system multi-photo picker, with explicit selection and confirmation, instead of the legacy file chooser.

## 1.0.19 (87) — 2 October 2026

- Photos sent together now appear as one gallery on mobile and desktop. Tap a photo to browse, zoom, save or share it; swipe or use arrow keys to move between photos.
- The photo picker supports selecting multiple images. Albums survive restarts and upload retries, while separate sends stay separate.
- Each photo retains its own captions, reactions and message actions. Other Nextcloud Talk clients continue to receive individual file messages.

## 1.0.18 (84) — 2 October 2026

- Android now offers recent conversations in the system share sheet for links and attachments. Selecting a conversation prefills its account and room; sending still requires confirmation. Suggestions are hidden when app lock is enabled.

## 1.0.17 (83) — 1 October 2026

- macOS updates now use Sparkle and work with App Sandbox enabled. Both the update archive and feed are signature-verified. Install this version manually once when upgrading from builds 81 or 82.
- Fixed overlapping audio interruption subscriptions for calls and voice messages that caused "No active stream to cancel" errors.
- Removed redundant `performance-*` measurements and their supporting code. Error, app-hang, attachment and memory diagnostics remain enabled.
- Native "Bad file descriptor" connection failures are now handled as retryable network errors.

## 1.0.16 (82) — 1 October 2026

- Ctrl+V on desktop now pastes files copied to the clipboard. Pasting text and images continues to work.
- Multiple attachments can be dropped together or added one at a time. Each file can be removed before sending.
- Fixed the incorrect unsupported file type error when dropping multiple files, including PPTX and DOCX files.

## 1.0.15 (81) — 30 September 2026

- Older search results now show the date alongside the time in the local time zone.
- Desktop clients automatically check for new versions and display an update prompt. An explicit opt-out is preserved.
- One click downloads, verifies and installs the update. On Windows, installation runs without a wizard and restarts the app.

## 1.0.14 (80) — 30 September 2026

- Fixed jumping to a search result in conversations with messages of different heights.
- Pasted text longer than 4,000 characters or 40 lines is prepared as a `.md` or `.txt` attachment. The existing draft is preserved.
- Markdown attachments render with formatting, including `.md` files reported by the server as plain text.

## 1.0.13 (79) — 25 September 2026

- Changed: the app is now called OwnTalk. Only the name people see moved — the package, the data folder, the Windows install folder and every setting stay where they were, so an update lands on the existing installation with accounts and conversations intact.
- Fixed (Windows): Enter suddenly only broke the line and Ctrl+V did nothing until the app was restarted. A Shift whose release never reached the app stayed "held" in Flutter's own record of the keyboard, so Enter read as Shift+Enter and Ctrl+V as Ctrl+Shift+V; pressing Shift again did not clear it. The composer now checks the modifiers against what Windows reports and releases one that has been "held" for a while but is not actually down. Enter is also judged on a key repeat, which is how the next press arrives after a lost release.
- Added: a formatting menu in the composer — bold, italic, strikethrough, inline code and a code block — that wraps the selected text, or opens an empty pair at the caret.
- Added: a paste too long for one message goes out as a file instead of being cut at 32,000 characters without a word. It waits in the composer as `text-<date>.md` when it reads as Markdown and `.txt` otherwise.
- Fixed: saving or opening a large attachment. The whole file was read into memory first, so anything over 64 MB was refused as too large for export — and the refusal came only after the download had already spent minutes proving it. A 117 MB build shared in a conversation could not be saved at all. Attachments are now streamed straight to disk, both when saving and when opening, so what fits is decided by free space rather than by memory, and nothing is buffered twice.

## 1.0.12 (78) — 19 September 2026

- Large attachments are streamed directly to disk when saving or opening them. Removed the unnecessary 64 MB limit and buffering of the entire file in memory.

## 1.0.11 (77) — 19 September 2026

- Fixed: no notification of a message that arrived after the app had been closed. While a conversation is on screen the client tells the server the user is present, and Talk deliberately withholds notifications from anyone it believes is reading — so that presence has to be given up the moment the app leaves the screen. It was given up two seconds later, by a timer, and Android freezes a stopped app long before that: on a phone measured on 19 September 2026 the app was closed at 11:38:41 and the server still counted the user as present at 12:02, so two messages that arrived in between reached no device at all. A window that only lost focus still keeps the grace period, but one the platform has stopped now releases presence in the same callback.

## 1.0.10 (76) — 18 September 2026

- Fixed: asking the server for two sizes of the same picture at once. The bubble asks for 1024 pixels, the opened picture for 2048, and a failed request was retried a second later while the first one could still be running. Measured against Nextcloud 34.0.3: two preview requests for the same freshly uploaded photo arriving together make the server answer one of them with an error, and that error can delete the full-size preview every other size is derived from while the database still records it — after which every size but the one that survived answers "not found" for good. That is what left two photos in a conversation unable to load. The server's race is not ours to fix, but supplying it was: this client now asks for one size of a picture at a time.

## 1.0.9 (75) — 17 September 2026

- Fixed: a picture the server holds no preview of said it could not be loaded, although the file itself was there and intact. A Nextcloud instance can fail to produce a preview of a photo and then answer 404 for every size of it for good, which is what two photos shared from a phone ran into. The attachment itself is now downloaded and shown when no preview of any size exists, in the bubble and full screen alike, and a bubble picture is decoded at no more than 1280 pixels wide so that standing in for the preview with a full phone photo does not cost tens of megabytes of memory per picture.

- Fixed: sharing something into the application listed every synced thread under its conversation, so the list of places to share to was several times longer than the list of conversations. Only conversations are offered now.

- Fixed: a share the application never finished came back for good. Killing the application while the target picker was open left the item in the native inbox, and every later start replayed it, so the picker asked for a conversation for something shared days earlier; opening the application from the recent-tasks list did the same on Android, because the system hands the task its original share intent again. A share that has been waiting for more than an hour is now dropped with its copy of the file, and an intent restored from the task history is ignored.

## 1.0.8 (74) — 12 September 2026

- Fixed: after picking a picture from the gallery with the keyboard open, the whole application went on drawing into the top half of the screen, with dead space below it, and stayed that way on every screen until the keyboard had been opened and closed again. Flutter holds window insets back while the keyboard animates so the layout can move with it, and it does that by swallowing every insets update until the animation ends. Samsung's keyboard starts that animation and never ends it when the application is paused in the middle of it, which is exactly what opening the picker does, so nothing the window reported ever reached the layout again. The real insets are now put back the moment the window comes back to the front.

## 1.0.7 (73) — 12 September 2026

- Fixed: in the thread list the date sat in the middle of the second line, after the room name and the reply count, so it started in a different place in every row. It is at the right edge now, beside the notification icon, which is where a conversation row has always carried it.

## 1.0.6 (72) — 12 September 2026

- Fixed: the application grew slower the longer it stayed open, until on an iPhone it stopped responding altogether. Since build 67 it has been keeping the notification extension supplied with the names of your rooms, and it did that twice wrongly: it wrote all of them to the keychain on every sync even when nothing had changed, and it added a fresh set of watchers each time the account list changed without ever removing the previous ones, so the same write happened once more for every hour the window had been open. The names are written now only when one of them actually changes, and the watchers are replaced rather than stacked.

## 1.0.5 (71) — 12 September 2026

- A slow sync now says which step was slow. Until now it reported only that it took ten seconds, which is enough to know something is wrong and not enough to know what: the credential store, the server, or writing the result. Each step is timed and reported as its own bucket, alongside the name of the one that took longest. Still buckets and still a closed list of step names, so nothing about an account or a conversation travels with it.

- The desktop builds now update themselves, not only Windows. macOS and Linux ship a folder rather than an installer, so the download is unpacked beside the one running and put in its place once the app has stepped aside; if any step fails the previous build goes straight back. On macOS the replacement also has to be signed by this project before it is allowed anywhere near the one installed, whatever its checksum said.

- An Android build somebody installed from the published file now looks for a newer one too, and offers the release to open. A build from a shop still does not, and neither does one whose origin the system will not name: a shop keeps its own builds up to date, and putting a download beside it breaks its rules. Nothing is installed from inside the app there; that would need a permission this build has no business asking for.

- The app looks for a newer build by itself now. Until now it only asked GitHub while the settings screen was open, so a window left up for days never learned about a release; it asks every few hours instead, and marks the way into settings when there is something waiting. Nothing downloads or installs without being asked, twice, exactly as before.

## 1.0.4 (70) — 11 September 2026

- Fixed: no iOS build could be made at all. The notification extension asked for permission to send notifications that come from a person, which Apple grants to applications and watch extensions and to nothing else, so signing it was refused outright. The application itself still holds that permission, which is where the extension's notifications get it from.

## 1.0.3 (69) — 11 September 2026

- Fixed: the iOS release build refused to finish. Its licence check found the notice for one package listed twice, once by Flutter itself and once by hand, and the hand-written half had stopped being needed.

- Fixed: removing an account stopped its Web Push registration from working but never gave it up, so the device stayed registered for an account that no longer existed and kept that account's keys.

## 1.0.2 (68) — 11 September 2026

- Fixed: a call ended the moment another conversation of the same account was opened. The server keeps one active session per account, so the chat asking for one took the call's away and closed the connection underneath it. A call now keeps its room; the other conversation goes without the extras a session would have given it, which is the smaller loss by far.

- Fixed: hanging up in the phone's own call screen while the call was still connecting did nothing at all. The call finished connecting with the microphone open and no system screen left to end it.

- Fixed: the screen-capture service kept running after a call ended, telling its owner the screen was still being shared when it was not. It stops now whenever the share does, including when the network takes it away.

- Fixed: a short network drop tore down the connections it was about to come back to. On a call between two people, the side that does not make the offer then waited for one that never came.

- Fixed: one attachment row this build could not read switched attachments off for the whole account, permanently. Such a row is dropped now, the way a row from a newer build already should have been.

- Fixed: a database left behind by an interrupted first start of an older version kept that version's shape while being stamped as current, and a single orphaned row could stop the application from ever starting. Both are repaired at startup instead.

- Fixed: a voice message was deleted when the message it replied to was deleted while it was being recorded, and an incoming telephone call was recorded into it instead of pausing it. A recording too short to hear is refused outright.

- Fixed: a share that arrived while the app was locked was lost for good.

- Fixed: a reply sent from the notification shade spent one of its attempts on every other reply waiting beside it, so five offline replies were thrown away together after eight wake-ups.

- Fixed: pressing enter on a message that ends in a mention inserted a blank line instead of sending it, and a candidate a Chinese or Japanese keyboard was still composing could be sent as a message.

- Fixed: a draft was lost when the room was left within half a second of typing, and switching rooms could write an empty draft over the new room's own.

- Fixed: the conversation pane could be squeezed until its header overflowed, by the details panel on a window under about 1000 px or by a list width restored from a larger screen. The details open as a page there instead.

- Fixed: at 200 % text a sync error covered the conversation and pushed the composer off the screen, a conversation row overflowed with its date, and a short window cut off both the list and the placeholder beside it.

- Fixed: several controls announced themselves only as "button" to a screen reader, and the presence dot and a call tile did not meet contrast.

- The signature check in the release workflow no longer reports success when the tool it runs crashes.

- Fixed: a phone that lost its network kept saying a call could not be joined long after the network was back - and would not start one. The chat came back, the call did not, because only the chat was woken; the room's call connection stayed the dead one it got while offline. It is rebuilt now when the network returns, and NOT while a call is running, so a moment of bad signal during a call does not end it. Both halves were run on a real phone.

- Fixed: an app whose very first start was interrupted could never open its own database again - on that device, for good, and no later version would have helped. The first run creates the storage and then writes its version; a process killed between the two leaves a complete database that the next start read as brand new and tried to create a second time, failing on something that was already there. Such a database is now adopted instead of refused. Found on the iOS simulator that would not start on 7 September and fixed against that exact file.

- A test that could hang for ten silent minutes now says where it stopped. One wait in the jump-to-message tests ran on the real clock with no bound, so a stalled database or network call behind it took the whole run down without a word; it is bounded and speaks now. Nothing in the application changed.

- Sharing from the desktop was watched arriving on a second device for the first time. Pick a monitor in a call and the other side sees that monitor, live; stop it, pick a single window instead, and the other side sees that window. Nothing changed in the app for this - what changed is that it is now known to work rather than assumed.

## 1.0.1 (67) — 10 September 2026

- A pin with an end shows its end. Pinning already asked how long the message should stay up; now the banner says "Pinned until" that moment instead of just "Pinned message", and a pin whose time has passed disappears by itself rather than waiting for the server to get round to it. Where the server sent no end, nothing changes.

- Fixed: after a minimized window came back, the message box stayed dead until it was clicked. The app did ask for the box every time; what stopped it was its own caution. While a window is away the system holds no focus at all, and the app read the system putting the focus back as somebody else having claimed it. A dialog or another editor still keeps what it has. Found by minimizing a real window rather than by reading the code.

- A call on the desktop keeps going while the window is minimized, and this is now measured rather than reasoned about. A real call was started from the Windows client, the window was minimized for seventy-five seconds through the system, and the other side watched the server the whole time: the seat, the session and the published audio and video flags never moved, and the call was still there when the window came back.
- Fixed: every desktop call raised two errors nobody could see. The app asked Windows for the audio-focus notifications only Android and iOS actually provide, once when joining and once when leaving. Nothing broke for the user, but the errors were real and are gone.
- Fixed: closing a window during a call could end in a database error. The call cleans its own session up as the window goes away, which sometimes lost the race with the database closing. The cleanup is now allowed to fail quietly; the leftover it removes is one the next start clears by itself.

- An iOS notification says which conversation it came from, and that is now shown on a simulator rather than argued from the code. Until now every push arrived as a banner from the application, because what the phone decrypts carries the room's token and never its name; the app now leaves the names it knows where the notification extension can read them, and the banner is attributed to the conversation. A room the app has not seen yet still gets the ordinary notification rather than none.
- Large text keeps the conversation name in the header. The rule that gives the name its share was already written to grow with the text size, but nothing checked it; at 200 % the header now provably folds its actions into the menu instead of squeezing the name out.
- Picture bubbles fit their picture, confirmed on a phone. A very wide screenshot used to sit in a tall mostly empty bubble and a portrait one in a bubble far wider than itself; both extremes now wrap tightly, and a picture with a caption is laid out exactly like one without, only taller by its caption.
- Call reactions are covered by tests that actually press the button. Two reports said the round control beside Raise hand did nothing; neither could be reproduced, and the reason they stayed open is that every test asserted the button existed without ever pressing it. Pressing it, choosing an emoji and refusing to open while the call is still connecting are all pinned now.
- The call screen is covered by the accessibility audit the other screens already had. Nothing was wrong there today; the point is that a future control without a spoken name now fails a test rather than reaching somebody in a live call.
- Widget tests that wait for real work wait on a clock, not on a count. Two of them failed intermittently in a loaded run and passed alone, because two hundred five-millisecond waits is a budget of one second and one second is not enough while a build is running. A stuck test still fails, and now says how long it waited.
- The conversation name has room in the chat header. Next to the back affordance, the avatar and the call controls it was shown at the app bar's own title size, which on a phone left eleven characters of it - a room called "NCloudTalk Test 2" read "NCloudTal...". It now uses the same size the wide header already did.
- A missed tap in a widget test is an error where it happens. Tapping a row below the test surface only warned, so the test went on waiting for something that would never come and failed as a timeout somewhere else entirely; that sent two people after a phantom defect. The whole suite runs unchanged with the stricter setting.
- `flutter test` in one checkout queues instead of colliding. Two runs fight over one native asset, and the loser reports a permission problem that is really a lock - and a killed run used to leave the checkout unusable until someone found the orphaned process. The wrapper names the run it waits for and steps over a lock whose owner is gone.
- The push gateway check no longer fails a good Windows build. The gateway is read only on iOS and macOS, so the compiler drops it from a desktop build; the check now says that instead of reporting a missing origin.
- The macOS build may open the camera in a call. Its sandbox carried the microphone entitlement but not `com.apple.security.device.camera`, and `Info.plist` had no `NSCameraUsageDescription`, while the call screen offers the camera on every platform without a guard. A macOS tester on 1.0.0 (66) therefore had audio only; this package carries both, read back from the notarised build itself.

## 1.0.0 (66) — 9 September 2026

The first release that carries a 1.0 number. It is not a rewrite: it is the point at which the client covers the conversation, call, attachment and notification surface it set out to cover, on Android, iOS, macOS and Windows, and the version number stops being provisional. From here the numbering is ordinary — patches and minors, and the build number always goes up.

- An Android call is now a call the phone knows about. While a call is joined the system holds a record of it, so a headset's hang-up button ends the call, another calling app is told the line is busy, and an incoming telephone call is arbitrated against the Talk call instead of landing on top of it — the Talk call is asked to wait rather than dropped. Hanging up in the system's own call UI leaves the call on the server as well, so no seat is left behind. A phone too old for the interface, or one whose manufacturer refuses it, makes and ends calls exactly as before.

- Somebody who has not joined the call can be rung from the participant list. The list now names who is in the room but not in the call, and one tap asks the server to notify them. Only real accounts are offered, never yourself and never anyone already in the call.

- A conversation made for an event or an instant meeting can be kept, so it outlives what created it. The action asks first and appears only where the server would accept it. A temporary phone conversation is kept as a permanent phone one rather than becoming an ordinary conversation, and the app says which of the two happened instead of guessing.

- Every reminder still waiting on you is now in one list, across all the accounts that are signed in. The entry in the conversation-list menu opens it; a row says when the reminder is due, which conversation it points at, who wrote the message and what it said, and the account it belongs to as soon as there is more than one. Tapping a row opens that message in that account's conversation, and a row can drop its reminder without opening anything. The accounts are asked a few at a time rather than all at once, and one account that cannot answer — signed out, or a server that is down — costs only its own rows: the list shows the others and names the one it could not read. Two accounts holding a reminder on the same message is an ordinary thing on the same server, and the two rows stay apart from each other.

- A meeting can be scheduled from a conversation. Pick one of your calendars, a moment and how long it lasts, and the server writes the event, puts the conversation's call address into it and invites the participants. A moment in the past is refused before anything is sent, and the button locks itself on the first tap: the server writes a second event if it is asked twice, so when an answer never arrives the app says to check the calendar instead of trying again.

- Local diagnostics now report the push path the device is actually set to, instead of always reporting the Web Push one. On a device registering through the proxy that state is legitimately empty, and the screen read it as a broken registration. It now shows the stage, what a retry is heading for, the last error class, whether the device has been given a push token at all and whether a step is in flight — and says plainly when the proxy is selected but nothing is registering. No token, key or address is shown.

- On Android the screen now blanks while the phone is at the ear during a call, and comes back when it is moved away, the way a telephone call does. It applies only to a call on the earpiece with no picture in it; the loudspeaker, a headset, a camera or a shared screen all keep the display on, and a device without a proximity sensor is unaffected.

- A location can be picked on a map instead of only being read from the device. The new entry in the attachment menu opens a picker where a point is chosen by tapping or dragging the map, by typing coordinates or by searching for a place by name, and it can be given the name the conversation will show. Only the "use current location" button asks for location permission, so a refused or switched-off GPS still leaves every other way of picking working. The map background is fetched from OpenStreetMap only once it is asked for, because fetching it tells them which point is being looked at, and the picker works without it. The coordinates 0, 0 are refused instead of sent, and closing the picker sends nothing.

- A moderator can export who the server recorded in the call that is running, including anyone who has already left it, straight from the participant list. The file is written as a spreadsheet-safe CSV: a name that starts like a formula is exported as text, and accented names stay readable.

- A moderator can invite people to a conversation from a CSV file of e-mail addresses. The file is always shown as a preview first — how many would be invited, how many are duplicates, and a plain statement that nothing has been sent yet — and only a second, deliberate tap really sends the invitations. A file with a bad row is refused whole and names the lines, a file bigger than 512 kB is refused before anything is uploaded, and a send whose connection dropped is reported as uncertain rather than repeated. Invitations can also be sent again, to everybody who was invited by e-mail or to one of them from their own menu entry.

- The Windows install script no longer mistakes a backup of the app for the app. It used to pick whichever copy sorted first, which on a machine with a backup folder meant installing into the backup, deleting the real program folder and leaving the Start Menu pointing at nothing that starts. It now keeps the place the Start Menu shortcut already names, ignores anything sitting in a backup directory, and checks a folder really is an installation before deleting it. `-DetectOnly` says where it would install without touching anything.

- A text or Markdown attachment opens inside the app instead of being handed to another one, with its markup left as text rather than interpreted. A very long file shows its beginning and says so, an unreadable encoding still opens, and passing the file to another app stays one tap away.

- Pinning a message asks how long it should stay pinned: until somebody unpins it, an hour, tomorrow morning or a week. Dismissing the question pins nothing, which it should not, because a pin replaces whatever the conversation had pinned before.

- A conversation can be pinned to the Android home screen from its own menu, where until now only the four most recent ones appeared by themselves. The action is offered only where the launcher accepts pins, and a pinned conversation is not affected by the recent list changing.

- Your own absence can be set, edited and cleared from the profile, where until now only somebody else's was visible. Both days are inclusive, and a colleague standing in is offered only where the server accepts one.

- A moderator can decide who may find an open conversation: only the people in it, or anyone with an account on the server. The current scope is read back from the server, and where an instance already publishes a conversation to guest accounts, that setting stays visible and can be taken back.

- A picture is shown even when the server has one broken preview of it. A server can keep a record of a preview it can no longer open and then answer with an error page that claims to be an image; refusing that is right, but the picture used to be lost with it. The same picture is now asked for at half the box, which keeps its shape, and a preview that only fails for a moment is asked for again instead of standing as a failure.

- Opening a picture full size falls back to the size the chat already shows when the server has no larger preview of it. Tall screenshots opened to an error message before, even though the same picture was visible in the conversation behind it.

- Escape closes an opened picture on the desktop and returns to the chat, the same action the close button takes. The conversation and the window stay where they were.

- A call with few participants now fills the view. The tiles take whatever a shared screen and the controls leave over instead of sitting in the top third of a black screen; once a tile would become too small to read, the grid keeps its shape and scrolls as before.

- Any participant tile or shared screen in a call opens full size in the call view. Back, Escape and a visible button return to the grid, the expanded frame is never cropped, and grid tiles keep filling their own space. A participant who leaves, or a share that ends, closes its expansion; the scroll position of the grid survives the round trip.

- Starting or accepting a call opens the participant grid after admission. Late completion cannot replace a newer route or activate its camera. Covered or ended call views do not arm picture-in-picture. An ended pinned call shows a private end card until the window is expanded or closed, instead of revealing the chat underneath.

- Calls reacquire a live signaling session after permission dialogs. Ended sessions cannot be reused just because their Talk session ID still matches; terminal signaling stops media instead of leaving it waiting indefinitely.

- Explicitly enabling video promotes the Android call service to camera mode. Video can continue while the app is hidden; audio-only calls do not request camera access. Camera permission or service errors leave audio running and show a localized explanation.

- Android call audio uses an ongoing microphone foreground service so the system keeps its network access when the screen sleeps or the app is hidden. Permission, foreground admission and per-call cleanup are checked before opening the microphone; a retry cannot stop a newer call's service.

- Android WebRTC gathers through the system default route instead of binding sockets to conflicting physical and VPN interfaces. VPN policy and the existing relay preference remain in effect.

- A newly confirmed HPB session re-announces existing call membership once, including admission after room-session renewal. Ordinary participant updates do not trigger repeated announcements.

- After an interrupted media exchange, HPB reconnects with fresh signaling authority instead of resuming an ambiguous media session. Old media frames are not replayed; clean resumptions keep their existing session and peers.

- Outgoing calls show joining progress and admission failures before the server reports a running call. Existing call errors remain visible while transport status refreshes, and a joined call keeps its Leave action.

- A rejected call session is renewed once before retrying a definitive 404. Shared room holders remain intact, stale responses cannot restore old cookies, and signaling is rebound before the microphone starts. Uncertain call mutations are not retried automatically.

- Failed HPB subscriptions request a new server offer instead of publishing their receive-only media description over the caller's outgoing stream. Retired subscription messages and callbacks cannot alter the replacement connection; the publisher and screen sharing remain intact.

- Image attachments fit their decoded aspect ratio within the available width and height limit, including missing or stale server dimensions and EXIF rotation. Image-only and captioned messages share one bounded filename below the preview. Warm previews reuse their decoded size, and etags isolate changed files. Retry clears the exact RAM and disk entry after pending loads finish, so an old request cannot restore a corrupt preview after eviction.

- History scrolling preserves a visible message when existing rows change height or the viewport is resized. Layout corrections run before painting, retain newer user scroll input and do not stop flings. Newer messages in the separate arrival sliver and the newest boundary keep their existing behavior.

- Returning to a desktop window restores focus to its visible, writable chat composer without changing the draft or selection. Dialogs, other editors, newer focus choices and blocked conversations retain control; queued focus cannot cross room changes or disposal. Initial root-room focus and mobile keyboard behavior are unchanged.

- Background reconciliation, relay baselines and attachment-path repair now defer reads on legacy servers until that account and room have an active reader. Modern servers keep passive synchronization. Deferred attachment confirmations retain their retry budget and resume when reading resumes; headless text sends still drain without clearing notifications. Reader return during cancellation no longer loses the relay wake-up. Explicit navigation and history reads remain bound to the original pane throughout async work.

- A late send failure no longer restores a draft into a disposed composer or another conversation after switching rooms.

- Call-session recovery now refreshes conversations with the active account's session cookies and rejects stale responses after that session ends. A cancelled full refresh cannot reuse an old cached session. Inactive room metadata remains valid for activation, but its sentinel session ID can no longer be sent to HPB. Server-selected signaling and the separate TURN privacy policy are unchanged.

- Relay trust now requires a fresh HTTP synchronization started after its current session and a confirmed database merge at the stream end. Lobby, read-marker-only responses, stale 304s, exhausted page budgets and repeated intervening traffic no longer count as convergence. A session replaced during synchronization automatically starts its own baseline afterward.

- Relay messages queued behind an attachment or refresh can no longer advance the chat cursor past an unverified HTTP gap. Trust is withdrawn in the room mutation queue and checked again before each merge, including after a session change during preparation. HTTP fallback restores the missing messages and their server-provided attachment paths before relay delivery resumes.

- Inactive chat panes pause live reads on older servers that cannot preserve notifications during fetching. Returning to the chat resumes reading; modern servers keep passive synchronization. Shared polls stop only when their last active reader leaves, and cancelled reads do not persist a network error. Resuming an idle reader revalidates its account and capabilities before any request. Non-live reconciliation and real idle/call acceptance remain open.

- Covered chats no longer claim presence just because the app window remains active. Visible root/thread panes share room ownership, while a joined call retains its own session. Returning to the chat restores its presence. Dialog-covered chats do not mark new messages read or emit queued screen-reader announcements. Navigation and ownership regressions pass, as do 2,298 Flutter tests with five skips, full analysis and a Windows debug build. Real call continuity and the remaining idle compatibility checks are still open.

- The message field is free again as soon as a message has been written down, instead of staying disabled until the server has answered. The next line can be typed and sent while the previous one is still on its way, and the queue keeps the order it was typed in, so a later message cannot appear before an earlier one that is still unresolved. A message the application refuses to take is put back into the field with the reason; one it has taken is delivered by the queue, survives a restart and is never sent twice.

- An administrator can see the health of every bot installed on the server. The new entry in Settings appears only where the server publishes the list, and a row names the bot, whether it is switched on, the host its webhook points at and — only when the server has actually counted a failure — how many there were, when the last one was and the reason the server recorded. A bot that has never failed shows no error area at all. An account that is not an administrator of its server is told exactly that instead of being shown a failure, because that is the server working as designed. The full webhook address never leaves the decoder, only its host: the address can carry a token, and this screen is meant to be readable out loud. A bot whose providing app has been switched off reads as exactly that, with the reason the server gives, rather than as a bot that is failing — the server invents a failure count for it — and rather than breaking the list it appears in.

## 0.1.0 (65) — 7 September 2026

Android alpha is published through the Google Play Publishing API, which reports version code 65 completed. The local Windows installation is updated and its account data preserved. Both were built locally, not through CI. TestFlight build 65 became available on 8 September after the BroadcastExtension App Group assignment was corrected. Archive/export and all four signatures passed on the local Apple build host. The official API reports VALID and IN_BETA_TESTING for both internal and external testing, with verified group membership and Czech/English notes. No Apple build or upload used CI. This release follows an explicit immediate-release exception; incomplete TODO items are not counted as completed release points.

- Idle-presence handling is in progress: a focused window releases chat presence after two minutes without user input. Keyboard, pointer, touch, accessibility and software-keyboard text/content input renew activity; incoming updates and restored drafts do not. Joined calls keep their session. Passive-capable servers no longer have notifications cleared by chat fetches, and automatic read markers require an active, visible chat. Hidden-route signaling, legacy-server behavior and final multi-device acceptance remain open; this is not a completed or published release point. The reviewed core passes 2,287 Flutter tests with five skips, full analysis and a Windows debug build.

- Permission administration has validated request/response and HTTP transport support for room defaults, individual attendee rights and @all permissions. It preserves inheritance versus explicit restrictions, enforces advertised and forced masks, and rejects successful responses for a different target. Twenty-one new protocol and seven network cases pass; the complete protocol suite has 1,154 passes and local Flutter has 2,247 passes with five skips. Role-aware service admission now revalidates the account, server policy, moderator role and attendee identity, then verifies mutations by fresh reads. Default changes require confirmation of the attendee-override reset, and editing a self-joined attendee requires confirmation of regular membership. Ambiguous writes are not replayed automatically. Thirty new service tests pass; the full Flutter suite has 2,277 passes with five skips, clean analysis and a successful Windows debug build. Editors and live two-user acceptance remain in progress.

- New group/public conversations can use server presets and initial passwords. The form shows the resulting settings and locks forced values; switching presets starts from the server defaults instead of retaining the old preset. Password policy errors stay in the form, while an uncertain create disables repeat submission. Partial invitation failure still opens the created room. Fresh policy, credential and account checks protect submission. Existing rooms can become public with a password in one request. A fresh read confirms the result because the mutation response may contain stale password metadata. Making a room private retains its stored password; reopening explains that behavior. Server-wide recording-consent policy is shown without replacing the room's stored preset preference. Live creation, public/private transitions, preset readback and original web settings checks passed; owned test rooms were removed. All 2,240 local Flutter tests passed with five skips, alongside 1,133 protocol tests and full analysis. Windows release, Android release, signed macOS and iOS simulator builds passed; Apple checks ran on a Mac, not CI. The local Windows verification installation retains build number 64 and is not a new store or tagged release.

- Conversation polls now support closing, reusable draft management and CSV/ODS export through the system save dialog. Publishing a draft creates a new poll and keeps the template. Current role, author, credential and thread checks protect every operation; uncertain writes are not retried automatically. Poll dialogs survive chat-cell recycling after closing or voting, while leaving their account, room or thread disables further actions. Header rendering uses cached eligibility without starting permission requests. Two-account live service tests, official web readback and the Android draft/vote/close/save flow passed; saved export bytes match the app output.

Poll batch verification at `fce2b359`: 2,186 Flutter tests passed with four skips, all 1,120 protocol tests passed, and full analysis, checks-only CI and the Windows debug build succeeded. Signed Android, macOS and iOS simulator test builds succeeded; Apple verification ran locally on a Mac, not CI. iOS startup and eleven final Mac regression tests passed. Authenticated Apple poll and native-save interaction remains unverified by this batch.

Earlier locale/call batch verification: 2,143 Flutter tests passed with three skips, all 1,107 protocol tests passed, and analysis and the Windows debug build completed successfully. The Android release-signed test APK verified language changes and restart without removing the stored account. A service ANR on both the old and new emulator builds remains under separate investigation.

- Calls are refused before joining or opening media when the server requires end-to-end encryption this app does not implement. The reason is shown in English or Czech, and rejected native answers release their exact call ID. A server policy change cannot retain a call session the app already owns. This is an unsupported-call guard, not support for encrypted call media. The explanation also appears when starting the first call in a room. A pending video join cannot turn the camera on after switching rooms or accounts.

- Device languages without a translation now fall back to English instead of Czech. Supported language and region variants still follow the device's ordered preferences, including changes while the app is running.

- Desktop screen sharing now lists monitors and windows and requires an explicit selection and confirmation. Capture failures are shown without ending the call, and leaving during capture startup discards the late track before it can be shared. The picker and call integration pass 75 targeted Flutter tests. The local WebRTC patch preserves the selected monitor on older macOS, rejects a display that disappeared and reports capture startup failures. Native macOS tests pass 23 cases; the real-frame probe is skipped when Screen Recording permission is absent. Pending native startup still has to return before call cleanup can finish.

- The Gradle wrapper now carries its executable bit, allowing the Android unit suite to start on Linux CI. Manual CI runs can also run only the Ubuntu checks, without rebuilding Android, Linux and Windows distribution files.

- The macOS workspace now includes its CocoaPods project and locks the WebRTC plugin and native SDK. These changes had existed only on the build machine. All 17 macOS native tests have now run successfully with Apple Development signing. The previous launch failure came from an ad-hoc signature carrying restricted entitlements; the README documents the working test command. The same missing CocoaPods workspace link and WebRTC lock entries have been recovered for iOS. On the combined capture tree, signed simulator runs pass all 40 Runner tests and all 6 ShareExtensionTests.

- Cancelling a Windows update download now returns even when the server stops responding. The deadline stops the HTTP transfer, waits for temporary-file cleanup and prevents a late download from becoming an installable update. Waiting for a TLS handshake is bounded too; closing the underlying stalled TLS socket remains a known Dart runtime limitation. The transfer tests also use separate temporary directories so concurrent test files cannot delete each other's downloads.

- Nothing users see: the part of the iOS share extension that actually takes a file out of the share sheet now has tests — six of them, run on a real simulator. It had none, while the code it hands the file to had six, so everything proven was downstream of something unproven.
- Nothing users see, and it turned out to be nothing wrong: four tests of the iOS notification-route store looked broken. They were not. Both suites were run twice on a Mac, on one simulator, changing one thing between the runs: signed, 39 of 39 and 6 of 6 pass; with signing switched off, exactly those four fail and nothing else does. Unsigned bundles lose their signature — the log lists each `_CodeSignature` it removes — and with it the entitlement the keychain needs. What is real is that the build pipeline runs neither suite and never has, so they had been red in the one place anybody looked without anything to say so. The pipeline runs both now; the commands it runs are the ones that passed, but the pipeline itself has still not run.
- The README now says how to run the tests, and says the true numbers. It had been claiming 354 Flutter tests and 569 protocol tests; there are 2071 and
  1105. It also carried the SHA-256 of a debug APK from somebody's build directory and a note about a machine waiting for a reboot, neither of which is a fact about the repository. The new section names the trap that had kept the count from being rechecked: `talk_protocol` is a pure Dart package, and running it with `flutter test` turns seven passing tests red for no reason other than the runner.
- The repository has a `CONTRIBUTING.md`. The README had linked to one since the beginning and it had never existed: `.gitignore` hides every uppercase Markdown file at the root, so the file could be written and would silently never be committed. Seven more links, in the architecture documents, pointed at research notes that are not published; they say so now instead of pretending to be links.
- **Reacting was denied by half the project.** The client stopped reading a server's `permissions: 0` as "nothing allowed" when that defect was fixed, but the Python validator that mirrors the same rule for the contract fixtures did not — and the fixture written for the fixed behaviour had been sitting red ever since, because no pipeline had ever run those validators. Nobody would have seen it. The rule now matches the client, and the pipeline runs all thirteen validators; putting the defect back was tried, and the step fails.
- The commands the architecture documents give for running those validators are commands a reader can run. They had been written with a local token-proxy wrapper and absolute paths into one machine's SDK directory, so every documented verification in the repository was unrunnable by anybody else. The repository gate now rejects both, and was checked by reinstating the leak.
- The secret scanner runs in the pipeline, and is no longer red. It had been failing on a test's fixture token — the word `secret` in an assertion about URL-encoding, not a credential — and since nothing ran the scanner, nothing said so. The fixture is reworded rather than the rule relaxed; a planted credential still trips it. The two suites that test the gates themselves run now too.
- The Android unit suite runs in the pipeline: 68 tests covering the share inbox, push state machine, notification filter, call audio focus, contact picker and attachment saver. They were green and had simply never been part of a build. Nothing about them changed.
- The repository gate now says which half of itself it ran. Its list of the operator's own hostnames cannot be committed — it would publish the strings it exists to keep out — so on a build server that half matched nothing while the summary read the same as a complete local run. It names the scope now, and the pipeline restores the list from a secret when one is configured.
- That gate now has a test. Each of its eight rules is probed against lines it must reject and lines it must not, because a rule that matches nothing reports the same "no findings" as a clean repository — and one rule had shipped that morning in exactly that state. Breaking a rule on purpose was tried; the suite catches it.
- **The lobby deadline is written the way you read dates.** It had been `2030-01-01 01:00` for everybody, and the code comment beside it said to localize the label once the app needed to read naturally in more than one language — which it had for weeks. It now uses the date and time formats the system already carries for Czech and English, including whether you use a 24-hour clock.

## 0.1.0 (64) — 7 September 2026

Twenty-six items, and most of them were found by reading rather than by using: two read-only audits took the falsifiable sentences out of the project's own notes and checked them against the code. Nine defects came out of that, and the worst of them had been shipped for weeks without anybody noticing.

- Fixed: the settings asked the server about relay servers far too often. After the settings screen had been opened once, every arriving message sent another request for the rest of the run. It is asked once now, when the screen needs the answer.
- Fixed: an account that had not synced yet had no calls section in the settings at all, because there was no conversation to ask the server about.
- Fixed: repairing a message no longer clears the room's notifications. A voice message that failed to download re-reads that one message, and the re-read was marking the whole room's notifications as read on the server.
- Fixed: a voice message that fails to play says so at once instead of leaving the play button dead while it tries to repair itself.
- Changed: the call banner no longer says "HPB" or "MCU". It now says the call runs through the built-in signalling or through a separate signalling server, and a server this app cannot join is described in words.
- Changed: eighteen pieces of Czech text corrected — "v cache" and "outbox" replaced with Czech words, "klasifikovaných" (which means "graded") replaced where "utajovaným" was meant, "Note to self" translated, a stray informal "ty" made formal like the rest of the app, and several sentences that were missing a word.

- Fixed: a file you had sent yourself and could not open now opens on the first tap. Build 63 repaired such a message only when a voice message in it was played; the same repair now happens when any attachment fails to download, so nothing has to be tapped twice.

- Fixed: on a desktop window between roughly 720 and 920 points wide, the conversation list vanished the moment a conversation was opened and could not be brought back — the button for it flipped a setting the narrow window overruled again, so pressing it twice changed nothing and no other conversation could be picked. The list no longer folds itself; only the button folds it, and the button now always works. Reported on the desktop and found earlier on a 7-inch tablet in portrait.

- Changed: 24 Czech progress messages now name the action rather than speak in the first person, including server checks, attachment downloads and joining calls.
- Changed: Czech terminology is now consistent for notifications, camera use, waiting rooms and breakout rooms. Photo capture and video-call cameras use distinct terms.

- Added: the desktop application can now install an update it finds. It offers to download the Windows installer from the release, checks the file against the release's own SHA-256 list before anything is run, and asks a second time before starting it. A file whose checksum does not match is deleted and the update refused. macOS is deliberately left with the link alone — an update there has to be notarised, which a downloaded file is not. Off by default, as the check itself is.
- Fixed: the screen share is offered on Windows, macOS and Linux. The button was drawn only on the two phones although the engine can capture a desktop screen, so on a desktop the feature simply was not there.

- Nothing users see: a whole call now runs in the test suite over a real socket, against a stand-in Talk server — joining, a second participant arriving, video, a screen share started and stopped, and leaving. It carries no media, which no automated test can, but every message the application sends is now checked on the wire rather than against a mock.

- Fixed: everybody else in a call could see that this application's users were sending sound and picture, but not that their microphone was on. To anyone watching from the Talk web client they sat there as a muted avatar while their voice was arriving and being played — measured with 1684 video frames decoded beside an avatar that never changed. The application now opens the channel Talk uses for that and says when the microphone and the camera go on and off, and when somebody is speaking. It has not yet been watched from the other side, so the avatar turning into a live tile is expected rather than seen.

- Added: a moderator can start and stop the recording of a call, where the server offers recording at all. Everyone else does not see the button. Nobody has recorded a real call with it yet — no server here has a recording backend — so it is the button and the request that are proven, not the recording.

- Fixed: four failures that used to disappear without a word. The worst could empty the whole list of saved conversations and look like a server that returned nothing — it says how many it dropped and why now. A poll could also quietly vanish from the attachment menu after a passing glitch, and neither the log nor the crash reporter said anything at all.
- Changed: every one of the 932 pieces of text in the app was read in both languages, and twenty-one were wrong. Four spoke about a woman as though she were a man. "Vlastní proxy" said the proxy was yours when it is the app's. One asked you to leave a call in a phrase Czech does not use that way, and one sentence was still on first-name terms with you while the rest of the app was not. The audit before this one had reported covering everything while reading about two thirds of it, which is why it was done again and counted out loud.
- Fixed: the settings could tell you that removing an account is not supported yet. It has been supported for weeks.
- Changed: seven call banner messages now describe the connection instead of calling it a "transport". They say whether the call uses this Nextcloud or a separate call server, and when that connection drops.
- Changed: the first screen a new person sees no longer says "cache". It said accounts, cache and background work stay strictly apart; it now says accounts, their stored data and background work. The word survives only where it names what will actually be deleted.
- Changed: the English settled on one spelling. It had been mixing British and American — "colour" and "licences" beside "favorites" — and now reads British throughout.
- Added: the app lock works on Windows and macOS. It was offered only on phones, and the desktops were never even asked whether they had Windows Hello or Touch ID — the plugins for both had been shipped and registered all along.
- Fixed: four dialogs could not be answered at 200 % text, because their buttons were pushed off the bottom of the screen: creating breakout rooms, sending a message to all of them, and the two that ask before an update is downloaded and installed.
- Fixed: the call controls ran off the right edge of a phone once the recording button joined them. The strip in the banner above a conversation was the one being cut off — eight buttons on one line — and it had never had a test. Both it and the call screen's own controls break onto a second line now.
- Fixed: on a server that lets a moderator take reactions away, NOBODY could react — not the people whose reactions had been taken away, everybody. The application read the server's "use the usual permissions" as "this person may do nothing at all", and a reaction is the first thing that falls off that cliff. The same mistake also hid a thread's notification setting, refused to share a location, and refused to create a poll — for every ordinary participant, on every server that names permissions at all.
- Nothing users see: an incoming telephone call on Android 11 now has a measured answer instead of a guess. It mutes what this application is sending 34 ms after the phone starts ringing and unmutes it 100 ms after the ringing stops, and the call it interrupted survives. It had been recorded as untestable without a physical phone below Android 12.

## 0.1.0 (63) — 6 September 2026

Twenty items, and all but three of them were found by USING the application — on a Galaxy S9+ with a real account, on a tablet, and on a phone turned sideways. The store pictures were remade in the same evening, from a server that exists only for taking them.

- Changed: forwarding a message now shows the conversations themselves — avatar, name and the last message — with a search box once there are several, instead of a bare list of names. The sharing screen was rebuilt that way earlier; forwarding does the same job and now looks the same.
- Fixed: the conversation details offered to add somebody to a conversation that cannot have anybody added — your own notes, or a one-to-one. Choosing a person there only failed afterwards. The button is no longer shown where the server would refuse it.
- Fixed: attachments could stop working altogether after an update, and stay that way. A file left waiting in the send queue from an older version could make the whole attachment machinery fail to start, and the message box then said attachments were temporarily unavailable for good. Such a leftover is now discarded instead.
- Fixed: on Android 10 and 11 the microphone stayed open for the whole of an incoming telephone call. It now closes while the phone rings and opens again when that call ends, the way it already did on Android 12 and newer.
- Fixed: a voice message arrived at everybody as a plain file, without a waveform or a length. The recording is now in a format the server files as a voice message; it is a larger file for the same length, so a long recording takes longer to send.
- Fixed: an attachment you had sent yourself could never be opened or played again. The app kept the path the file has inside the share instead of the one it has on the server, so every attempt ended in a silent failure. Messages that already carry the wrong path are repaired the first time a voice message in them is played — see below.
- Fixed: on a phone the conversation header had no room left for the name of the conversation. Five buttons took the width, and depending on the display size the name was cut to a few dots or was not there at all. The name now keeps its room and the buttons that no longer fit move into a menu, the call buttons last.
- Fixed: when a voice message in a conversation could not be played, the app said the recording preview could not be played. That is the wording for the clip you listen to before sending it; a message that already arrived is not a preview.
- Fixed: a voice message that could not be played is now repaired instead of staying broken. Messages sent from an older version kept the wrong address of their file, so playing them always failed; the app now asks the server for that one message and plays it. Files sent from an older version still need the conversation's history to be cleared.
- Fixed: "always use a relay server" is offered only where the server has one. A Nextcloud whose administrator set up no relay left the switch with nothing to use, and a call turned on with it could not connect at all. The setting is now hidden on such a server, and a call never forces a relay that is not there.
- Changed: the notification setting no longer names an internal service. It said notifications go "through nks-talk-notify", which means nothing to anybody outside the project; it now says they go through the application's own notification service.
- Fixed: the application could open on an empty screen with nothing to press — on a tablet, and on an ordinary phone turned sideways. In a window wide enough for two panes but too narrow to give a conversation room, the conversation list was hidden even though no conversation was open, leaving only "Select a conversation" and no way to select one. The list is now hidden only while a conversation is on screen.
- Changed: Czech diagnostics now use the localized term for cache consistently with the rest of the interface.
- Fixed: the last conversation in the list is no longer left under the compose button. At 200 % text a short list does not scroll, so the last room's message could not be moved out from under it.
- Changed: the pictures on the store page are new, and none of them shows a real person, a real conversation or a real server any more. They are taken from a server that exists only for that, so a picture cannot leak what it should not. The listing gained tablet pictures and an English version.
- New: the desktop can tell you when a newer build has been published. It is off until you turn it on in the settings, because the check asks GitHub and that tells GitHub the installation exists; when it finds something newer it offers the release page. Nothing is downloaded or installed for you, and the setting does not exist on Android or iOS, where the store updates the app.

## 0.1.0 (62) — 6 September 2026

A repair of build 61, which went out the same day and could not be opened at all on Android 10 and 11. Everything else here landed after 61 was tagged.

- Fixed: on Android 10 and 11 the app did not start at all — it closed the moment it was opened. A class the call code needs names a listener that only exists from Android 12, and naming it was enough to stop the whole screen from loading on an older phone. Found on a Galaxy S9+; every build up to and including 61 is affected.
- Fixed: sharing a file into the app offered accounts whose server does not take attachments at all, and then failed after the conversation had been chosen, blaming the account. Such accounts are no longer offered for a file, and if none is left the screen says why.
- New: a call on an iPhone keeps going in a small window when you leave the app, the way it already did on Android. The window shows a shared screen if somebody is sharing one, otherwise the first participant sending video. Built, but not yet tried on a real iPhone.
- Changed: sharing a file or a link into the app no longer opens a form with two dropdowns. It shows the conversations themselves — avatar, name and the last message — grouped under their account, with a search box once there are more than a few, and what you are sharing written under the title. Threads are offered under their conversation, so a shared file can go straight into one instead of into the room.
- Fixed: the iOS release build could not be produced at all. The licence check that guards a release rejected it because the notice for one package the call code brought in was missing from the iPhone build; the check only runs on an Apple machine, so no other build noticed.
- New: sharing your screen from an iPhone. iOS only lets another process capture the screen, so the app now ships a broadcast extension and the system's own picker starts it; the picture then goes into the call the same way it does from Android. Built and in the app, but not yet tried on a real iPhone.

## 0.1.0 (61) — 6 September 2026

Calls are the whole of this build. Build 60 could carry audio between two people; this one has video, a call view with a tile per participant, screen sharing in both directions, breakout rooms, and it survives a network that drops out from under it. It is also the first build whose calls work on the servers most Nextcloud installations use for them — a separate signalling server, a media server, a TURN relay — rather than only on the built-in path.

- Fixed: removing breakout rooms left them in the conversation list until the next refresh, so for a moment the list showed a set that had already been deleted next to a newly created one.
- Changed: the call no longer offers a camera or screen sharing to somebody whose moderator has turned those off. Pressing them used to open the camera, or walk through the system's screen-recording consent, for something nobody would receive.
- Fixed: someone whose moderator had turned off their camera permission could not join a call at all — not even to listen. The app asked to join with camera and microphone regardless of what it was allowed to use; it now asks for what the participant may actually publish.
- Fixed: a short network drop no longer ends a call. Going through a tunnel, or a hand-over between Wi-Fi and mobile data, used to end the call outright with "the call signalling ended". The call now waits for the connection to come back, rebuilds itself and picks the other participants up again — sound included, without anybody having to rejoin.
- Fixed: sharing your screen now works in calls that go through a media server, not only in direct ones. The other participants were never told a screen had appeared, and the media server's reply to the share was being discarded, so nothing was ever shown. Both directions were measured between two devices in one call.
- Fixed: a request that timed out could still take the application down moments later. A connection that failed after the app had already given up waiting for it had nowhere to report to and ended the process; the same held for a failure in the background synchronisation loop. Both are handled now, and a reply that arrives too late no longer holds its connection open.
- New: breakout rooms can be filled three ways, not one. When a moderator creates them they choose whether the server spreads everyone evenly, whether they assign each person to a room themselves, or whether people pick a room for themselves. In that last case anyone in the conversation can move to another room from its details while the session runs.
- New: an incoming call rings on iOS even when the app is not running. The call arrives as a VoIP push and the system's own call screen answers or declines it; answering joins the room straight away. Needs the push proxy to have the device's PushKit token, which the app now registers alongside the ordinary one; a device that has none still gets the call as an ordinary notification rather than not at all.
- Fixed: a call on iOS kept its audio only while the app was in front. The build declares the background audio mode now, so leaving the app no longer silences the call.
- New: Settings → Calls → "Always use a relay server". Calls then go through the TURN server your Nextcloud administrator set up instead of connecting directly — slower, but it gets through a network that blocks direct connections. Off by default, and it applies to the next call.
- New: a mute button in the call banner. It closes and reopens the microphone without renegotiating the call, and a microphone the user closed stays closed when a telephone call ends.
- Changed: the maintainer notes, the CI comments and one contract fixture no longer name the owner's machines, addresses, accounts or test servers; roles and `example.invalid` hosts stand in for them ahead of the repository going public. No code path changed.
- Fixed: a call survives a network change. When the connection to a participant fails (Wi-Fi to mobile data, a short outage) the app renegotiates it in place instead of sitting on "Connecting…" until you leave.
- Fixed: leaving the app during a call (the home gesture, a switch to another app) no longer ends the call. The room session that carries the call used to be released together with the conversation's presence the moment the window lost focus.
- Fixed: a call no longer dies, and later calls no longer refuse to negotiate, after one signalling batch whose delivery was unknown. The signalling now opens a new room epoch instead of raising a flag nothing cleared, the peer connections are rebuilt, and polling — which used to stop silently on the stale pull — restarts. Applies to the built-in Talk signalling; the high-performance backend path is unchanged.
- New: breakout rooms. A moderator of a group conversation creates them (1–20, attendees spread automatically), starts and stops the session, messages all rooms at once and removes them again — from the conversation details. Inside a breakout room anyone can ask a moderator to come over, and withdraw the request; the parent conversation shows that a room is asking.
- New: a full-screen call view, opened from the banner: one tile per participant with their video or initial, their name, whether they are muted or have a hand up, and your own preview among them; the same controls as the banner plus a Leave button. It closes on its own when the call ends.
- Fixed: Enter now sends a pasted or picked attachment that has no caption. Until now only the send button did, so a screenshot pasted with Ctrl+V sat in the composer.
- New: add people and groups to a conversation from its details, with a search that only offers those who are not in it yet.
- Fixed: the call view cut off the button that leaves the call on phone-sized screens.
- Fixed: a live-notification channel that lost its connection could end the application instead of retrying quietly.
- Fixed: sharing a screen through a media server. The answer to the publish arrives from this device's own signalling session, the same way the publisher's does, and was being discarded; the other participants were also never told that a screen had appeared or gone away. Not yet proven against a live media server, which is currently unavailable.
- New: start a call from the conversation header, with or without video. Until now a call could only be joined once somebody else had started it.
- Fixed: the entries about joining and leaving a call now show their time, like every other message. A run of them was impossible to place in time.
- Fixed: signalling messages now carry the recipient in the shape the web client uses, which some servers require.
- New: calls use the TURN servers a server hands out, so a call can connect from a network that blocks direct connections.
- New: on servers with a media server, video is received from and sent to every participant through it.
- New: calls work on servers that use a separate signalling server with a media server. The app publishes once to the media server and subscribes to every other participant, instead of connecting to each of them directly.
- Fixed: a call over an external signalling server no longer refuses to negotiate after the connection has dropped once. A lost session used to leave a flag set for good, which blocked every offer, answer and candidate from then on.
- Fixed: an unfamiliar message from the signalling server no longer ends the call. It is ignored, as is a message this client cannot use.
- Fixed: messages from the signalling server are no longer dropped while this side has something queued to send.
- New: with a Bluetooth headset or wired headphones connected, the speaker button in a call becomes a menu of every audio output, and the call follows a headset that connects or disconnects mid-call.
- New: share this device's screen into a call on Android, from the same controls as the camera. The system asks for consent, a notification shows for as long as the screen is visible, and stopping tells everyone.
- New: a participant's shared screen shows in the call view, full width above the participant tiles, and goes away when they stop sharing.
- Fixed: a participant stopping their screen share no longer ends the call for everyone else. The web client announces it with a message that carries no payload, which the app used to treat as a broken signalling frame.
- New: on Android, leaving the app while the call view is open keeps the call on screen as a small picture-in-picture window with just the participants' tiles; coming back restores the full view. Only the call view does this, a conversation never shrinks.
- New: a participant who mutes their microphone is shown muted in the call view and the participant list (the web client's mute/unmute messages).
- New: turn your camera on in a call from the banner. Your picture goes to every participant (a renegotiation per connection), a mirrored preview shows in the participant list, and a camera that cannot be opened leaves the call as it was — audio only.
- New: a participant who sends video is now seen — their picture appears under their entry in the call's participant list. Every connection offers to receive video; sending your own camera is not part of this build yet.
- New: tap the call banner to see who is in the call — each participant with their name, whether their audio is connected to you and whether their hand is up; your own row shows your mute and hand.
- New: send a reaction into a call from the banner (the same six the web client offers); a reaction from another participant shows on the banner for a moment.
- New: raise your hand in a call from the banner, and see how many other participants have theirs up. Works with the web client both ways.
- New: a speaker button in the call banner on Android and iOS, switching the call between the earpiece and the loudspeaker. An audio call now starts on the earpiece; before, the WebRTC engine's own preference put it on the loudspeaker at every start.
- New: a telephone call now mutes the Talk call's microphone for as long as it lasts. Before, an incoming phone call left the microphone capturing and the other participants kept hearing the room. Android proven on the rig; iOS implemented over `AVAudioSession` interruptions and compiled, awaiting a physical iPhone for the live proof.
- Fixed: two people could not connect a call at all. Opening a conversation activated and dropped its room session twice inside a second, the first signalling pull was answered 409, and the signalling lane stopped for good — so the call joined, opened the microphone and then waited forever. The room session is now shared between its readers instead of replaced, and a short grace bridges the gap between them.
- Fixed: once a call had failed to negotiate, every later call on the same account refused to negotiate too. A "renegotiation required" flag survived a fresh room session and was never cleared; a new room epoch now clears it.
- Fixed: a call whose audio failed left the user as a participant of a call they could not hear or leave, for as long as an hour, and only a moderator could get them out. The seat is now given back the moment the audio fails; the reason stays on screen.

## 0.1.0 (60) — 5 September 2026

The first release built and shipped entirely by CI: GitHub Actions builds Android, Linux and the Windows installer, Codemagic builds the Apple targets, the artifacts and their checksums are attached to this release, and the tag publishes the signed bundle to the Play alpha track and the IPA to TestFlight.

- New: calls carry audio. The app negotiates a peer-to-peer call over the signalling session it already holds, and the join button in the call banner joins the call and opens the microphone. A server that runs an MCU is reported as unsupported instead of being offered a connection nobody would answer, and it is recognised before the microphone is ever asked for, so a call this build cannot join raises no permission prompt. Video, the call grid, the controls and reactions are not in this build.
- Fixed: the call banner could never offer "Join call". Opening the conversation and the banner asking for the call transport raced each other, and the banner's own answer was thrown away as cancelled; the banner then reported that the transport could not be resolved.
- Fixed: a microphone the user had refused was reported as unavailable rather than as refused, so the message named the wrong cause.
- Fixed: on macOS a tap on a push notification could stop opening the conversation. Tearing down the Windows notification service detached the handler from the shared channel that belongs to the push coordinator on Apple platforms.
- Fixed: on macOS a local notification was sent under a method name derived from the host instead of from the channel, so it could reach a receiver that does not handle it.
- Fixed: a live push registration started inside the test environment on macOS, where it had no business running.

Not visible in the app, but part of this build: every document in the repository is now in English, and the four crash reports that build 47 raised have been confirmed fixed and closed rather than left open as known noise.

## 0.1.0 (59) — 4 September 2026

Released from the source `1f3ff22`, tag `v0.1.0+59`. A short batch: two fixes, both from the field — one was reported by a user, the other came to light on the first real run on Linux.

Android: the release APK 93,577,502 B, SHA-256 `381143f880260f74a82cd81093bd4953fe0258c6734ba51a22b5d855b4dde267`, versionCode 59.

Windows: the installer `NKS-Talk-0.1.0-59-windows-x64-setup.exe` 35,492,620 B, SHA-256 `9f9f7fae0209d03eb6422eb3a1be9321f18affd3685612d14c76ddf760b9c401`, unsigned.

iOS: the iPhone 16 Pro Max / iOS 18.6 simulator, the debug build 59 installed and launched, `Runner.app` about 227.7 MiB, the zip 72,533,511 B, SHA-256 `dcf3d7e8370d90eed508ddc8ee601f8b7df8b01cd71d11385a29e4383275fe41`, `CFBundleVersion` 59; the Czech onboarding rendered on screen, including the new button for loading a sign-in code. TestFlight was not uploaded (cadence, the latest is 51).

macOS: `nextcloudtalk.app` about 176.4 MiB, the zip 55,588,774 B, SHA-256 `fb62d81fd43ca5eb7490129b4108b8f8f74797ab78eb56b55041edf07c8b7d2a`, an ad-hoc signature (`codesign --verify --strict` OK), it ran for 3 min 40 s. A screenshot could not be taken, because the Mac has a locked screen; the run is documented through the Dart VM service (a live isolate, a widget tree with the onboarding mounted, a `FlutterView` of 1040×672).

Linux: it was not built separately for this build. The keyring fix below is, however, verified directly on Linux — the state before and after the fix was documented on the test VM.

- Fixed: on a server that is temporarily refusing the application, the application kept asking over and over. When the server says "wait", it now really waits, and it does so for the whole server instead of every part of the application finding out separately. The message now adds that the synchronization will resume by itself.
- Fixed: on Linux the application did not open at all with the system keyring locked — no window came into being and the process just stood there. The credentials are now opened at startup only when there really is something to read.

## 0.1.0 (58) — 4 September 2026

Released from the source `52aecdd`, tag `v0.1.0+58`.

Android: the release APK 93,577,506 B, SHA-256 `f9a51f3b40568806f1490a2e6d478c9fd4a84d99996a0b510619260b9fdb04bf`, versionCode 58; live on the Android 14 emulator: sending from a killed process after the network returned, the chat over a websocket with zero HTTP requests in a 96-second window, signing in with a scanned QR code, launcher shortcuts and a cold start straight into a conversation. The Play track was not uploaded (cadence).

Windows: the installer `NKS-Talk-0.1.0-58-windows-x64-setup.exe` 35,491,818 B, SHA-256 `f558c4141be8a243c5eec8c9fa113b2ba368c44fe00edabc4ee22352ccd94805`, unsigned. The installation on `win-test-1` DID NOT HAPPEN — the machine was disconnected at the time of the release (it is a live workstation).

iOS: an iPhone / iOS 18.6 simulator, the debug build 58 installed and launched, `Runner.app` 228 MB, `CFBundleVersion` 58; the Czech onboarding rendered on screen, including the new button for loading a sign-in code. TestFlight was not uploaded (cadence, the latest is 51).

macOS: `nextcloudtalk.app` 177 MB, the zip 55,593,797 B, SHA-256 `e35327ce4535f440a1e1eab0c5041720e842db55b6f8289f6a38617ee1a5af30`, an ad-hoc signature (`codesign --verify --strict` OK for the Designated Requirement too), it ran for 1:19 on build-mac. A notarized Developer ID package was not made for this build.

Linux: `nextcloudtalk` 35,608 B, SHA-256 `2b7ebf3f525f152c1da28127dc3bfdb0326508b572848751ea03469fbc4838c9`, the bundle 24 files / 40,260,854 B; built in 307 s and launched on the test VM, a 1280×720 window with the Czech onboarding rendered. `camera` has no Linux implementation and nothing was linked in — the scanner is not offered on the desktop.

- Messages go out even when the application is closed. The phone wakes up as soon as the network is back and sends what stayed in the queue; an unfinished upload is picked up.
- In an open conversation the chat flows over a websocket if the server offers it. A message appears without waiting for a query; when the connection drops, the application quietly returns to the existing route and nothing is missing and nothing arrives twice.
- One can sign in by scanning a QR code from Nextcloud (Settings → Security). The code is read only from the camera; the application registers no link scheme of its own for it, so the password never travels through a system link.
- The recent conversations are under a long press of the application icon on Android. A tap opens that room directly. With the app lock on they are not offered at all.
- On the desktop the keyboard can now do what only the mouse could: Tab selects a message, Enter on it opens the same menu as the right button and Escape closes the detail pane. A mouse hover is now visible on reactions too.
- The application has a build of its own for Linux; it stores the credentials in the system keyring.
- Fixed: a deleted message took two rows in the conversation instead of one.

## 0.1.0 (57) — 3 September 2026

Released from the source `23c01b7`, tag `v0.1.0+57`.

Android: the release APK 91,196,816 B, SHA-256 `eb0a89ced31c782884265cf8feca6b838a73c532da6be45e8a19b19182fa31fe`, versionCode 57; live on the Android 14 emulator: an attachment waits to be sent and after Send goes out with a caption, removing a prepared attachment writes nothing to the server, a card from Deck opens in the browser, one's own status, a conversation tag, the lobby and a voice message (see below). The Play track was not uploaded (cadence).

Windows: the installer `NKS-Talk-0.1.0-57-windows-x64-setup.exe` 35,479,397 B, SHA-256 `9dd86a86a2844fc528b83a8d607a4d12449795ead499c7c8cc0bdc352ce18377`, unsigned; `nextcloudtalk.exe` reports `0.1.0+57`. The installation on `win-test-1` DID NOT HAPPEN — the machine was disconnected at the time of the release (it is a live workstation); the installer is waiting for the next connection.

iOS: the iPhone 16 Pro Max / iOS 18.6 simulator, the debug build 57 installed and launched. TestFlight was not uploaded (cadence, the latest is 51).

macOS: `nks-talk-macos-57.zip` 33,016,873 B, SHA-256 `0eea6b8d0066cac37b0d734a943d10b6619dfeb498374179a2dd9b6f598407bb`, Developer ID Application (team id withheld), notarized (Accepted), stapled, `spctl`: Notarized Developer ID, `stapler validate` OK — verified on a file downloaded back from Nextcloud; it runs on build-mac. Sent into the Pimpula chat (share 8936, message 78914).

- A picked attachment is uploaded only after the message is sent. Until then it lies only in the application, the card in the input line says "Ready to send with your message" and the Remove button discards it without touching anything on the server. The text in the field is used as the caption of the attachment — and it is taken only at the moment of sending, so it can be typed after the file is picked.
- A screenshot from the clipboard can be pasted straight into a message (Ctrl+V / Cmd+V; on Android from the keyboard too). The image is converted to PNG and behaves like a picked file, that is it waits to be sent.
- Cards from Deck and other shared objects with a link can be opened by tapping.
- A conversation waiting in the lobby no longer reports a connection error; only the information that a moderator has not opened the room yet is shown.
- Unfinished attachments from an earlier crash of the application are cleaned up at startup.
- Less telemetry: an ordinary fast synchronization of the conversations is no longer sent, only a slow or an unsuccessful one is reported.

## 0.1.0 (56) — 3 September 2026

Released from the source `a9919e0`, tag `v0.1.0+56`.

Android: the release APK 91,097,916 B, SHA-256 `08dea544c27017cc330b1d437e45485474da3d2977c9635a3e8a4d8704db3c56`, versionCode 56; live on the Android 14 emulator: removing an account offline and completing the password revocation after the network returned, cancelling a running upload from the diagnostics, the read state in a group, a thread renamed and with an adjusted notification level, an image from the peer, a force-stop and a cold start without duplicates. The Play track was not uploaded (cadence).

Windows: the installer `NKS-Talk-0.1.0-56-windows-x64-setup.exe` 35,467,496 B, SHA-256 `6be82917c35dd3f1144ed346f169f82826dc7ebcfb6cbdfb7b80e11f966c451a`, unsigned; a silent installation on `win-test-1`, `nextcloudtalk.exe` reports `0.1.0+56` (PID 23288).

iOS: the iPhone 16 Pro Max / iOS 18.6 simulator, the debug build 56 installed and launched. TestFlight was not uploaded (cadence, the latest is 51).

macOS: `nks-talk-macos-56.zip` 32,929,803 B, SHA-256 `7513ff7816d507a202988d188f0009e14e3e9ecac6a971e765f0005116df584f`, Developer ID Application (team id withheld), notarized (Accepted), stapled, `spctl`: Notarized Developer ID, `stapler validate` OK — verified on a file downloaded back from Nextcloud; it runs on build-mac. Sent into the Pimpula chat (share 8932, message 78878).

- Removing an account without a connection: the app password the server did not manage to revoke is stored safely by the application and it completes the revocation by itself as soon as the server is available (at most 5 passwords, 20 attempts, 14 days). The message after the removal says so.
- An attachment on a slow network: when the server settings cannot be loaded in time, the upload does not give up right away — it tries twice more (after 3 and 8 s). The telemetry now distinguishes an unreachable server from the other causes; that explained the report "immediately try again" from the Galaxy Z Fold 6.
- macOS: the window remembers its size and position between launches (the system's window state restoration used to prevent it) and never opens smaller than 600×400.
- The Open source licences page states that the application is GPL-3.0-or-later and how to obtain the complete source code of the build.
- Verified live: a denial of the notification permission in the settings, the read state of one's own message in a group, renaming a thread and the notification level, cancelling an upload that is currently running from the Diagnostics.

## 0.1.0 (55) — 3 September 2026

Released from the source `95d01a7`, tag `v0.1.0+55`.

Android: the release APK 91,097,916 B, SHA-256 `8a5b8d179228769531596c132f158a7c30587f08ae82a4d8bd7340ac63dc255c`, versionCode 55; live on the Android 14 emulator: forwarding a received attachment into another room, rejecting and withdrawing a federated invitation, and a message deleted by the peer changing to "Message deleted" right away in an open conversation. The Play track was not uploaded (cadence).

Windows: the installer `NKS-Talk-0.1.0-55-windows-x64-setup.exe` 35,456,840 B, SHA-256 `7e781a3a7d3bb18387aa32dbe470819682286a163e67a6854997f3e0abe4b4b4`, unsigned; a silent installation on `win-test-1`, `nextcloudtalk.exe` reports `0.1.0+55` (PID 26480); the deep link `nctalk://open?uri=…/call/<token>` switched the running instance to the correct room (a screenshot).

iOS: the iPhone 16 Pro Max / iOS 18.6 simulator, the debug build 55 installed and launched. TestFlight was not uploaded (cadence, the latest is 51).

macOS: `nks-talk-macos-55.zip` 32,916,541 B, SHA-256 `9ffa883b7ca8375fb9f4af8e2eb31cc12b402022703aee5302abdb5c79a265a9`, Developer ID Application (team id withheld), notarized (Accepted), stapled, `spctl`: Notarized Developer ID, `stapler validate` OK — verified on a file downloaded back from Nextcloud; it runs on build-mac. Sent into the Pimpula chat (share 8928, message 78856).

- Forwarding attachments: a message with a file is forwarded into the target conversation as a new share of the same file, not as a bare name. Text, mentions and one file can be forwarded; a poll, a location and a contact do not offer the button, because Talk has no share for them.
- Messages that somebody else deleted or edited are updated in an open conversation right away from the server's notice — until now the old text or file stayed next to the row "deleted a message". It applies from this build onwards; whatever was deleted earlier stays in the cache until the conversation is loaded again.
- Desktop: an attachment dragged into a window that is not in the foreground (after a drop from Finder/Explorer) is no longer rejected after 15 s with "try again" — waiting for a return to the foreground applies only on mobiles (Sentry NKS-TALK-11).
- Windows: a `nctalk://` link handed to a running application now really opens the room; until now the window merely popped to the foreground.
- Federated invitations: a rejection and a withdrawal of an invitation by the other side were verified live, and the strip disappears without intervention.
- A custom conversation background colour was measured in both themes and at 200% text: a text contrast of 8.24:1 (light) and 10.10:1 (dark).

## 0.1.0 (54) — 3 September 2026

Released from the source `8730973`, tag `v0.1.0+54`.

Android: the release APK 91,097,916 B, SHA-256 `3376a891408ac4689bba302c6ae9e6cb5ab7498167b7fd870e57c0785639c18f`, versionCode 54; on the Android 14 emulator two accounts on two servers run, a federated invitation was accepted and messages flow in both directions, and a push from the second server arrived. The Play track was not uploaded (cadence).

Windows: the installer `NKS-Talk-0.1.0-54-windows-x64-setup.exe` 35,457,353 B, SHA-256 `97d9e14b3fb1f1daa985db2bcf7a0b8cf91b1858000b31c78b9dc965be74e159`, unsigned; a silent installation on `win-test-1`, `nextcloudtalk.exe` reports `0.1.0+54` (PID 7868).

iOS: the iPhone 16 Pro Max / iOS 18.6 simulator, a debug build installed and launched. TestFlight was not uploaded (cadence, the latest is 51).

macOS: `nks-talk-macos-54.zip` 32,917,467 B, SHA-256 `20df8cde271e16cc808e13f4c3a225b6c923ff860b0347511e235dd511aafd74`, Developer ID Application (team id withheld), notarized (Accepted), stapled, `spctl`: Notarized Developer ID — verified on a file downloaded back from Nextcloud; it runs on build-mac (PID 76194). Sent into the Pimpula chat (share 8919, message 78838).

- Invitations into conversations on other servers (federation): a strip above the list with the number of pending invitations and an overview with Accept / Reject buttons; an accepted conversation opens right away. A federated conversation loads and messages go both ways.
- Signing in to a server with "pretty" URLs without `index.php` (the default for the Nextcloud Docker image) no longer ends with an error.
- The conversation list from a server with Talk 22 (without tags, pinned and scheduled messages) is no longer rejected.
- Two accounts on two different servers in one application — verified live including the separated sign-ins and push notifications from both servers.
- A new test server `talk2.example.invalid` (Nextcloud 32 / Talk 22) for federation and two-server scenarios.

## 0.1.0 (53) — 3 September 2026

Released from the source `fdbc3eb`, tag `v0.1.0+53`.

Android: the release APK 90,917,560 B, SHA-256 `1ac61d2016a85606f0ae9312397557d73f656deee84c633b9f1bec72ebee0987`, versionCode 53; on the Android 14 emulator the emoji panel closed after 😀 was sent and the message arrived at the server. The Play track was not uploaded (cadence).

Windows: the installer `NKS-Talk-0.1.0-53-windows-x64-setup.exe` 35,436,443 B, SHA-256 `9ea6211b9110f3a5f8ccfa066ce67252f6484e82bbb8ce8a31cf6b6c3ca735e5`, unsigned; a silent installation on `win-test-1`, `nextcloudtalk.exe` reports `0.1.0+53` (PID 20348).

iOS: the iPhone 16 Pro Max / iOS 18.6 simulator, a debug build installed and launched; an emoji from the panel was sent and the panel closed. TestFlight was not uploaded (cadence, the latest is 51).

macOS: `nks-talk-macos-53.zip` 32,882,920 B, SHA-256 `6a71b3e7a00f047832024b3aedb6d8854a718688fb98b15d1657c2dafd05dc0b`, Developer ID Application (team id withheld), notarized (Accepted), stapled, `spctl`: Notarized Developer ID — verified on a file downloaded back from Nextcloud; it runs on build-mac (PID 47641). Sent into the Pimpula chat (share 8911, message 78812).

- The emoji panel closes by itself after a message is sent.
- The conversation list asks the server for the whole overview every five minutes, so a room deleted or left on the server disappears even without a manual refresh (until now it stayed until the application was started again).
- Live evidence: TalkBack speaks an incoming message ("New activity. NCloudTalk Test 2: …"), the screens at 200% text in both the light and the dark theme without an overflow, macOS Developer ID + notarization as a permanent procedure.

## 0.1.0 (52) — 3 September 2026

Released from the source `81ea963`, tag `v0.1.0+52`.

Android: the release APK 90,917,560 B, SHA-256 `a673d1466b88ddedf3ee15d2869ffc7634018384fb17741aa9d0ddfd95f27cce`, versionCode 52; on the Android 14 emulator it delivered, after the start, three messages queued offline in build 51, and a reply from a notification went out as a reply (message 78744, parent 78742). The Play track: see the note at release 51.

Windows: the installer `NKS-Talk-0.1.0-52-windows-x64-setup.exe` 35,445,402 B, SHA-256 `a49e2f84be83f132e0cb0e0259fba3f7c3a376a976c99c2ff8d65064ead68441`, unsigned; a silent installation on `win-test-1`, `nextcloudtalk.exe` reports `0.1.0+52` (PID 8448). The previous installer with this name (SHA `31044eb8…`) carried an exe from before the bump and was replaced.

iOS: the iPhone 16 Pro Max / iOS 18.6 simulator, a debug build installed and launched; after "Reply" there is the reply banner and the cursor in the input line. TestFlight: build 51 was uploaded (Delivery `ba8a770d-d5a9-42a8-a211-dd79c6ced135`, VALID) after the portal was fixed; 52 was not uploaded to TestFlight (cadence).

macOS: `nks-talk-macos-52.zip` 32,883,246 B, SHA-256 `8e88f15e2c07f404b3314fc57bdf3c0c49f5b6d8f24adcbab5e8df8a92522c38`, Developer ID Application (team id withheld), notarized (Accepted), stapled, `spctl`: Notarized Developer ID — verified on a file downloaded back from Nextcloud; it runs on build-mac (PID 31592). Sent into the Pimpula chat (share 8909, message 78763). A trap: entitlements signed straight from the source file carry an unexpanded `$(APS_ENVIRONMENT)`/`$(AppIdentifierPrefix)` and amfid does not let the application through ("No matching profile found"); CRLF in the `.entitlements` from a Windows archive brings the parser down.

- A conversation with images no longer drags the reader back down when scrolling up: the image bubble has a size taken from the dimensions Talk sends, before the preview loads, so nothing reflows under the reader.
- A reply from a notification is a real reply to that message (a quotation in the bubble), not a new message — on Android, iOS, macOS and Windows.
- After "Reply" the input line gets focus right away.
- Dragging the divider of the conversation list is smooth — it is measured from the start of the gesture, not from the last repainted width.
- Messages written without a connection are sent right after the network returns or after the application starts, even without an open conversation; an attachment whose automatic retries expired is retried by itself after the network returns.
- The message actions work offline too, from the stored capabilities.
- Live evidence: the read state of an attachment, of a voice message and of a location by the server marker; shared items as the recipient including the second page (32 files); a link card on iOS; a durable outbox after a process death; a reply to an image.

## 0.1.0 (51) — 3 September 2026

Released from the source `24390c5`, tag `v0.1.0+51`.

Android: the release APK 90,884,792 B, SHA-256 `a86548a9b8848ffab82087fb779cdac016643898cf7ab20ab346b246e273566c`, versionCode 51; on the Android 14 emulator a search for „hlodavec" in the English UI returns Mouse, Rat, Hamster and Beaver. The Play track was not uploaded.

Windows: the installer `NKS-Talk-0.1.0-51-windows-x64-setup.exe` 35,439,793 B, SHA-256 `07dae9d6a952b10b775fa302390a63a3ebb1592a157ce2b2c69e32b9392a47b2`, unsigned; a silent installation on `win-test-2`, `nextcloudtalk.exe` reports `0.1.0+51` (PID 320).

iOS: the iPhone 16 Pro Max / iOS 18.6 simulator, a debug build installed and launched. TestFlight NOT RELEASED (provisioning).

macOS: a debug build + an ad-hoc signature, 30 s without a crash.

- The emoji picker knows the whole catalogue in Czech: 4,361 names and keywords from Unicode CLDR, so „hlodavec" finds the beaver and „tající" the melting face. The 31 hand-written names stay and take precedence.
- It was decided from which line of the server the client works: Talk 22 (Nextcloud 32) — that is where the last mandatory capability (`threads`) came into being; the only younger one, the conversation tags, merely enables a feature (D-047).
- A call spike is prepared: `flutter_webrtc` 1.6.1 builds and establishes a connection on Windows, Android, macOS and in the iOS simulator; the details and the traps are in `docs/TODO-notifications-calls.md`. It is not being added into the application yet.
- A TODO cleanup: seven items were closed that were either duplicates, superseded by a working route (the macOS ad-hoc run, a Windows build outside the VM), or principles instead of tasks; the changelog on NKS IS is synchronized with the repository.

## 0.1.0 (50) — 3 September 2026

Released from the source `9a530d7`, tag `v0.1.0+50`.

Android: the release APK 89,115,320 B, SHA-256 `78a316e3f53c59c7836e5070aaef986cfff3372f3d345f9fc2f998ffd2279b78`, versionCode 50; it runs on the Android 14 emulator, with the sync not downloading the capabilities repeatedly. The Play track was not uploaded.

Windows: the installer `NKS-Talk-0.1.0-50-windows-x64-setup.exe` 35,215,152 B, SHA-256 `735af5242196d460d2cf1f616d7427519228e271889fa5eac940e83ba05a8531`, unsigned; a silent installation on `win-test-2`, `nextcloudtalk.exe` reports `0.1.0+50` (PID 9608), the account signed in and synchronizing.

iOS: the iPhone 16 Pro Max / iOS 18.6 simulator, a debug build installed and launched with the conversation list. TestFlight NOT RELEASED (provisioning).

macOS: a debug build + an ad-hoc signature, 30 s without a crash, without an account.

- The synchronization of the conversation list no longer downloads 13 kB of capabilities again every 15 s. The interruptible read the sync runs on never replaced an expired record in the in-memory cache, so after five minutes of running, every cycle went to the server twice.
- A short interruption of the window — picking a photo, a permission dialog, the notification shade — no longer drops and restores the presence in the room. The server used to get a sign-out and a sign-in of the session and a new signaling for every tap; the presence is now started only after two seconds of inactivity, which makes no difference for suppressing notifications.
- Verified live: a parked account on Windows released itself with build 49; an image upload from the picker takes about 2 s; a denied microphone offers the settings; a rotation with a conversation open switches the two-pane layout without a crash; "Send to Note to self" works on iOS too.

## 0.1.0 (49) — 3 September 2026

Released from the source `1e1f4ca`, tag `v0.1.0+49`. The batch came out of the Sentry findings of build 47 and out of live debugging of the "sign in again" state.

Android: the release APK 89,115,320 B, SHA-256 `88a8f8a550050a20c69a8f1658db8aef54211c7febc15fe9befca86ebd7619b5`, versionCode 49. Live on the Android 14 emulator: a parked account released itself after the installation (a room sync 200 without intervention), a cold-start share of text into a chosen room, "Send to Note to self" from the message actions. The Play track was not uploaded.

Windows: the installer `NKS-Talk-0.1.0-49-windows-x64-setup.exe` 35,212,253 B, SHA-256 `3ca79e7bcbe450716e57ca5adfb464c78391e271d5aab4e35555cea2c3411ff5`, unsigned; a silent installation on `win-test-2` under RDP, `nextcloudtalk.exe` reports `0.1.0+49`, the window "NKS Talk" is alive (PID 9960).

iOS: the iPhone 16 Pro Max / iOS 18.6 simulator, a debug build from the same source installed and launched, the conversation list of the signed-in account. TestFlight NOT RELEASED (provisioning, see 48).

macOS: a debug build through `xcodebuild` + an ad-hoc signature, a run of 30 s without a crash; without a signed-in account.

- An account no longer falls into "sign in again" because of a single erroneous
  401. On the evening of 2 September the reference server returned 401s for valid tokens to three clients at once for several seconds; the application took every such outage as a revoked sign-in and stayed in it until the user signed in by hand. Now a 401 is verified with a second read after two seconds, and an account that is already in that state releases itself as soon as its token works again.
- Shortly after the start, the vault with the password could answer "there is nothing here" before the system keystore was ready; the application recorded it as a missing sign-in and stopped synchronizing. The read is repeated and the state is not permanent.
- Signing in again is no longer brought down by an old response: a 401 for a password the user has replaced in the meantime is ignored.
- Four crashes reported from Sentry (build 47): the push registration during a network outage, waking the synchronization of a parked account, a denied notification permission on iOS and a start without a Documents folder. None of them is a crash any more.
- The message action "Send to Note to self" sends the text straight into one's own notes conversation.
- The attachment download bar knows the percentage even where the server does not send the length: it takes the size of the file from the share.

## 0.1.0 (48) — 2 September 2026

Released from the source `8b32836` (+ docs).

Android: the release APK 89,098,936 B, SHA-256 `3ee52907b5cd5fd8edae0254eb0f10fd5a8044e1beee54347033d0067a9dc483`, versionCode 48. Verified live on the Android 14 emulator: the fixture-user sign-in, Note to self (the message arrived at the server), a reply as a quoted bubble, the progress of downloading a 6 MB attachment with percentages. The Play track has not been uploaded yet.

Windows: the installer `NKS-Talk-0.1.0-48-windows-x64-setup.exe` 35,210,814 B, SHA-256 `e1988a72d6694499da89bed6f056df2df9b2dd6ab7186cf4e80bb0d7493f0c25`, unsigned; installed by a silent run on `win-test-2` under the RDP user into `%LOCALAPPDATA%\Programs\NKS Talk`, `nextcloudtalk.exe` reports `0.1.0+48` and the window "NKS Talk" is alive. A build on that VM is not possible (MSVC × `jni`), so it was built locally. The account on the VM has been in the "sign in again" state since earlier, so the UI evidence of the new items on Windows comes only from the widget tests for the windows platform.

iOS: the iPhone 16 Pro Max / iOS 18.6 simulator, a debug build from the same source. The sign-in, the Share Extension from Safari all the way to the message on the server, a reply in the conversation and the transcription button were verified (the transcription itself does not finish in the simulator, see below). TestFlight NOT RELEASED: the App Store profile has no App Groups and no profile exists for the Share Extension.

macOS: a debug build through `xcodebuild` without signing + an ad-hoc `codesign` (`valid on disk`), the application ran for 40 s without a crash; signing in on build-mac requires a person at the machine, so GUI evidence is missing.

- An open conversation on the desktop finally announces a new message. The application told the server the user was present in the room until they left that conversation — and Nextcloud deliberately suppresses a notification for someone present, so that it does not beep about a message they are reading. On a phone that fits, but on the desktop a window keeps a conversation open behind three other windows, so the server stayed silent the whole time. An unfocused window is no longer considered presence.
- The live channel comes back up after an outage. When the credential was not readable at that moment — and on the desktop it is not right after the window starts — the application read it as "this server does not offer a live channel" and turned it off for the whole run. It now keeps trying.
- A notification on Windows sounds like a message, not like something generic. The official Talk application makes the same distinction between the sound of a message and the sound of a call.
- On a wide window the application no longer pays in space for an account switcher that has nothing to switch between, and the conversation list can be folded; the choice survives a restart.
- A reply stays in the conversation. Since Talk 22 the server creates a thread from every reply and the application therefore hid it away from the conversation, so a reply could be found only through "N replies" under the original message. A reply is now displayed classically: the quoted bubble it responds to and its own text below. Whoever wants threads can switch it in Settings → Replies; named threads stay available in both modes.
- Downloading an attachment is no longer silent. Opening, saving and sharing an attachment shows a bar with percentages from the first moment; when the server does not reveal the length, the bar runs indeterminate, but at least it is visible that something is happening.
- On the desktop, text from a bubble can be selected with the mouse and copied. A long press on the bubble still opens the message actions.
- A voice message can be transcribed into text on the iPhone directly on the device, without the recording being sent anywhere outside; the transcript can be copied with one tap. When the language of the application has no offline model on iOS (Czech does not), the device language is used. In the simulator the recognition ends with the system error 1101, and a real transcript will be confirmed only by a physical iPhone.
- iOS has a Share Extension: text or one file shared from the system menu can be sent into a chosen account and conversation, the same as on Android.
- macOS: "Save as" for an attachment used to end without a file, because the sandbox allowed only reading the chosen location. Writing is now allowed.

## 0.1.0 (47) — 2 September 2026

Released from the source `4bfaf70`, tag `v0.1.0+47`.

Play (closed testing, the alpha track): the release `(47) 0.1.0` is `completed` with version code 47. The AAB has 84,337,287 B and the SHA-256 `c9d0758420e061f1b27862197356749851d8e41bcf222e32a931f5e5870c5dd7`. The notes in six languages were verified by a query back to the track.

TestFlight: the IPA of 30,237,904 B was uploaded from build-mac, `xcrun altool` reports "No errors uploading archive". The export used to fail because the provisioning profile has no Associated Domains; the entitlement was removed, because it hardcoded the domain of one server, which makes no sense in a multi-server client, and no code used universal links.

macOS: the ZIP 32,022,517 B, SHA-256 `c55ab36ffdf544a40e701c3ea80cc8fa4364e6566611049ea96da170ba4ee6f3`, signed with Developer ID (team id withheld), `app-sandbox` and `aps-environment`, `codesign --verify` reports "satisfies its Designated Requirement".

Windows: deployed on `win-test-2`, the installer reported `Installed 0.1.0+47`. Android was verified on the `chatujmePixel` emulator (`versionCode=47`), iOS on the iPhone 16 Pro Max simulator.

- macOS finally announces a new message, with a sound and with the Reply and Mark as read actions. Nextcloud sends Talk notifications only to devices that identify themselves as Android or iOS, so a desktop client gets nothing from its proxy as soon as the account has a phone registered. Windows has been showing the notification itself over the live channel since batch 45; macOS had nothing, so the application synchronized honestly but never told the user.
- Searching within a conversation returns results again. The server answers a query into one room with matches from elsewhere too — the `from` parameter is a hint for ordering, not a filter — and the application discarded the whole response because of a single foreign item and reported that it did not understand it. Foreign results are now skipped and the rest arrives.
- The conversation list can be grabbed by the divider and dragged to a different width; the choice survives a restart. What is draggable is the divider itself, not an extra strip, so that a splitter does not take from the conversation the space it is supposed to give back.
- When little space is left for the conversation, the list folds by itself and comes back once the window is enlarged. The stored preference is not touched — that is a choice for windows that do have the space.
- The heading in the list header stopped breaking in the middle of a word. In a strip 300 px wide it fought with the avatar and three buttons, so „Konverzace" was left as „Konverzac / e"; the heading is gone, but screen readers still get it.

## 0.1.0 (46) — 2 September 2026

Released from the source `f9d2380`, tag `v0.1.0+46`, built from a clean worktree. For the first time onto all three platforms at once.

Play (closed testing, the alpha track): the release `(46) 0.1.0` is `completed` with version code 46. The AAB has 84,306,565 B and the SHA-256 `7fe346441b6c2e88408523060ff2d35ec3e498e13ea53e462de4d1d8ea73d37a`, SHA-1 `d553b29fe37624008c892bff28ff4cc087340d36`. The notes in six languages were verified by a query back to the track.

Windows: the ZIP has the SHA-256 `ef7508d85aefb2c6beaccf74698aee3f758239fa879e0755a478ef1d5200e600`, deployed by the installation script on `win-test-1` into `C:\Program Files\NKS Talk`. Verified while running: a single instance, `0.1.0+46`, the window "NKS Talk".

macOS: built on Codemagic (the build `<codemagic-app-id>`), the ZIP has the SHA-256 `df4cd128b1e2a1487430a7638c5cd21abe11a541013bb935b56c8c6d9841827b`, `CFBundleVersion` 46, a minimum of macOS 12.0. CAREFUL: the package is signed AD-HOC and HAS NO provisioning profile, so push notifications cannot work on it — the App Store Connect integration did not supply the CLI `ISSUER_ID`. To be resolved.

TestFlight: not released, `build-mac` is still down and the iOS workflow has not run yet.

- On a wide window the application no longer pays in space for an account switcher that has nothing to switch between. With a single account the vertical bar on the left took 88 pixels across the whole height of the window for a logo, an avatar that could not even be clicked, and two buttons. The bar now appears only with a second account; its actions are meanwhile held by the menu under the avatar in the list header, the same as on the phone. The conversation thereby got 89 pixels back — on a laptop 1024 wide, almost nine percent of the screen.
- The conversation list can be folded. A button was added to the header of an open conversation that hides the list and brings it back, so the whole window is available for reading a longer conversation. The choice survives a restart of the application.

## 0.1.0 (45) — 2 September 2026

Released from the source `f5b82dc`, tag `v0.1.0+45`, built from a clean worktree.

Play (closed testing, the alpha track): the release `(45) 0.1.0` is `completed` with version code 45. The AAB has 84,298,278 B and the SHA-256 `6a63491c6f6ddb3dba63eb712d5221d385c985e7afa3aa96275b27fd10f7fdf4`, SHA-1 `bd2f07a55a8fecd44e4b42b91f0390e5672ca51d`. The notes in six languages were verified by a query back to the track.

Windows: a desktop package is released for the first time too. The ZIP has the SHA-256 `84e330681f2e8b68243840616dd35d9d67ea3508b5ccc69142a16139c2a6895a` and is deployed on `win-test-1` by a new installation script into `C:\Program Files\NKS Talk`; `nextcloudtalk.exe` reports `0.1.0+45`.

TestFlight and macOS: NOT RELEASED. `build-mac` is not connected to the RemoteCmd relay and Codemagic is not connected to this repository yet, so no Apple artifact came into being at all. No false evidence is issued for it.

- A link to a conversation finally opens the application on Windows too. The scheme `nctalk:` is registered by the installer, which the project never had, so every manual unpacking of a build silently lacked deep links — there was not even a record of the link in the registry. The registration is now done by the new installation script and the running application takes the link over instead of starting a second time.
- An installation script for Windows was added. It came out of a mistake that must not be repeated: a build was unpacked next to an older installation, the older one kept its shortcuts and the tester then opened a week-old version for a week. The script always installs over an existing copy, redirects the shortcuts and refuses to finish with two copies on one machine.

## 0.1.0 (44) — 2 September 2026

Released from the source `26a1c5c`, tag `v0.1.0+44`, built from a clean worktree of `origin/main`.

Play (closed testing, the alpha track): the release `(44) 0.1.0` is `completed` with version code 44. The AAB has 84,298,247 B and the SHA-256 `cfa37169aad17dc30c23b114c5e2ff7dde9400442b79d7211f721f30ea8961f3`, SHA-1 `75560d3ac0d4755a2297d9c5edd1cc9804aee738`. The notes in six languages were verified by a query back to the track. The license gate passed with 148 Flutter packages and 113 Android runtime components. On an Android 16 emulator the `versionCode=44`, a running process and a log without FATAL/ANR were verified.

TestFlight: NOT RELEASED, the same as with build 43 — `build-mac` is not connected to the RemoteCmd relay, so no iOS artifact came into being and neither iOS nor macOS was tested.

- The performance metrics were going out with an extra breadcrumb trail. The server-side verification of build 43 showed that an event arrives with records about the lifecycle, the battery and navigation, even though it is built empty and sent with a cleared context — the SDK adds them after it. They are now knocked down in the same place where it is already done for the attachment diagnostics. An ordinary crash report keeps its records.
- The accessibility probes additionally cover the input bar, the new-conversation screen, the diagnostics and the room password dialog.

## 0.1.0 (43) — 2 September 2026

Released from the source `c171d71`, tag `v0.1.0+43`, built from a clean worktree of `origin/main`, not from the working copy.

Play (closed testing, the alpha track): the release `(43) 0.1.0` is `completed` with version code 43. The AAB has 84,298,648 B and the SHA-256 `02f8e35b3630671a2151c73e1b8216f276276a30e4dbd4d9f4c99f9ebee6cf9a`, SHA-1 `547ad0066276685f4de18adf200eef509e206db1`. The notes in six languages were verified by a query back to the track. The license gate passed with 148 Flutter packages and 113 Android runtime components.

TestFlight: NOT RELEASED. The machine `build-mac` was not connected to the RemoteCmd relay at the time of the release, so no iOS artifact came into being and neither iOS nor macOS was tested. No false evidence is issued for it; the iOS half of build 43 remains.

- The confirmation dialogs can be answered even at double the system font size. The dialog "Share this file into the conversation" overflowed by 48 px downwards in English, so the Cancel and Share buttons ended up off-screen and the file could neither be shared nor the dialog dismissed. Measured on a real screen, not on a copy in a test. The same protection is deployed on another twelve dialogs that have no scrolling of their own — deleting a message, removing an account, leaving and deleting a conversation, clearing the history, removing a participant, cancelling an unfinished upload, the password to an open conversation, the certificate fingerprint, editing a message and naming a thread.
- A rejected attachment finally says why. A report from the field (a Galaxy Z Fold 6, Android 16): the paperclip → choose an image → immediately "try again". In the telemetry it was a single tag `dispatch`, because all the causes were caught with a single `on Object`. And yet they are four different problems with different fixes — a room one may not write into; an account whose server diverged from the request; a missing app password; and an application that did not return to the foreground after the gallery was closed. The service now reports them typed and the next occurrence will be recognizable at a glance. The cause of that report itself is not fixed by this yet.
- The performance metrics are really being measured for the first time. The layer had been finished earlier, but nobody called it; it now measures the application start, the synchronization of the list, opening a conversation, an attachment upload and a wake-up by push. What goes out is the name of the operation from a closed enumeration, the result and a bucket of the duration — never the address of the server, a room token or a file name. Sentry tracing stays off deliberately: its automatic spans are labelled with the URL they went to.
- Two accounts on two servers with the same conversation token: it was documented that a request goes to its own server with its own password, that the read state of one account does not move the other, and that a running query of one account never answers for the other.
- The accessibility audit was extended from two screens to five real ones: the conversation workspace, the settings, the diagnostics, the conversation detail and the confirmation dialogs. It now also guards the reading order of the screen reader and the number of live regions, not just the names of the controls.

## 0.1.0 (42) — 2 September 2026

Released from the source `9393081`.

Play (closed testing, the alpha track): the release `(42) 0.1.0` is `completed` with version code 42. The AAB has 84,293,448 B and the SHA-256 `7b98dbd729171b754e7171cb9c5c9f670bb713795dd0c1181fe60181e6136d08`. The notes in six languages match the source after the upload.

TestFlight: the IPA has 30,237,979 B and the SHA-256 `7ab21ef2f1648ae05cab61ee312172e133e3a4454a6eb636815c6e919cf2e97c`, the delivery UUID `284a27cd-7cc1-496d-b3ab-02e61767963f`.

Both artifacts are built from a CLEAN checkout of `origin/main` for the first time, not from the working copy. That one carries unfinished work of another branch (the iOS Share Extension, the transcription, the lifecycle policy) and locally built builds could have contained it — with this release that is ruled out.

- The bar "This account must be signed in again" fits on the screen even with an enlarged system font. The text and the button used to be crammed into one row and in Czech at double the font size they overflowed 228 px off the display; above roughly 1.3× scale the action now stacks under the message.
- Three gates were added inside that guard this by themselves: a contrast matrix of 28 colour pairs (the lowest measured value 6.4606:1), a probe for a layout overflow at 200% text verified against itself with a deliberately overflowing case, and a check that every control with nothing but an icon carries a name for the screen reader.
- The offline scope of the first release was decided (Q-004): a cache of the history, a durable text outbox and durable attachments with recovery after a restart; the other actions stay online-only and fail-closed, because no replay contract exists for them.
- A measuring layer for performance metrics was prepared. It sends nothing yet; only six named operations can be measured and a measurement carries only the name of the operation, the result and a bucket of the duration, so neither an account, nor a room, nor an address can be put into it.

Still to be checked: in a trial on a hand-assembled confirmation dialog it overflowed in English too, but it was measured on a copy in a test, not on a real screen — described in `docs/TODO-quality-operations.md`.

## 0.1.0 (41) — 1 September 2026

Released from the source `5fd2a0a`.

Play (closed testing, the alpha track): the release `(41) 0.1.0` is `completed` with version code 41. The AAB has 84,291,246 B and the SHA-256 `2fdbec524a211642d9109ef0554174404cc90dd8d667d539d8ed4b342cebac6f`. The notes in six languages match the source after the upload.

TestFlight: the IPA has 30,237,177 B and the SHA-256 `629e358d6ac8a839f0a591373294cf59735c9381dbe62ab00679680338a50bef`. Both the delivery UUID and the build record are `4c804b9b-dd16-4822-9d5e-469fdc920a3f`, the state `VALID`, a minimum of iOS 15.0, encryption `false`, both groups `IN_BETA_TESTING` and the beta review `APPROVED`.

The whole suite passed before the release: mobile 1679 tests with 4 skips, the protocol 1026 tests, neither with a failure. On Android 14 (the emulator, the release APK of build 41) "Open conversations" in a new conversation is available live and the reference server answered the query saying it offers no open conversations — the joining itself is therefore documented so far only by tests, not by a live pass.

- "Open conversations" were added to the new conversation. The server shows what it publishes as open, and one tap joins such a conversation; a protected one asks for the password first, which goes in the body of the request, not in the address. Joining is counted only by the server's response, so an error response hidden in a successful HTTP code does not open the conversation.
- The application understands a remote wipe of the account. When an administrator wipes the device, the app password stops working — and because an ordinarily revoked token looks the same, the application asks the server what is going on. It deletes the account and all its local data only on an explicit confirmation; an unavailable server, an unclear response and a missing credential never delete anything.

## 0.1.0 (40) — 1 September 2026

Released from the source `ea02f94`.

Play (closed testing, the alpha track): the release `(40) 0.1.0` is `completed` with version code 40. The AAB has 84,214,115 B and the SHA-256 `af24c7ed8cc3d381fdbdf04f172e061dcbbfa5b59265337dc4cd4f83fa20a928`. The notes in six languages match the source after the upload.

TestFlight: the IPA has 30,214,746 B and the SHA-256 `3724174384f3ead271a1020dca55a15f7d9293a0accb1faab18019d699a4a73d`. Both the delivery UUID and the build record are `fbd805e8-3b28-4fe4-9983-e4d9fe96c714`, the state `VALID`, a minimum of iOS 15.0, encryption `false`, both groups `IN_BETA_TESTING` and the beta review `APPROVED`.

Verified live before the release on the iOS 18.6 simulator (build-mac) and on Android 14 (the emulator, the release APK of build 40): the attachment menu shows all seven items including the poll and the location, browsing one's own Nextcloud returned real folders and files, and on iOS the whole sharing of a file into a conversation went through including the confirmation; the test message was deleted afterwards. The macOS and Windows runtime could not be verified — the reasons are recorded in `docs/TODO-platforms.md` and neither of them is related to this change.

- "File from Nextcloud" was added to the attachment menu. One browses the account's own storage a folder at a time and the picked file is shared into the conversation — no copy is uploaded and no public link comes into being. Before sending there is a confirmation saying that the file stays on the server and the participants have access to it until the share is revoked in Files.
- The attachment menu stopped freezing. When the conversation learnt about the poll or the location only after the menu was opened, the items were added only sometimes; now they are always added and a longer menu can be scrolled on a short screen.
- A custom or self-signed certificate of the server can be confirmed when adding an account. The application shows the SHA-256 fingerprint in pairs so that it can be compared with what the server prints, and only after a confirmation is anything sent to the server. The fingerprint belongs to the account and disappears with its removal; an abandoned server addition leaves no trust behind.
- A certificate that changes on an already trusted server is not accepted and is not asked about again. A certificate renewal looks the same from the outside as an attack, so it is handled deliberately: by removing and re-adding the account.

## 0.1.0 (39) — 1 September 2026

Released from the source `daa1039`.

Play (closed testing, the alpha track): the release `(39) 0.1.0` is `completed` with version code 39. The AAB has 84,005,134 B and the SHA-256 `92ee4e5e7278474ee1f101e46b06b5af6ae834cd8aeacd59fae721cb79d555fd`, signed with the upload key `CN=NKS Talk`. The notes in six languages match the source character by character after the upload.

TestFlight: the IPA has 30,173,759 B and the SHA-256 `6054a93a4bb5d55d67fa24582248fb236eca1344846fd3a8ca0ed21f63e93526`. Both the delivery UUID and the build record are `74a53a71-e81e-426b-9bcb-3a58cb3daf39`, the state `VALID`, a minimum of iOS 15.0, encryption `false`, both groups `IN_BETA_TESTING` and the beta review submitted.

While preparing this build I caused a regression myself: converting `loadPreview` into a non-asynchronous method started throwing an exception before the caller could catch it in a `Future`. The existing test `chat_media_repository_test.dart` caught it and the fix is part of the released source.

- Images and GIFs in an open conversation no longer flicker every few seconds. The previews were held under a key that carried the whole account row, and every synchronization overwrote it — the image was therefore downloaded again every time. The key now holds only what really determines the download.
- A link preview shows the image when the server offers it. It is loaded exclusively from one's own Nextcloud, which proxies it; the address of the linked site is not fetched, so opening a conversation reveals nothing about the reader.

## 0.1.0 (38) — 1 September 2026

Released from the source `7c8e2fb8e5b2e0209d589669c79515cd7564e6ac`.

Play (closed testing, the alpha track): the release `(38) 0.1.0` is `completed` with version code 38 and is the only one on the track. The AAB has 83,989,490 B and the SHA-256 `ad435dce6e0db02f376d8ed3cd044da1d3b81a4023f37056928a7c99e446d6a8`, is signed with the upload key `CN=NKS Talk` and `jarsigner` reports `jar verified`. The notes in all six languages match the source file character by character after the upload.

TestFlight: the IPA has 30,167,493 B and the SHA-256 `0729aeb954ed92d301d340bc665ee7ea5032999db01a16345ded03f2d18f60af`. Both the delivery UUID and the App Store Connect build record are `ec28eef5-d5d4-4d34-9e71-b09185b685a6`. App Store Connect returns `VALID`, a minimum of iOS 15.0, encryption `false` and Czech notes. Both groups are `IN_BETA_TESTING`; the beta review was submitted and is pending at the time of writing.

The `apps/mobile` suite ended with 1635 passed and 4 skipped. Two failures (`ios_app_icon_metadata`, `macos_push_capability`) are older and fail on a clean base too, because `Podfile.lock` is missing in a fresh worktree.

- The sign-in field starts at `https://` and understands an address pasted from the clipboard. A link copied from the browser is stripped of the parameters and the anchor and shortened to the address of the server, so `.../index.php/apps/spreed/` no longer ends with an error. A subdirectory of the installation is preserved and a pasted `http://` is not silently changed into a secure one.
- The GIF picker searches as you type. Fast typing sends one query instead of one per key, and clearing the field returns to the recommended ones.
- Settings → Diagnostics shows the unfinished attachments: the type, the phase, the age and a range of attempts, nothing more. Only what really can be cancelled can be cancelled; an attachment already handed to the server has a lock instead of a button, so that it is not pretended that it was not sent.
- The bubble of a message being sent is lower and looks like an ordinary outgoing message instead of a separate card. The state, the retry and the cancel all stayed.
- The link preview card has a readable hierarchy: first the title, the source below it, and the description only after that. A link with a thumbnail and one without hold the same shape.

## 0.1.0 (37) — 1 September 2026

Released from the source `0a388e63263d8e9aa47cd75652611cd37235b324`.

Play (closed testing, the alpha track): the release `(37) 0.1.0` is `completed` with version code 37. The AAB has 83,952,784 B and the SHA-256 `8c969f7d4c8369ab1b4458a92ef2495b1ea7a1df6d889f1443aa954eb1b65566`, is signed with the upload key `CN=NKS Talk` and `jarsigner` reports `jar verified`. The release notes in all six languages match the source file character by character after the upload. The Sentry and Rybbit hosts are set in the package.

TestFlight: the IPA has 30,166,266 B and the SHA-256 `f33f82aedc252f61ff055c4466f0b7a11872622d8511b4c96667c35340fd4cbc`. Both the delivery UUID and the App Store Connect build record are `aebb5664-02d5-4c24-b0c0-5e6458d865e8`. App Store Connect returns `VALID`, a minimum of iOS 15.0, encryption `false` and Czech notes. The internal tester group is `IN_BETA_TESTING`; The external tester group was submitted to a beta review, which is pending at the time of writing.

- An attachment held back by the ordering in the room no longer stops the whole queue. Previously one older job waiting for a confirmation was enough and every further image in the same conversation stayed at "Waiting to upload" forever, without an error and without a way to get it going. A rejected plan now means only skipping that one job; a parked confirmation additionally does not prevent the finalization of later attachments, because it itself moves only on an explicit retry. Outstanding attachments finish by themselves, even after the application restarts.
- Background network jobs no longer stay unattended when their owner is gone. Client Push cancels the capability request, the connecting, the handshake, the event stream and the backoff; it closes a socket connected late and with several accounts signals the cancellation to all of them at once. The public boundary of the conversation synchronization converts transport errors into a typed sync state and preserves the force-full retry after a failure of a weaker incremental flight.
- The watchdog telemetry explicitly enables AppHang 2 s, native breadcrumbs and scope sync. The previous run stores only four privacy-safe tags: the type of run, the lifecycle, the RSS bucket and the recorded memory pressure. After the scope is cleared, the release gate adds these tags again and a test checks the real resulting Sentry event.
- An audit of the historical Sentry groups told the synthetic release gates from the real crashes. `NKS-TALK-2` from build 1 could not be reproduced on the original or the current layout, so no speculative fix was made. The real `NKS-TALK-P` from build 36 — a physical iPhone in the phase `localPrepared` without a single attempt and without a credential retry — is fixed by the first point of this release. The bug was not in the Apple Keychain: a zero count of credential retries and the missing event about an unavailable sign-in prove that the run never got to the credentials at all. A pass on a physical device with this build remains.

## 0.1.0 (36) — 1 September 2026

Play: build 36 was not released in this priority iOS fix. TestFlight: Apple ContentDelivery accepted exactly one IPA of the size 30,149,946 B, verified its MD5 `AD2E839D201A6A640A17D50CDFDA9357` and completed the upload without an error. Both the delivery UUID and the App Store Connect build record are `<profile-uuid>`. App Store Connect returns `VALID`, a minimum of iOS 15.0, encryption `false`, Czech notes matching this changelog, both the internal and the external group `IN_BETA_TESTING` and the beta review `APPROVED`.

The original local IPA was removed by mistake by an automatically repeated release job after the successful upload, so its SHA-256 cannot be honestly documented. A repeated export had a different size and MD5 and its SHA is not passed off as the distributed artifact. The distribution source is the exact commit `9edf7c6` with the same tree as `da84214`; the git archive had 13,086,720 B and the SHA-256 `5266F1494A636BCADD51321F36F288D0CCA482F93A7D3CDBAC8215B6938E93BB`. The Flutter tests ended 95/95 and the protocol attachment tests 30/30. The store build contains four ordinary production telemetry values, but the synthetic release gate is off, so the testers do not create verification events on every start. After the release, approximately 1.68 GiB of precisely delimited build, archive, export, DerivedData and temporary content was removed; the clean source, the simulator data, the installed simulator build 36 and the signing were kept.

- An iOS upload no longer stays in the phase `localPrepared` forever after an attachment is successfully accepted, when a second read of the Apple Keychain temporarily returns `-25320` or `-60008`. The scheduler catches the error, repeats the read after 2 s, 10 s and 60 s and on a permanent failure shows a reauthentication instead of waiting endlessly. The same flow respects the cancellation of an account, closing the service, FIFO and an existing retry timer.
- Sentry has a mandatory release gate for both an application error and structured attachment data. The Android 14 release and the iOS 18.6 Simulator build 36 sent both events under `production` and `dist=36`; the attachment payload contained no user, no request and no breadcrumbs. All the previously open NKS Talk issues were closed after the fix was assigned and verified; at the moment of the release gate the query `is:unresolved` returned an empty list. The later `NKS-TALK-P` is described under Not released.
- A real iOS 18.6 PHPicker upload of build 36 passed from picking the JPEG through the app-owned copy, WebDAV and the Talk finalize all the way to one authoritatively confirmed server-side message. The source was released, the job had no error and the test message was deleted after the evidence was taken.

## 0.1.0 (35) — 1 September 2026

Play: build 35 was not released in this priority iOS fix. TestFlight: the IPA has 30,151,224 B and the SHA-256 `35C44CAC2C468D28725069626A375B81E13F45C270D3CBBE3A5F827F05843A1E`. App Store Connect returns the build record `f9f729fa-e50b-4733-b4ef-ae706db5b10a` in the state `VALID`, a minimum of iOS 15.0, encryption `false`, exact Czech notes and both the internal and the external group `IN_BETA_TESTING`; the beta review is `APPROVED`.

The clean build-mac source at `e9b52fe` passed 75/75 focused tests and the analyze with no finding. The distribution artifact has a valid Sentry configuration in the environment `production`. After the build, approximately 1.62 GiB of archive, export, DerivedData, Pods and temporary data was removed; the simulator data and the signing were kept.

- Build 35 fixed the blocking of a new upload by an older automatic retry and added phase diagnostics. The subsequent physical test, however, documented a second independent bug: a temporarily refused second Keychain read ended the scheduler future and the attachment nevertheless stayed at "Waiting to upload". This build is therefore not the final fix of the iOS gallery; the complete fix comes only in the following slice.
- In the conversation detail, owners and moderators on a server with `bots-v1` can display the available bots and turn them on or off. The list loads only after the section is opened, handles an empty/error state and re-verifies the current permissions before every change.
- When the Apple Keychain temporarily refuses access during sleep or a dark wake, the application no longer reports this situation as a crash or as a missing password. The stored account stays untouched and both the synchronization and the push registration are safely repeated; a late attempt after an account is removed cannot re-register it.

## 0.1.0 (34) — 1 September 2026

Play: the AAB with Sentry and Rybbit enabled has 83,485,780 B and the SHA-256 `<fingerprint>`. The Publishing API uploaded it and committed it into the closed `alpha` track; a new edit returns `(34) 0.1.0` in the state `completed` and six genuinely translated sets of notes. TestFlight: the IPA has 30,024,771 B and the SHA-256 `<fingerprint>`. App Store Connect returns `VALID`, a minimum of iOS 15.0, encryption `false`, Czech notes and both the internal and the external group `IN_BETA_TESTING`; the beta review is `APPROVED`.

The Android 14 release build preserved the account as an upgrade and passed live through the app lock, both a cold and a warm Direct Share of text, References across a restart in light/dark, and the fixed composer. The iOS 18.6 update install preserved the account; the paperclip is at x=12 on its own on the left and Giphy, emoji, the microphone and Send are on the right at x=240/288/336/384. The signed native XCTests ended 27/27.

- The action row under the input field has the paperclip alone on the left. Giphy, emoji, the microphone and Send are grouped on the right again in their original order; the layout stays the same during loading and after an error of a voice message.
- On Android, text or one file from another application can be shared into NKS Talk. After both a cold and a warm start the exact account and conversation are chosen; the file is first safely copied into the application's storage and a repeated system delivery does not send it a second time.
- Ordinary HTTPS links in messages are displayed as an OpenGraph card on a server with the References API. An unknown provider has a safe generic preview; on an error the original inline link stays and a tap never uses a target planted by the server.
- One file can be dragged into an open conversation on Windows, macOS and Linux. A directory, several files or an input that is too large are rejected; an accepted file is immediately safely copied and continues with the same upload as the paperclip.
- In the settings on Android and iOS the app lock can be turned on. The accounts and messages are not shown after a start or a return from the background until the system confirms a biometric or the device passcode; a cancellation and an error leave the application locked with an option to try again.

## 0.1.0 (33) — 1 September 2026

Play: the AAB with Sentry and Rybbit enabled has 82,500,756 B and the SHA-256 `5239FEBE8009AFA24945F873148401F24152A3708913A2E58E3AB936A177DE38`. The Publishing API uploaded it and committed it into the closed `alpha` track; a new edit returns `(33) 0.1.0` in the state `completed` and six genuinely translated sets of notes. TestFlight: the IPA has 29,783,651 B and the SHA-256 `8D5E5C68F34ECC399262E4E0578598A9D3454E1377DBEC8A7CE93D75FE6E9DC2`. App Store Connect returns `VALID`, a minimum of iOS 15.0, encryption `false`, Czech notes and both the internal and the external group `IN_BETA_TESTING`; the beta review is `APPROVED`.

The Android release APK was installed as an upgrade on Android 14 with the account preserved. A cold start opened the signed-in conversation list, the process stayed alive and its log had no FATAL, no ANR and no unhandled exception.

- From the paperclip, a contact from the system address book can be picked and sent as a standard vCard attachment. Neither Android nor iOS requires blanket access to the contacts; the user picks exactly one card. The photo is removed from the export, the size is limited to 2 MiB and the attachment uses the same safe upload as the other files.
- Before every server-side mutation, the call lifecycle activates the exact Talk room session and carries its cookie only within that account. A real call started from a web Talk session appeared on iOS in the live banner and disappeared again after it ended. The WebRTC media and the join button stay disabled.
- Support for iOS Universal Links for the reference Nextcloud host is prepared. A single HTTPS/no-userinfo validator preserves the order of cold/warm links. The server now publishes a versioned AASA document for `/call/*` and `/index.php/call/*` without a redirect. The production Apple CDN returns the same document and iOS 18.6 opened an HTTPS link directly in the correct room without Safari.
- The Czech iOS system location permission no longer mixes in an English purpose string. Build 33 contains a separate Czech and English `InfoPlist.strings` and a live iOS 18.6 dialog showed the correct Czech sentence.
- The Android release license gate now tracks the exact Maven coordinates and the content of the real runtime graph too. A change of a dependency therefore regenerates the SBOM and the notice instead of using an old cached output; build 33 also covers `play-services-location` brought in by the production geolocation plugin.

## 0.1.0 (32) — 1 September 2026

Play: the AAB with Sentry and Rybbit enabled has 82,411,005 B and the SHA-256 `9E9A7A6B1558777F8E7070E3641AFBC4AED393A1DF0823A66CB44019B1845C02`. The Publishing API uploaded it and committed it into the closed `alpha` track; a new edit returns `(32) 0.1.0` in the state `completed` and six genuinely translated sets of notes. TestFlight: the IPA has 29,760,109 B and the SHA-256 `<fingerprint>`. App Store Connect returns `VALID`, a minimum of iOS 15.0, encryption `false`, Czech notes and both the internal and the external group `IN_BETA_TESTING`; the beta review is `APPROVED`.

The Android release APK was installed through `adb install -r` with the account preserved. It confirmed live the toolbar from the left edge, the Poll in the paperclip of a supported room and three identical threads after two further refresh cycles. The same commit on the preserved iOS 18.6 simulator confirmed the order of the toolbar, the Poll, a real conversation-list underlay during an edge swipe and a stable trio of threads after two pull-refresh gestures.

- The actions under the input line start from the left edge in the order paperclip, Giphy, emoji, microphone and Send. The same alignment applies during loading and after an error.
- Ordinary threads derived from replies no longer disappear every other refresh of the list. A refresh marks a locally derived row as recent again and preserves its subscription, detail and notification level; a server-side named row does not overwrite the local projection.
- An open paperclip menu reacts to the completion of a capability check. The Poll appears without the menu being closed and reopened; after a failed check only the loading state disappears and an unsupported action stays hidden.
- The iOS swipe back from the main conversation uses a real route above a live cached list. The interactive preview therefore shows real conversations, the same as a return from a thread detail. From a child detail the first step back returns the main conversation and only the second the list; the Android system back is unchanged.
- The peer's typing in a 1:1 conversation works again. Before the HPB connection, the client activates the Talk room, uses the returned non-zero session ID and holds the session cookie only in the memory of that account. The cookies are not shared even between two accounts on the same server. A serialized lease prevents an old cleanup from cancelling a newer session; a deactivation, a 401, closing the API and removing the account all end only their own generation. Account removal atomically closes the admission, the server-side session and the HPB lane before the credentials are revoked; a delayed activation cannot reopen it.

## 0.1.0 (31) — 1 September 2026

Play: the AAB with Sentry and Rybbit enabled has 82,281,069 B and the SHA-256 `011F43C5C9A8C187510E87A8B03DD3F801F23EEF8BE1F9F5EF3196BD34E9882A`. The Publishing API uploaded it and committed it into the closed `alpha` track; a new edit returns `(31) 0.1.0` in the state `completed`. TestFlight: the IPA has 29,724,195 B and the SHA-256 `<fingerprint>`. App Store Connect returns `VALID`, a minimum of iOS 15.0, encryption `false`, Czech notes and both the internal and the external group `IN_BETA_TESTING`; the beta review is `APPROVED`.

On the preserved iPhone 16 Pro Max / iOS 18.6 an upgrade installation from the same commit passed. A real photo from the PHPicker ended `completed` even with an older exhausted `retryable` job without a timer in the same room. The old job was preserved, the new source was released and the server confirmed the exact message ID and the file name through an authenticated context request. The test messages, the fixture and the local backup were removed after the evidence was taken.

- Secure Storage has versioned migrations of its own, separate from the schema of the database. An interrupted move of credentials is safely resumed, and a conflicting copy and an unknown newer version fail without deleting the app password.
- The desktop settings offer starting automatically after signing in. Windows uses the user `HKCU Run`, macOS 13+ `SMAppService` and Linux XDG Autostart; after a change the client re-verifies the real system state.
- Removing an account first stops its root and thread long polls, the upload requests and the retry timers. A late response after the logout can no longer write a state or start an upload again and the other accounts stay active.
- New remote messages in a conversation that is currently open are handed to the screen reader. The history, one's own outbox, system and reaction messages are not announced and several quick arrivals are merged into one short announcement.
- In the conversation detail a custom background colour of the messages can be set, or one can return to the application theme. The choice is separated by account and room, applies in threads too, and a contrast gate weakens it according to the light, the dark and the server theme so that the texts and the dividers stay readable.
- An old upload waiting for manual handling after its automatic retries were exhausted no longer blocks a newly picked photo in the same conversation. A newer attachment can go through both the upload and the finalize; the original job and its file are preserved for a manual retry or a cleanup.

## Earlier releases

- [August 2026 (builds 1–30)](docs/changelog/2026-08.md)
