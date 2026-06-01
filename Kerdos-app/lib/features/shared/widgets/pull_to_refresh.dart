import 'package:flutter/material.dart';
import 'package:kerdos/app/theme/app_colors.dart';
import 'package:kerdos/app/theme/app_typography.dart';

const double _kIndicatorHeight = 64;

class PullToRefreshWidget extends StatefulWidget {
  final Widget child;
  final Future<void> Function()? onRefresh;
  final Color backgroundColor;
  final Color foregroundColor;
  final Color borderColor;

  const PullToRefreshWidget({
    super.key,
    required this.child,
    this.onRefresh,
    this.backgroundColor = AppColors.white,
    this.foregroundColor = AppColors.neutral600,
    this.borderColor = AppColors.neutral200,
  });

  @override
  State<PullToRefreshWidget> createState() => _PullToRefreshWidgetState();
}

class _PullToRefreshWidgetState extends State<PullToRefreshWidget> {
  static const double _deadZone = 4;
  static const double _readyThreshold = _kIndicatorHeight * 0.9;

  double _pullDistance = 0;
  double _lastDragOverscroll = 0;
  bool _isRefreshing = false;

  double get _indicatorTop =>
      _pullDistance.clamp(0, _kIndicatorHeight) - _kIndicatorHeight;

  @override
  Widget build(BuildContext context) {
    if (widget.onRefresh == null) return widget.child;

    return Stack(
      clipBehavior: Clip.antiAlias,
      children: [
        NotificationListener<ScrollUpdateNotification>(
          onNotification: _onScrollUpdate,
          child: NotificationListener<ScrollEndNotification>(
            onNotification: _onScrollEnd,
            child: ScrollConfiguration(
              behavior: const _PullToRefreshBehavior(),
              child: widget.child,
            ),
          ),
        ),
        Positioned(
          top: _indicatorTop,
          left: 0,
          right: 0,
          child: Container(
            height: _kIndicatorHeight,
            decoration: BoxDecoration(
              color: widget.backgroundColor,
              border: Border(bottom: BorderSide(color: widget.borderColor)),
            ),
            child: Center(child: _buildContent()),
          ),
        ),
      ],
    );
  }

  bool _onScrollUpdate(ScrollUpdateNotification notification) {
    if (_isRefreshing) return false;

    final overscroll = (notification.metrics.minScrollExtent -
            notification.metrics.pixels)
        .clamp(0.0, double.infinity);

    if (notification.dragDetails != null) {
      if (overscroll > _deadZone) {
        _pullDistance = overscroll.clamp(0, _kIndicatorHeight);
        _lastDragOverscroll = _pullDistance;
      } else {
        _pullDistance = 0;
        _lastDragOverscroll = 0;
      }
    } else {
      if (overscroll > _deadZone) {
        _pullDistance = overscroll.clamp(0, _kIndicatorHeight);
      } else {
        _pullDistance = 0;
      }
    }
    setState(() {});
    return false;
  }

  bool _onScrollEnd(ScrollEndNotification notification) {
    if (_isRefreshing || widget.onRefresh == null) return false;

    debugPrint(
      '[PullToRefresh] onScrollEnd: '
      'lastDragOverscroll=$_lastDragOverscroll, '
      'threshold=$_readyThreshold',
    );

    if (_lastDragOverscroll >= _readyThreshold) {
      _startRefresh();
    }
    return false;
  }

  Future<void> _startRefresh() async {
    if (widget.onRefresh == null) return;
    debugPrint('[PullToRefresh] startRefresh: refreshing...');
    setState(() {
      _isRefreshing = true;
      _pullDistance = _kIndicatorHeight;
      _lastDragOverscroll = 0;
    });
    await widget.onRefresh!();
    if (mounted) {
      debugPrint('[PullToRefresh] startRefresh: done');
      setState(() {
        _isRefreshing = false;
        _pullDistance = 0;
      });
    }
  }

  Widget _buildContent() {
    if (_isRefreshing) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Actualizando...',
            style: AppTypography.textTheme.labelMedium?.copyWith(
              color: widget.foregroundColor,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          SizedBox(
            width: 24,
            height: 1.5,
            child: LinearProgressIndicator(
              backgroundColor: widget.foregroundColor.withValues(alpha: 0.2),
              valueColor: AlwaysStoppedAnimation(widget.foregroundColor),
            ),
          ),
        ],
      );
    }

    if (_pullDistance >= _readyThreshold) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.arrow_upward_rounded,
            size: 18,
            color: widget.foregroundColor,
          ),
          const SizedBox(width: 8),
          Text(
            'Suelta para actualizar',
            style: AppTypography.textTheme.bodyMedium?.copyWith(
              color: widget.foregroundColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      );
    }

    final progress = (_pullDistance / _kIndicatorHeight).clamp(0.0, 1.0);

    return Opacity(
      opacity: progress,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.arrow_downward_rounded,
            size: 18,
            color: widget.foregroundColor,
          ),
          const SizedBox(width: 8),
          Text(
            'Desliza para actualizar',
            style: AppTypography.textTheme.bodyMedium?.copyWith(
              color: widget.foregroundColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _PullToRefreshPhysics extends ScrollPhysics {
  const _PullToRefreshPhysics({super.parent});

  @override
  _PullToRefreshPhysics applyTo(ScrollPhysics? ancestor) {
    return _PullToRefreshPhysics(parent: buildParent(ancestor));
  }

  @override
  double applyBoundaryConditions(ScrollMetrics position, double value) {
    if (value < position.minScrollExtent) {
      final overscroll = position.minScrollExtent - value;
      if (overscroll > _kIndicatorHeight) {
        return position.minScrollExtent - _kIndicatorHeight;
      }
    }
    return super.applyBoundaryConditions(position, value);
  }
}

class _PullToRefreshBehavior extends ScrollBehavior {
  const _PullToRefreshBehavior();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    return const _PullToRefreshPhysics().applyTo(BouncingScrollPhysics());
  }
}
