import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:love_loop/constants/enum_constants.dart';
import 'package:love_loop/my_models/user_profile_model.dart';
import 'package:love_loop/view/dashboard/tabs/discover/widgets/swipe_card.dart';

/// Lets buttons (nope / like / super like) drive the same fly-out animation
/// as a finger swipe.
class SwipeCardController {
  _SwipeCardStackState? _state;

  void swipe(SwipeAction action) => _state?._triggerSwipe(action);
}

typedef WillSwipeCallback = bool Function(SwipeAction action);
typedef SwipedCallback = void Function(
    UserProfileModel profile, SwipeAction action);

/// Tinder-style draggable card stack, no third-party package.
class SwipeCardStack extends StatefulWidget {
  const SwipeCardStack({
    super.key,
    required this.profiles,
    required this.controller,
    required this.onWillSwipe,
    required this.onSwiped,
    required this.onOpenProfile,
  });

  final List<UserProfileModel> profiles;
  final SwipeCardController controller;
  final WillSwipeCallback onWillSwipe;
  final SwipedCallback onSwiped;
  final void Function(UserProfileModel profile) onOpenProfile;

  @override
  State<SwipeCardStack> createState() => _SwipeCardStackState();
}

class _SwipeCardStackState extends State<SwipeCardStack>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  Animation<Offset>? _animation;

  Offset _drag = Offset.zero;
  Size _size = Size.zero;
  bool _isAnimating = false;
  SwipeAction? _pendingAction;

  @override
  void initState() {
    super.initState();
    widget.controller._state = this;
    _animController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 320))
      ..addListener(() {
        if (_animation != null) setState(() => _drag = _animation!.value);
      })
      ..addStatusListener(_onAnimationStatus);
  }

  @override
  void didUpdateWidget(covariant SwipeCardStack oldWidget) {
    super.didUpdateWidget(oldWidget);
    widget.controller._state = this;
  }

  @override
  void dispose() {
    widget.controller._state = null;
    _animController.dispose();
    super.dispose();
  }

  void _onAnimationStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    final action = _pendingAction;
    _pendingAction = null;
    _isAnimating = false;
    if (action != null && widget.profiles.isNotEmpty) {
      final profile = widget.profiles.first;
      setState(() => _drag = Offset.zero);
      widget.onSwiped(profile, action);
    } else {
      setState(() => _drag = Offset.zero);
    }
  }

  void _animateTo(Offset target, {SwipeAction? action, int ms = 320}) {
    _pendingAction = action;
    _isAnimating = true;
    _animController.duration = Duration(milliseconds: ms);
    _animation = Tween<Offset>(begin: _drag, end: target).animate(
        CurvedAnimation(parent: _animController, curve: Curves.easeOut));
    _animController.forward(from: 0);
  }

  Offset _targetFor(SwipeAction action) {
    final w = _size.width == 0 ? 400.0 : _size.width;
    final h = _size.height == 0 ? 700.0 : _size.height;
    switch (action) {
      case SwipeAction.like:
        return Offset(w * 1.6, _drag.dy + 40);
      case SwipeAction.nope:
        return Offset(-w * 1.6, _drag.dy + 40);
      case SwipeAction.superLike:
        return Offset(_drag.dx, -h * 1.4);
    }
  }

  void _triggerSwipe(SwipeAction action) {
    if (_isAnimating || widget.profiles.isEmpty) return;
    if (!widget.onWillSwipe(action)) return;
    _animateTo(_targetFor(action), action: action, ms: 420);
  }

  void _onPanEnd(DragEndDetails details) {
    if (_isAnimating) return;
    final threshold = _size.width * 0.28;
    final velocity = details.velocity.pixelsPerSecond;
    SwipeAction? action;

    if (_drag.dx > threshold || velocity.dx > 1200) {
      action = SwipeAction.like;
    } else if (_drag.dx < -threshold || velocity.dx < -1200) {
      action = SwipeAction.nope;
    } else if (_drag.dy < -_size.height * 0.22 || velocity.dy < -1200) {
      action = SwipeAction.superLike;
    }

    if (action != null && widget.onWillSwipe(action)) {
      _animateTo(_targetFor(action), action: action);
    } else {
      // spring back
      _animateTo(Offset.zero, ms: 250);
    }
  }

  /// -1..1 progress used for the LIKE / NOPE / SUPER stamps
  double get _likeProgress => _size.width == 0
      ? 0.0
      : (_drag.dx / (_size.width * 0.28)).clamp(-1.0, 1.0).toDouble();

  double get _superProgress => _size.height == 0
      ? 0.0
      : (-_drag.dy / (_size.height * 0.22)).clamp(0.0, 1.0).toDouble();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      _size = Size(constraints.maxWidth, constraints.maxHeight);
      final visible = widget.profiles.take(3).toList();
      final dragAmount =
          (_drag.distance / (_size.width * 0.5)).clamp(0.0, 1.0).toDouble();

      return Stack(
        clipBehavior: Clip.none,
        children: [
          for (int i = visible.length - 1; i >= 0; i--)
            if (i == 0)
              _buildTopCard(visible[0])
            else
              // cards underneath grow as the top card moves away
              Positioned.fill(
                child: Transform.scale(
                  scale: i == 1 ? 0.94 + 0.06 * dragAmount : 0.94,
                  child: IgnorePointer(
                    child: SwipeCard(
                      key: ValueKey('card_${visible[i].id}'),
                      profile: visible[i],
                    ),
                  ),
                ),
              ),
        ],
      );
    });
  }

  Widget _buildTopCard(UserProfileModel profile) {
    final angle =
        _size.width == 0 ? 0.0 : (_drag.dx / _size.width) * (math.pi / 10);
    return Positioned.fill(
      child: GestureDetector(
        onPanUpdate: (d) {
          if (_isAnimating) return;
          setState(() => _drag += d.delta);
        },
        onPanEnd: _onPanEnd,
        child: Transform.translate(
          offset: _drag,
          child: Transform.rotate(
            angle: angle,
            child: SwipeCard(
              key: ValueKey('card_${profile.id}'),
              profile: profile,
              likeProgress: _likeProgress,
              superProgress: _superProgress,
              onInfoTap: () => widget.onOpenProfile(profile),
            ),
          ),
        ),
      ),
    );
  }
}
