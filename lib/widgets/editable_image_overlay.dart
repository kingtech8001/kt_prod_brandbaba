import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

enum _ResizeHandle {
  topLeft(-1, -1, true),
  topCenter(0, -1, false),
  topRight(1, -1, true),
  middleLeft(-1, 0, false),
  middleRight(1, 0, false),
  bottomLeft(-1, 1, true),
  bottomCenter(0, 1, false),
  bottomRight(1, 1, true);

  final int dxSign;
  final int dySign;
  final bool isCorner;

  const _ResizeHandle(this.dxSign, this.dySign, this.isCorner);
}

/// An action button rendered inside [EditableImageOverlay]'s floating action pill.
class OverlayActionItem {
  final IconData icon;
  final Color color;
  final String tooltip;
  final VoidCallback onTap;

  const OverlayActionItem({
    required this.icon,
    required this.color,
    required this.tooltip,
    required this.onTap,
  });
}

/// Interactive canvas overlay for user-uploaded images and text boxes with
/// centered border handles, non-overlapping action pill, and sideways rotation.
class EditableImageOverlay extends StatefulWidget {
  final Rect rect;
  final double rotation;
  final bool flipX;
  final bool isSelected;
  final Size canvasSize;
  final Widget child;
  final VoidCallback onSelect;
  final ValueChanged<Rect> onRectChanged;
  final ValueChanged<double> onRotationChanged;
  final VoidCallback? onFlip;
  final VoidCallback? onRotate90;
  final VoidCallback? onDelete;
  final List<OverlayActionItem>? actions;

  const EditableImageOverlay({
    super.key,
    required this.rect,
    required this.rotation,
    this.flipX = false,
    required this.isSelected,
    required this.canvasSize,
    required this.child,
    required this.onSelect,
    required this.onRectChanged,
    required this.onRotationChanged,
    this.onFlip,
    this.onRotate90,
    this.onDelete,
    this.actions,
  });

  @override
  State<EditableImageOverlay> createState() => _EditableImageOverlayState();
}

class _EditableImageOverlayState extends State<EditableImageOverlay> {
  static const double _pad = 58.0;
  static const double _handleHitSize = 28.0;
  static const double _rotateHitSize = 36.0;
  static const double _minSize = 48.0;
  static const double _maxSize = 600.0;
  static const double _snapThreshold = 0.06;

  final GlobalKey _boxKey = GlobalKey();

  Offset? _dragLastGlobal;

  Offset? _resizeStartGlobal;
  Rect _resizeStartRect = Rect.zero;
  double _resizeStartRotation = 0.0;

  bool _isRotating = false;
  Offset? _rotateGlobalCenter;
  double _rotateStartPointerAngle = 0.0;
  double _rotateStartAngle = 0.0;
  double? _lastSnappedAngle;

  Widget _buildTransformedImage() {
    return Transform.flip(
      flipX: widget.flipX,
      child: widget.child,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isSelected) {
      return Positioned(
        left: widget.rect.left,
        top: widget.rect.top,
        width: widget.rect.width,
        height: widget.rect.height,
        child: Transform.rotate(
          angle: widget.rotation,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.onSelect,
            child: _buildTransformedImage(),
          ),
        ),
      );
    }

    final rect = widget.rect;
    final stackWidth = rect.width + _pad * 2;
    final stackHeight = rect.height + _pad * 2;
    final center = rect.center;

