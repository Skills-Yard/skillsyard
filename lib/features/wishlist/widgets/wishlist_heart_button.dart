import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/responsive.dart';
import '../provider/wishlist_provider.dart';

/// A small circular heart toggle for a course card — filled red when
/// wishlisted. Applies an optimistic update immediately (the round trip to
/// the backend is otherwise noticeable), reverting on failure.
class WishlistHeartButton extends ConsumerStatefulWidget {
  const WishlistHeartButton({super.key, required this.courseId, this.builder});

  final String courseId;

  /// Draws the button in another style; a small heart when null.
  final Widget Function(BuildContext context, bool wishlisted)? builder;

  @override
  ConsumerState<WishlistHeartButton> createState() => _WishlistHeartButtonState();
}

class _WishlistHeartButtonState extends ConsumerState<WishlistHeartButton> {
  bool? _optimistic;
  bool _busy = false;

  Future<void> _toggle(bool currentlyWishlisted) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _optimistic = !currentlyWishlisted;
    });

    final api = ref.read(wishlistApiProvider);
    try {
      if (currentlyWishlisted) {
        await api.removeFromWishlist(widget.courseId);
      } else {
        await api.addToWishlist(widget.courseId);
      }
      ref.invalidate(wishlistIdsProvider);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _optimistic = null);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } catch (_) {
      if (!mounted) return;
      setState(() => _optimistic = null);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Couldn't update your wishlist. Please try again.")),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final wishlistIds = ref.watch(wishlistIdsProvider);
    final serverState = wishlistIds.maybeWhen(
      data: (ids) => ids.contains(widget.courseId),
      orElse: () => false,
    );
    final wishlisted = _optimistic ?? serverState;

    return Semantics(
      button: true,
      toggled: wishlisted,
      label: 'Save course',
      child: GestureDetector(
        onTap: () => _toggle(wishlisted),
        child:
            widget.builder?.call(context, wishlisted) ??
            Padding(
              padding: EdgeInsets.all(context.scale(6)),
              child: Icon(
                wishlisted ? Icons.favorite : Icons.favorite_border,
                size: context.scale(18),
                color: wishlisted ? AppColors.error : AppColors.white,
              ),
            ),
      ),
    );
  }
}
