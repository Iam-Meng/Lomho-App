import 'dart:math' as math;

import 'package:flutter/material.dart';

class DownwardMenu<T> extends StatefulWidget {
  const DownwardMenu({
    super.key,
    required this.child,
    required this.values,
    required this.itemBuilder,
    required this.onSelected,
  });

  final Widget child;
  final List<T> values;
  final Widget Function(BuildContext context, T value, VoidCallback select)
  itemBuilder;
  final ValueChanged<T> onSelected;

  @override
  State<DownwardMenu<T>> createState() => _DownwardMenuState<T>();
}

class _DownwardMenuState<T> extends State<DownwardMenu<T>> {
  final LayerLink _link = LayerLink();
  final GlobalKey _anchorKey = GlobalKey();
  OverlayEntry? _entry;
  double _menuWidth = 0;
  double _menuHeight = 0;

  @override
  void dispose() {
    _removeMenu();
    super.dispose();
  }

  void _openMenu() {
    if (_entry != null) return;
    final anchor = _anchorKey.currentContext!.findRenderObject()! as RenderBox;
    final overlay = Overlay.of(context);
    final overlayBox = overlay.context.findRenderObject()! as RenderBox;
    final anchorTop = overlayBox.globalToLocal(
      anchor.localToGlobal(Offset.zero),
    );
    final media = MediaQuery.of(context);
    _menuWidth = anchor.size.width;
    _menuHeight = math.max(
      48,
      overlayBox.size.height -
          anchorTop.dy -
          anchor.size.height -
          media.padding.bottom -
          media.viewInsets.bottom -
          8,
    );

    _entry = OverlayEntry(
      builder: (context) => Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: _removeMenu,
            ),
          ),
          CompositedTransformFollower(
            link: _link,
            targetAnchor: Alignment.bottomLeft,
            followerAnchor: Alignment.topLeft,
            showWhenUnlinked: false,
            child: Material(
              color: Theme.of(context).colorScheme.surface,
              elevation: 8,
              borderRadius: BorderRadius.circular(12),
              clipBehavior: Clip.antiAlias,
              child: SizedBox(
                width: _menuWidth,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: _menuHeight),
                  child: ListView(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    shrinkWrap: true,
                    children: [
                      for (final value in widget.values)
                        widget.itemBuilder(
                          context,
                          value,
                          () => _select(value),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
    overlay.insert(_entry!);
  }

  void _select(T value) {
    _removeMenu();
    widget.onSelected(value);
  }

  void _removeMenu() {
    _entry?.remove();
    _entry = null;
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _link,
      child: SizedBox(
        key: _anchorKey,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _openMenu,
          child: widget.child,
        ),
      ),
    );
  }
}
