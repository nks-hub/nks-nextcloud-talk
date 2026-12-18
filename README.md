# OwnTalk

[![Build](https://img.shields.io/github/actions/workflow/status/nks-hub/nks-nextcloud-talk/build.yml?label=build)](https://github.com/nks-hub/nks-nextcloud-talk/actions/workflows/build.yml)
[![Release](https://img.shields.io/github/v/release/nks-hub/nks-nextcloud-talk?label=release)](https://github.com/nks-hub/nks-nextcloud-talk/releases)
[![Flutter](https://img.shields.io/badge/Flutter-3.44%20%7C%20Dart%203.12+-02569B.svg?logo=flutter&logoColor=white)](https://flutter.dev)
[![Platforms](https://img.shields.io/badge/platform-Android%20%7C%20iOS%20%7C%20Windows%20%7C%20macOS%20%7C%20Linux-111827.svg)](#requirements)
[![Nextcloud Talk](https://img.shields.io/badge/Nextcloud%20Talk-22+-0082C9.svg?logo=nextcloud&logoColor=white)](#requirements)
[![License: GPL-3.0-or-later](https://img.shields.io/badge/License-GPL--3.0--or--later-blue.svg)](LICENSE)

> OwnTalk is an independent Nextcloud Talk client for Android, iOS, Windows, macOS and Linux. You can chat and make calls from several accounts, including accounts on different servers.

![OwnTalk 1.3.4 on desktop, showing the conversation list and a group sharing a photograph](docs/screenshots/desktop-chat.png)

## Features

- 💬 **Conversations** - Reply in a thread, react, mention people, search across chats, or pin a message. Search results open at the matching message.
- 📤 **Sharing and forwarding** - Preview a file or message, search your conversations and confirm the recipient. The picker shows names and avatars. Android also offers recent conversations in the system share sheet.
- 📎 **Attachments** - Send photos, files, voice messages, locations, contacts, polls and GIFs. A copied image can go into a draft with a caption or be sent directly when a preview is available.
- 📍 **Notes on photos** - Pin a note to a spot on a shared photo and reply to it. With OwnTalk Extensions, the conversation shows how many notes a photo has and tells you about new ones.
- 🎨 **Stickers** - Make a sticker from a photo or import an animation. With OwnTalk Extensions, you can place, rotate or resize a sticker on a message or a photo in an album.
- 📞 **Calls** - Start audio or video calls, invite participants and share your screen. OwnTalk supports Talk's internal signalling and its high-performance backend.
- 🔔 **Notifications** - Android and iOS can alert you while the app is closed. Windows and macOS show system notifications while OwnTalk is running. Chat notifications can include the sender's avatar.
- 📴 **Offline access** - Read cached conversations and history. Messages written offline stay in the outbox until the connection returns.
- 🖥️ **Desktop controls** - Keep the chat and its details side by side. Right-click a conversation, message or image to open its actions at the pointer. The desktop app can check GitHub Releases for updates.
- ✍️ **Composing** - Format text with Markdown, schedule a message or send it silently. A paste longer than 4,000 characters or 40 lines becomes a text or Markdown attachment for review.
- 🌐 **Language and appearance** - Use OwnTalk in English or Czech, switch between light and dark themes, and set a conversation background. Biometric app lock is available on supported devices.

## Requirements

- A Nextcloud account on a server with Talk 22 (Nextcloud 32) or later.
- Android 7.0 (API 24) or later, iOS 15 or later, macOS 11 or later, Windows or Linux.

## Installation

| Platform | Where to get OwnTalk |
| --- | --- |
| Android | Install OwnTalk from [Google Play](https://play.google.com/store/apps/details?id=com.nkshub.nextcloudtalk) or download the APK from [GitHub Releases](https://github.com/nks-hub/nks-nextcloud-talk/releases/latest). Beta builds come through [closed testing on Google Play](https://play.google.com/apps/testing/com.nkshub.nextcloudtalk). |
| iOS | Download OwnTalk from the [App Store](https://apps.apple.com/app/owntalk/id6805831712). |
| Windows | Download the Windows installer from [GitHub Releases](https://github.com/nks-hub/nks-nextcloud-talk/releases/latest). The installer is unsigned and SmartScreen may show a warning. |
| macOS | Download and unpack the macOS ZIP from [GitHub Releases](https://github.com/nks-hub/nks-nextcloud-talk/releases/latest). It contains a Developer ID-signed, notarized app for Apple silicon and Intel Macs. |
| Linux | Download the Linux desktop archive from [GitHub Releases](https://github.com/nks-hub/nks-nextcloud-talk/releases/latest). |

Existing installations under the former NKS Talk name keep their accounts and conversations when updated.

## Usage

Open **Add account**, enter the address of your Nextcloud server and approve the sign-in in your browser. Open a conversation to write a message or start a call. You can add another server from Settings.

### Share a file or paste an image

In the system share sheet on Android or iOS, choose **OwnTalk**. Check the preview, choose a conversation under the right account and tap **Send**. To share an existing message with another conversation, use its **Forward** action.

When you copy an image, OwnTalk offers it above the message field. Tap **Add to message** to attach it and write a caption. If the card shows a preview, its arrow sends the image immediately. On platforms that ask permission to read the clipboard, tap the card to read and attach the image.

<p>
  <img src="docs/screenshots/phone-sharing.png" width="270" alt="Share to a conversation with a photo preview and Sam Reed selected">
  <img src="docs/screenshots/phone-clipboard.png" width="270" alt="Image from clipboard card with an attach action, a send arrow and a dismiss button">
</p>

### Use the desktop menu

Right-click a message to reply, copy its text, forward it, react or save it to a collection. The available actions depend on the message and your permissions.

![Compact action menu beside a message in the desktop chat](docs/screenshots/desktop-menu.png)

<details>
<summary>Conversation list, mobile chat and conversation details</summary>

<p>
  <img src="docs/screenshots/phone-conversations.png" width="240" alt="Phone conversation list with avatars, unread counts and filters">
  <img src="docs/screenshots/phone-chat.png" width="240" alt="Phone group chat with an image and a reply in the composer">
  <img src="docs/screenshots/phone-details.png" width="240" alt="Conversation appearance settings on a phone">
</p>

![Desktop chat with the conversation details panel open](docs/screenshots/desktop-details.png)

</details>

The screenshots show [OwnTalk 1.3.4 (136)](https://github.com/nks-hub/nks-nextcloud-talk/releases/tag/v1.3.4%2B136) with fictional people and conversations. The photograph shared in the chat is [Earthrise, taken by William Anders on Apollo 8 (NASA)](https://images.nasa.gov/details/as08-14-2383).

### Server extension and notifications

[OwnTalk Extensions](https://github.com/nks-hub/owntalk-extensions) is an optional server app for shared backgrounds, bubble colours, a quick emoji and sticker collections. Extension 0.10.0 requires Nextcloud 34 or 35 and PHP 8.2 or later. Talk roles control who may change a conversation's appearance. A server with `notify_push` can deliver changes to the other participants as they happen.

Android and iOS use Nextcloud push v2 through [nks-talk-notify](https://github.com/nks-hub/nks-talk-notify), which delivers through FCM and APNs. The gateway README explains how an administrator registers a server. Android also supports Web Push through UnifiedPush on Nextcloud 34 or later. Open **Settings → Push notifications** to choose it. While OwnTalk is running, it can also listen to Nextcloud Client Push (`notify_push`). See the [notification architecture](docs/architecture/notifications.md) for the platform details.

## Related projects

[OwnNotes](https://github.com/nks-hub/ownnotes) is our client for Nextcloud Notes. It keeps notes available offline and syncs them with the Notes app on your server.

## Development

The [Flutter app](apps/mobile) uses the [talk_protocol Dart package](packages/talk_protocol) for the Nextcloud Talk API. CI uses Flutter 3.44.4 and Dart 3.12. Windows and Linux builds also need a JDK with `JAVA_HOME` set because a native dependency uses JNI. CI uses JDK 17. On Debian-based Linux distributions, install `libgstreamer1.0-dev`, `libgstreamer-plugins-base1.0-dev`, `libcurl4-openssl-dev` and `default-jdk-headless` alongside the Flutter build dependencies. If CMake still uses an old install path after a failed Linux build, run `flutter clean` before rebuilding.

```sh
cd apps/mobile
flutter pub get
flutter analyze
flutter test
cd ../../packages/talk_protocol
dart pub get
dart test
```

Run the protocol tests with the Dart VM. Several tests compile an executable with `Platform.resolvedExecutable`. For live checks against a test Nextcloud instance, set `NEXTCLOUD_TALK_ORIGIN`, `NEXTCLOUD_TALK_USERNAME` and `NEXTCLOUD_TALK_APP_PASSWORD`. Room search also needs `NEXTCLOUD_TALK_TEST_ROOM_TOKEN` for a conversation with messages. Set `NEXTCLOUD_TALK_SEARCH_TERM` to choose the search text.

<details>
<summary>Desktop keyboard tests, native macOS tests and CI</summary>

The Windows keyboard test drives a foreground window through `SendInput`. Run `apps/mobile/integration_test/desktop_composer_keys_test.dart` on a dedicated test host with `NKS_TALK_INTEGRATION_TEST=1` and `OWNTALK_ALLOW_GUI_TESTS=1`. The [GUI test guard](apps/mobile/integration_test/gui_test_guard.dart) checks the host before opening a window.

The macOS native suite needs Apple Development signing for APNs and the shared keychain. Run the suite from `apps/mobile` with your team's signing settings.

```sh
xcodebuild test -workspace macos/Runner.xcworkspace -scheme Runner \
  -destination 'platform=macOS' -parallel-testing-enabled NO \
  CODE_SIGN_IDENTITY='Apple Development' \
  APPLE_TEAM_ID="$APPLE_TEAM_ID" DEVELOPMENT_TEAM="$APPLE_TEAM_ID" \
  -allowProvisioningUpdates -allowProvisioningDeviceRegistration \
  -authenticationKeyPath "$ASC_KEY_PATH" \
  -authenticationKeyID "$ASC_KEY_ID" \
  -authenticationKeyIssuerID "$ASC_ISSUER_ID"
```

A manual [build workflow](https://github.com/nks-hub/nks-nextcloud-talk/actions/workflows/build.yml) accepts `tests_only=true` to run the checks without packaging. Apple releases are built on a Mac.

</details>

See the [documentation index](docs/README.md), [app architecture](docs/architecture/flutter-foundation.md), [system design](docs/architecture/system-design.md), [decision log](docs/architecture/decisions.md) and [changelog](CHANGELOG.md).

## Contributing

Read [CONTRIBUTING.md](CONTRIBUTING.md) and run `python tool/public_repo_gate.py` before pushing.

1. Fork the repository.
2. Create a branch with `git switch -c feature/your-change`.
3. Commit your changes with a message such as `feat: add a chat shortcut`.
4. Push the branch to your fork.
5. Open a pull request.

## Support

- 📧 **Email:** [dev@nks-hub.cz](mailto:dev@nks-hub.cz)
- 🐛 **Bug reports:** [GitHub Issues](https://github.com/nks-hub/nks-nextcloud-talk/issues)
- ⭐ **Stars:** if you use OwnTalk, a star on GitHub helps other people find it.

## License

GPL-3.0-or-later — see [LICENSE](LICENSE) for details.

Czech emoji names come from Unicode CLDR and use the [Unicode license](https://www.unicode.org/license.txt). The Apollo 8 photograph is credited above.

## Star history

[![Star History Chart](https://api.star-history.com/svg?repos=nks-hub/nks-nextcloud-talk&type=Date)](https://www.star-history.com/?repos=nks-hub%2Fnks-nextcloud-talk&type=date)

---

<p align="center">Made with ❤️ by <a href="https://github.com/nks-hub">NKS Hub</a></p>
