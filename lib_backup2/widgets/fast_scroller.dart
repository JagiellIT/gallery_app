import 'dart:async';
import 'package:flutter/material.dart';

typedef OnSelectLabel = void Function(String label);

class FastScroller extends StatefulWidget {
  final List<String> labels;
  final OnSelectLabel onSelect;
  final double collapsedWidth;
  final double expandedWidth;
  final TextStyle? textStyle;
  final Color? thumbColor;
  final Duration expandDelay;

  const FastScroller({
    super.key,
    required this.labels,
    required this.onSelect,
    this.collapsedWidth = 28,
    this.expandedWidth = 120,
    this.textStyle,
    this.thumbColor,
    this.expandDelay = const Duration(milliseconds: 300),
  });

  @override
  State<FastScroller> createState() => _FastScrollerState();
}

class _FastScrollerState extends State<FastScroller> with SingleTickerProviderStateMixin {
  bool _expanded = false;
  int _activeIndex = -1;
  Timer? _longPressTimer;
  late AnimationController _anim;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(vsync: this, duration: const Duration(milliseconds: 180));
  }

  @override
  void dispose() {
    _longPressTimer?.cancel();
    _anim.dispose();
    super.dispose();
  }

  void _startLongPressTimer() {
    _longPressTimer?.cancel();
    _longPressTimer = Timer(widget.expandDelay, () {
      setState(() {
        _expanded = true;
        _anim.forward();
      });
    });
  }

  void _cancelLongPressTimer() {
    _longPressTimer?.cancel();
  }

  void _handleDrag(Offset localPosition, BoxConstraints constraints) {
    if (widget.labels.isEmpty) return;
    final dy = localPosition.dy.clamp(0.0, constraints.maxHeight);
    final fraction = dy / constraints.maxHeight;
    final index = (fraction * widget.labels.length).floor().clamp(0, widget.labels.length - 1);
    if (index != _activeIndex) {
      setState(() => _activeIndex = index);
      widget.onSelect(widget.labels[index]);
    }
  }

  @override
  Widget build(BuildContext context) {
    final labels = widget.labels;
    return AnimatedBuilder(
      animation: _anim,
      builder: (context, child) {
        final width = widget.collapsedWidth + (widget.expandedWidth - widget.collapsedWidth) * _anim.value;
        return SizedBox(
          width: width,
          child: GestureDetector(
            onLongPressStart: (_) => _startLongPressTimer(),
            onLongPressEnd: (_) {
              _cancelLongPressTimer();
              if (!_expanded) {
                setState(() {
                  _expanded = true;
                  _anim.forward();
                });
              }
            },
            onLongPressCancel: () => _cancelLongPressTimer(),
            onVerticalDragUpdate: (details) {
              if (!_expanded) return;
              final renderBox = context.findRenderObject() as RenderBox?;
              if (renderBox == null) return;
              final local = renderBox.globalToLocal(details.globalPosition);
              _handleDrag(local, BoxConstraints.tight(renderBox.size));
            },
            onLongPressUp: () {
              Future.delayed(const Duration(milliseconds: 300), () {
                if (mounted) {
                  _anim.reverse();
                  setState(() => _expanded = false);
                }
              });
            },
            child: Container(
              alignment: Alignment.center,
              color: Colors.transparent,
              child: _expanded ? _buildExpanded(context, labels) : _buildCollapsed(context),
            ),
          ),
        );
      },
    );
  }

  Widget _buildCollapsed(BuildContext context) {
    return Center(
      child: Container(
        width: widget.collapsedWidth,
        height: 56,
        decoration: BoxDecoration(
          color: (widget.thumbColor ?? Theme.of(context).colorScheme.primary).withOpacity(0.12),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(Icons.drag_handle, size: 18, color: widget.thumbColor ?? Theme.of(context).colorScheme.primary),
      ),
    );
  }

  Widget _buildExpanded(BuildContext context, List<String> labels) {
    return LayoutBuilder(builder: (context, constraints) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface.withOpacity(0.95),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.12), blurRadius: 6)],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(labels.length, (i) {
            final isActive = i == _activeIndex;
            return Expanded(
              child: Center(
                child: Text(
                  labels[i],
                  style: widget.textStyle ??
                      TextStyle(
                        fontSize: isActive ? 13 : 11,
                        color: isActive ? (widget.thumbColor ?? Theme.of(context).colorScheme.primary) : Colors.grey.shade700,
                        fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                      ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            );
          }),
        ),
      );
    });
  }
}
