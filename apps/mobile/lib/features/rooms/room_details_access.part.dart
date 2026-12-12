part of 'room_details_screen.dart';

extension _RoomDetailsAccess on _RoomDetailsStateLogic {
  bool get _isClassified => _room?.isClassified ?? false;
  bool get _isPreserved => _room?.isPreserved ?? false;

  bool get _canViewParticipants => _isModerator || _room?.isChannel != true;

  /// Owners, moderators and guest moderators may rename the conversation and
  /// change its description; a plain participant must never see these.
  bool get _isModerator {
    return switch (participantRoleFor(_room?.participantType ?? -1)) {
      ParticipantRole.owner ||
      ParticipantRole.moderator ||
      ParticipantRole.guestModerator => true,
      _ => false,
    };
  }

  /// The server is the source of truth for whether leaving is currently
  /// allowed (e.g. it is refused for the last moderator); default to hidden
  /// when that could not be determined from the cached room.
  bool get _canLeave => _room?.canLeaveConversation ?? false;

  /// The server decides who may delete a conversation for everyone: it is
  /// refused without moderator rights and in one-to-one conversations, and
  /// reports that as `canDeleteConversation`. Hidden when the cached room
  /// could not be parsed, and paired with the local moderator check so a
  /// plain participant never sees the action.
  bool get _canDelete =>
      _isModerator && !_isPreserved && (_room?.canDeleteConversation ?? false);

  int get _roomType => _room?.type ?? widget.conversation.roomType;

  bool get _isPublic => _roomType == _roomTypePublic;

  /// The three administration endpoints the server only accepts for group and
  /// public conversations. Talk answers `400` for every other type on
  /// read-only and lobby ("only group and public conversation"), and
  /// `BanService::createBan` throws `InvalidArgumentException('room')` unless
  /// the room is `TYPE_GROUP` or `TYPE_PUBLIC`.
  bool get _isGroupOrPublic =>
      _roomType == _roomTypeGroup || _roomType == _roomTypePublic;

  /// Making a conversation public is only offered for a group conversation,
  /// and making it private only for a public one — the server answers `400`
  /// for the other direction.
  bool get _canToggleGuests =>
      const {1, 2}.contains(_room?.participantType) &&
      _isGroupOrPublic &&
      !_isPreserved &&
      !_isClassified;

  /// Letting somebody in only exists where there is a room to let them into.
  ///
  /// Measured against Talk 24.0.2 on 6 September 2026 by posting an invented
  /// user id, so the room type is the only thing under test: an owned GROUP
  /// room answers `404` — the endpoint works, the user does not exist — while
  /// the note-to-self room answers `400`, refusing the room before it ever
  /// looks the user up. The button used to be offered there anyway, because
  /// you are the owner of your own notes: it opened the picker, let a real
  /// person be chosen, and only then failed.
  bool get _canAddParticipants => _isModerator && _isGroupOrPublic;

  /// A password only exists on a public conversation: Talk answers `403`
  /// "When the conversation is not a public conversation".
  bool get _canSetPassword => _isModerator && _isPublic;

  bool get _canSetReadOnly =>
      _isModerator &&
      _isGroupOrPublic &&
      _talkFeatures.contains(_readOnlyCapability);

  /// Discovery is a group/public conversation setting: Talk answers `400`
  /// for a one-to-one one, exactly as it does for read-only.
  bool get _canSetListable =>
      _isModerator &&
      _isGroupOrPublic &&
      !_isPreserved &&
      !_isClassified &&
      _talkFeatures.contains(_listableCapability);

  /// What the server last said. An undocumented value is shown as the
  /// closed scope rather than guessed at, so a stranger value can never read
  /// as "everyone can find this".
  RoomListableScope get _listableScope =>
      RoomListableScope.fromWire(_room?.listable ?? 0) ??
      RoomListableScope.participantsOnly;

  bool get _canSetLobby =>
      _isModerator &&
      _isGroupOrPublic &&
      _talkFeatures.contains(_lobbyCapability);

  /// Talk offers breakout rooms on group conversations only, to moderators,
  /// with the `breakout-rooms-v1` capability. A breakout room itself is
  /// marked by `objectType == 'room'` (its `objectId` is the parent's token).
  bool get _canManageBreakoutRooms =>
      _isModerator &&
      !_isClassified &&
      _room?.type == _roomTypeGroup &&
      _room?.objectType != _breakoutObjectType &&
      _talkFeatures.contains(_breakoutCapability);

  bool get _isBreakoutRoom =>
      _room?.objectType == _breakoutObjectType &&
      _talkFeatures.contains(_breakoutCapability);

  /// Only a NON-moderator switches, and only in free mode with the session
  /// started — a moderator is already in every breakout room and the server
  /// refuses their switch outright
  /// (`BreakoutRoomService::switchBreakoutRoom`). The move is asked for on the
  /// PARENT, which is where this tile sits.
  bool get _canSwitchBreakoutRoom =>
      !_isModerator &&
      _room?.objectType != _breakoutObjectType &&
      _breakoutMode == 3 &&
      _breakoutStatus == 1 &&
      _talkFeatures.contains(_breakoutCapability);
}
