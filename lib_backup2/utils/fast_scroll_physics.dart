import 'package:flutter/widgets.dart';

class FastScrollPhysics extends ClampingScrollPhysics {
  final double speedMultiplier;

  const FastScrollPhysics({ScrollPhysics? parent, this.speedMultiplier = 2.5}) : super(parent: parent);

  @override
  FastScrollPhysics applyTo(ScrollPhysics? ancestor) {
    return FastScrollPhysics(parent: buildParent(ancestor), speedMultiplier: speedMultiplier);
  }

  @override
  double applyPhysicsToUserOffset(ScrollMetrics position, double offset) {
    final modified = offset * speedMultiplier;
    return super.applyPhysicsToUserOffset(position, modified);
  }
}