    return Positioned.fill(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: center.dx - stackWidth / 2,
            top: center.dy - stackHeight / 2,
            width: stackWidth,
            height: stackHeight,
            child: Transform.rotate(
              angle: widget.rotation,
              alignment: Alignment.center,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  /// IMAGE BODY + SELECTION BORDER + DRAG
                  Positioned(
                    left: _pad,
                    top: _pad,
                    width: rect.width,
                    height: rect.height,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onPanStart: (details) {
                        _dragLastGlobal = details.globalPosition;
                      },
                      onPanUpdate: (details) {
                        if (_dragLastGlobal == null) return;
                        final delta = details.globalPosition - _dragLastGlobal!;
                        _dragLastGlobal = details.globalPosition;
                        widget.onRectChanged(widget.rect.shift(delta));
                      },
                      onPanEnd: (_) => _dragLastGlobal = null,
                      onPanCancel: () => _dragLastGlobal = null,
                      child: Container(
                        key: _boxKey,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            _buildTransformedImage(),
                            IgnorePointer(
                              child: Container(
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: Colors.orange,
                                    width: 2,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.white.withValues(alpha: 0.45),
                                      blurRadius: 0,
                                      spreadRadius: 0.5,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  /// RESIZE HANDLES
                  for (final handle in _ResizeHandle.values)
                    if (_shouldShowHandle(handle, rect))
                      _buildResizeHandle(handle, rect),

                  /// CONNECTOR LINE TO ROTATE HANDLE
                  Positioned(
                    left: _pad + rect.width / 2 - 1,
                    top: _pad + rect.height + 1,
                    width: 2,
                    height: 17,
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: Colors.orange,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.25),
                              blurRadius: 2,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  /// ROTATE KNOB
                  Positioned(
                    left: _pad + rect.width / 2 - _rotateHitSize / 2,
                    top: _pad + rect.height + 16,
                    width: _rotateHitSize,
                    height: _rotateHitSize,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onPanStart: _onRotateStart,
                      onPanUpdate: _onRotateUpdate,
                      onPanEnd: (_) => _endRotate(),
                      onPanCancel: _endRotate,
                      child: Center(
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 120),
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: _isRotating ? Colors.orange : Colors.white,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.orange,
                              width: 2,
                            ),
                            boxShadow: const [
                              BoxShadow(
                                color: Colors.black26,
                                blurRadius: 5,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.rotate_right,
                            size: 16,
                            color: _isRotating ? Colors.white : Colors.orange,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          /// UPRIGHT FLOATING ACTION BAR OR LIVE ANGLE BADGE
          if (_isRotating)
            _buildAngleBadge(rect)
          else
            _buildFloatingActionPill(rect),
        ],
      ),
    );
  }

  bool _shouldShowHandle(_ResizeHandle handle, Rect rect) {
    if (handle.isCorner) return true;
    if (handle.dxSign == 0) return rect.width >= 60;
    return rect.height >= 60;
  }

  Widget _buildResizeHandle(_ResizeHandle handle, Rect rect) {
    final left = _pad + (handle.dxSign + 1) * rect.width / 2 - _handleHitSize / 2;
    final top = _pad + (handle.dySign + 1) * rect.height / 2 - _handleHitSize / 2;

    Widget visual;
    if (handle.isCorner) {
      visual = Container(
        width: 13,
        height: 13,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.orange, width: 2),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 3,
              offset: Offset(0, 1),
            ),
          ],
        ),
      );
    } else {
      final isHorizontalEdge = handle.dxSign == 0;
      visual = Container(
        width: isHorizontalEdge ? 22 : 6,
        height: isHorizontalEdge ? 6 : 22,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: Colors.orange, width: 1.5),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 3,
              offset: Offset(0, 1),
            ),
          ],
        ),
      );
    }

    return Positioned(
      left: left,
      top: top,
      width: _handleHitSize,
      height: _handleHitSize,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onPanStart: (details) {
          _resizeStartGlobal = details.globalPosition;
          _resizeStartRect = widget.rect;
          _resizeStartRotation = widget.rotation;
        },
        onPanUpdate: (details) => _onResizeUpdate(handle, details),
        onPanEnd: (_) => _resizeStartGlobal = null,
        onPanCancel: () => _resizeStartGlobal = null,
        child: Center(child: visual),
      ),
    );
  }

  void _onResizeUpdate(_ResizeHandle handle, DragUpdateDetails details) {
    if (_resizeStartGlobal == null) return;

    final globalDelta = details.globalPosition - _resizeStartGlobal!;
    final cosR = math.cos(_resizeStartRotation);
    final sinR = math.sin(_resizeStartRotation);

    final localDx = globalDelta.dx * cosR + globalDelta.dy * sinR;
    final localDy = -globalDelta.dx * sinR + globalDelta.dy * cosR;

    double newW = _resizeStartRect.width;
    double localShiftX = 0;
    if (handle.dxSign != 0) {
      newW = (_resizeStartRect.width + handle.dxSign * localDx)
          .clamp(_minSize, _maxSize);
      localShiftX = handle.dxSign * (newW - _resizeStartRect.width) / 2;
    }

    double newH = _resizeStartRect.height;
    double localShiftY = 0;
    if (handle.dySign != 0) {
      newH = (_resizeStartRect.height + handle.dySign * localDy)
          .clamp(_minSize, _maxSize);
      localShiftY = handle.dySign * (newH - _resizeStartRect.height) / 2;
    }

    final startCenter = _resizeStartRect.center;
    final worldShiftX = localShiftX * cosR - localShiftY * sinR;
    final worldShiftY = localShiftX * sinR + localShiftY * cosR;

    widget.onRectChanged(
      Rect.fromCenter(
        center: Offset(
          startCenter.dx + worldShiftX,
          startCenter.dy + worldShiftY,
        ),
        width: newW,
        height: newH,
      ),
    );
  }

  void _onRotateStart(DragStartDetails details) {
    final box = _boxKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return;

    _rotateGlobalCenter = box.localToGlobal(box.size.center(Offset.zero));
    _rotateStartPointerAngle = math.atan2(
      details.globalPosition.dy - _rotateGlobalCenter!.dy,
      details.globalPosition.dx - _rotateGlobalCenter!.dx,
    );
    _rotateStartAngle = widget.rotation;
    _lastSnappedAngle = null;
    setState(() => _isRotating = true);
  }

  void _onRotateUpdate(DragUpdateDetails details) {
    if (_rotateGlobalCenter == null) return;
    final currentPointerAngle = math.atan2(
      details.globalPosition.dy - _rotateGlobalCenter!.dy,
      details.globalPosition.dx - _rotateGlobalCenter!.dx,
    );
    double rawAngle = _normalizeAngle(
      _rotateStartAngle + (currentPointerAngle - _rotateStartPointerAngle),
    );

    const snapTargets = [0.0, math.pi / 2, -math.pi / 2, math.pi, -math.pi];
    double finalAngle = rawAngle;
    double? matchedSnap;
    for (final target in snapTargets) {
      if ((rawAngle - target).abs() < _snapThreshold) {
        finalAngle = target == -math.pi ? math.pi : target;
        matchedSnap = finalAngle;
        break;
      }
    }

    if (matchedSnap != null && _lastSnappedAngle != matchedSnap) {
      HapticFeedback.selectionClick();
    }
    _lastSnappedAngle = matchedSnap;

    widget.onRotationChanged(finalAngle);
  }

  void _endRotate() {
    _rotateGlobalCenter = null;
    _lastSnappedAngle = null;
    if (_isRotating) {
      setState(() => _isRotating = false);
    }
  }

  double _normalizeAngle(double angle) {
    double a = angle;
    while (a > math.pi) {
      a -= 2 * math.pi;
    }
    while (a < -math.pi) {
      a += 2 * math.pi;
    }
    return a;
  }

  double _aabbHalfHeight(Rect rect) {
    return (rect.width * math.sin(widget.rotation).abs() +
            rect.height * math.cos(widget.rotation).abs()) /
        2;
  }

  Widget _buildAngleBadge(Rect rect) {
    final degrees = (widget.rotation * 180 / math.pi).round();
    final aabbHalfH = _aabbHalfHeight(rect);
    final top = (rect.center.dy - aabbHalfH - 42)
        .clamp(8.0, double.infinity)
        .toDouble();
    final left = (rect.center.dx - 28)
        .clamp(8.0, math.max(8.0, widget.canvasSize.width - 64.0))
        .toDouble();

    return Positioned(
      left: left,
      top: top,
      child: IgnorePointer(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.85),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.orange, width: 1),
          ),
          child: Text(
            "$degrees°",
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFloatingActionPill(Rect rect) {
    final items = widget.actions ??
        [
          if (widget.onFlip != null)
            OverlayActionItem(
              icon: Icons.flip,
              color: Colors.black87,
              tooltip: "Flip",
              onTap: widget.onFlip!,
            ),
          if (widget.onRotate90 != null)
            OverlayActionItem(
              icon: Icons.rotate_right,
              color: Colors.orange.shade700,
              tooltip: "Rotate 90°",
              onTap: widget.onRotate90!,
            ),
          if (widget.onDelete != null)
            OverlayActionItem(
              icon: Icons.delete_outline,
              color: Colors.redAccent,
              tooltip: "Delete",
              onTap: widget.onDelete!,
            ),
        ];

    if (items.isEmpty) return const SizedBox.shrink();

    final double pillWidth = items.length * 38.0 + (items.length - 1) * 1.0 + 6.0;
    const double pillHeight = 36;
    final aabbHalfH = _aabbHalfHeight(rect);

    double pillTop = rect.center.dy - aabbHalfH - pillHeight - 14;
    if (pillTop < 8.0) {
      final belowTop = rect.center.dy + aabbHalfH + 54;
      final maxBelowTop = widget.canvasSize.height - pillHeight - 72;
      pillTop = belowTop <= maxBelowTop ? belowTop : 8.0;
    }

    final pillLeft = (rect.center.dx - pillWidth / 2)
        .clamp(8.0, math.max(8.0, widget.canvasSize.width - pillWidth - 8.0))
        .toDouble();

    return Positioned(
      left: pillLeft,
      top: pillTop,
      child: Container(
        width: pillWidth,
        height: pillHeight,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.orange.withValues(alpha: 0.35)),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 8,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (int i = 0; i < items.length; i++) ...[
                if (i > 0)
                  Container(width: 1, height: 18, color: Colors.grey.shade200),
                _pillActionButton(
                  icon: items[i].icon,
                  color: items[i].color,
                  tooltip: items[i].tooltip,
                  onTap: items[i].onTap,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _pillActionButton({
    required IconData icon,
    required Color color,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: SizedBox(
          width: 38,
          height: 36,
          child: Icon(icon, size: 18, color: color),
        ),
      ),
    );
  }
}

/// Compact sideways rotation control bar shown while an uploaded image is selected.
class ImageRotationBar extends StatelessWidget {
  final double rotation;
  final ValueChanged<double> onRotationChanged;
  final VoidCallback onRotateLeft90;
  final VoidCallback onRotateRight90;
  final VoidCallback onReset;

  const ImageRotationBar({
    super.key,
    required this.rotation,
    required this.onRotationChanged,
    required this.onRotateLeft90,
    required this.onRotateRight90,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    final degrees = (rotation * 180 / math.pi).round().clamp(-180, 180);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.84),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.orange.withValues(alpha: 0.55)),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          _stepButton(
            icon: Icons.rotate_left,
            tooltip: "Rotate Left 90°",
            onTap: onRotateLeft90,
          ),
          Expanded(
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 3,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
                overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
                activeTrackColor: Colors.orange,
                inactiveTrackColor: Colors.white24,
                thumbColor: Colors.white,
              ),
              child: Slider(
                value: degrees.toDouble(),
                min: -180,
                max: 180,
                onChanged: (deg) {
                  final snapped = deg.abs() < 2.5 ? 0.0 : deg;
                  onRotationChanged(snapped * math.pi / 180);
                },
              ),
            ),
          ),
          GestureDetector(
            onTap: onReset,
            child: Container(
              constraints: const BoxConstraints(minWidth: 46),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.orange.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.orange.withValues(alpha: 0.6),
                ),
              ),
              child: Text(
                "$degrees°",
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(width: 4),
          _stepButton(
            icon: Icons.rotate_right,
            tooltip: "Rotate Right 90°",
            onTap: onRotateRight90,
          ),
        ],
      ),
    );
  }

  Widget _stepButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: SizedBox(
            width: 34,
            height: 34,
            child: Icon(icon, size: 20, color: Colors.white),
          ),
        ),
      ),
    );
  }
}
