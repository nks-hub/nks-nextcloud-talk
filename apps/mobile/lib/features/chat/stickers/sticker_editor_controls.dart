part of 'sticker_editor.dart';

extension _EditorControls on _StickerEditorState {
  Widget _stepSelector(AppLocalizations strings) {
    return Semantics(
      label: strings.stickerEditorTitle,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 290),
        child: SegmentedButton<bool>(
          showSelectedIcon: false,
          style: const ButtonStyle(visualDensity: VisualDensity.compact),
          segments: [
            ButtonSegment(
              value: false,
              label: Text(strings.stickerCutoutStep, maxLines: 1),
            ),
            ButtonSegment(
              value: true,
              enabled: _effects || _canFinish,
              label: Text(strings.stickerEffectTitle, maxLines: 1),
            ),
          ],
          selected: {_effects},
          onSelectionChanged: _busy
              ? null
              : (values) => _switchStep(values.single),
        ),
      ),
    );
  }

  Widget _editorBody(AppLocalizations strings) {
    return LayoutBuilder(
      builder: (context, box) {
        final wide = box.maxWidth >= 570 && box.maxWidth > box.maxHeight * 1.25;
        final controls = _controls(strings);
        final action = Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton(
              key: const Key('sticker-editor-primary'),
              onPressed: !_canFinish
                  ? null
                  : _effects
                  ? _finish
                  : () => _switchStep(true),
              child: Text(
                _effects
                    ? strings.stickerUseSelection
                    : strings.stickerContinueToEffects,
              ),
            ),
          ),
        );
        if (box.maxHeight < 104) {
          return SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(height: 96, child: _canvas(strings)),
                controls,
                action,
              ],
            ),
          );
        }
        if (wide) {
          return Row(
            children: [
              Expanded(child: _canvas(strings)),
              const VerticalDivider(width: 1),
              SizedBox(
                width: math.min(330.0, box.maxWidth * .42),
                child: Column(
                  children: [
                    Expanded(child: SingleChildScrollView(child: controls)),
                    action,
                  ],
                ),
              ),
            ],
          );
        }
        return Column(
          children: [
            Expanded(child: _canvas(strings)),
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: (box.maxHeight - 56) * (_effects ? .58 : .46),
              ),
              child: SingleChildScrollView(child: controls),
            ),
            action,
          ],
        );
      },
    );
  }

  Widget _controls(AppLocalizations strings) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_loadingMotion || _animation != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: SegmentedButton<bool>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: true,
                    icon: const Icon(Icons.motion_photos_on_outlined),
                    label: Text(strings.stickerMotionLive),
                  ),
                  ButtonSegment(
                    value: false,
                    icon: const Icon(Icons.photo_outlined),
                    label: Text(strings.stickerMotionStill),
                  ),
                ],
                selected: {_live},
                onSelectionChanged: _busy
                    ? null
                    : (v) => _switchMotion(v.single),
              ),
            ),
          if (_motionFailed)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(strings.stickerMotionUnavailable),
            ),
          if (!_effects) ...[
            FilledButton.tonalIcon(
              key: const Key('sticker-auto-cutout'),
              onPressed: _busy || _detecting ? null : _autoCutout,
              icon: _detecting
                  ? const SizedBox.square(
                      dimension: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.auto_awesome),
              label: Semantics(
                liveRegion: true,
                child: Text(
                  _detecting
                      ? strings.stickerFindingSubject
                      : strings.stickerRemoveBackground,
                ),
              ),
            ),
            if (_autoMiss ||
                (!_detecting && !_preview && _tool == _Tool.select))
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Semantics(
                  liveRegion: _autoMiss,
                  child: Text(
                    _autoMiss
                        ? strings.stickerManualCutoutHint
                        : strings.stickerSelectHint,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (mode, icon, label) in [
                  (
                    _Tool.select,
                    Icons.touch_app_outlined,
                    strings.stickerSelectObject,
                  ),
                  (_Tool.add, Icons.brush_outlined, strings.stickerAddMask),
                  (
                    _Tool.remove,
                    Icons.auto_fix_normal,
                    strings.stickerRemoveMask,
                  ),
                ])
                  Expanded(
                    child: Semantics(
                      selected: !_preview && _tool == mode,
                      child: TextButton(
                        style: TextButton.styleFrom(
                          alignment: Alignment.topCenter,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 2,
                            vertical: 4,
                          ),
                          foregroundColor: !_preview && _tool == mode
                              ? scheme.primary
                              : scheme.onSurfaceVariant,
                          backgroundColor: !_preview && _tool == mode
                              ? scheme.surfaceContainerHigh
                              : null,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: _busy ? null : () => _setTool(mode),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(icon, size: 20),
                            Text(label, textAlign: TextAlign.center),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ] else ...[
            _choices([
              for (final effect in StickerEffect.values)
                ChoiceChip(
                  label: Text(switch (effect) {
                    StickerEffect.original => strings.stickerEffectOriginal,
                    StickerEffect.outline => strings.stickerOutline,
                    StickerEffect.comic => strings.stickerEffectComic,
                    StickerEffect.puffy => strings.stickerEffectPuffy,
                    StickerEffect.shiny => strings.stickerEffectShiny,
                  }),
                  selected: effect == _effect,
                  onSelected:
                      _busy ||
                          (_live
                              ? _animation == null
                              : _layer?.bounds.isEmpty != false)
                      ? null
                      : (_) => _setEffect(effect),
                ),
            ]),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: TextField(
                controller: _caption,
                focusNode: _captionFocus,
                maxLength: 64,
                enabled: !_busy,
                textInputAction: TextInputAction.done,
                onChanged: (_) => _captionChanged(),
                decoration: InputDecoration(
                  isDense: true,
                  counterText: '',
                  prefixIcon: Icon(Icons.title, color: scheme.onSurfaceVariant),
                  labelText: strings.stickerCaption,
                  border: const OutlineInputBorder(),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _choices(List<Widget> items) => Wrap(spacing: 5, children: items);
}
