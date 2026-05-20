import 'package:flutter/material.dart';

typedef OnSelectLabel = void Function(String label);

class FastScroller extends StatefulWidget {
  final List<String> labels;
  final OnSelectLabel onSelect;
  final double width;
  final TextStyle? textStyle;
  final Color? thumbColor;

  const FastScroller({
    super.key,
    required this.labels,
    required this.onSelect,
    this.width = 36,
    this.textStyle,
    this.thumbColor,
  });

  @override
  State<FastScroller> createState() => _FastScrollerState();
}

class _FastScrollerState extends State<FastScroller> {
  int _activeIndex = -1;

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
    return LayoutBuilder(builder: (context, constraints) {
      return GestureDetector(
        onVerticalDragDown: (details) => _handleDrag(details.localPosition, constraints),
        onVerticalDragUpdate: (details) => _handleDrag(details.localPosition, constraints),
        onTapDown: (details) => _handleDrag(details.localPosition, constraints),
        onTapUp: (_) => setState(() => _activeIndex = -1),
        onVerticalDragEnd: (_) => setState(() => _activeIndex = -1),
        child: Container(
          width: widget.width,
          alignment: Alignment.center,
          color: Colors.transparent,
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
                          fontSize: isActive ? 12 : 10,
                          color: isActive ? (widget.thumbColor ?? Theme.of(context).colorScheme.primary) : Colors.grey.shade600,
                          fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                        ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              );
            }),
          ),
        ),
      );
    });
  }
}
