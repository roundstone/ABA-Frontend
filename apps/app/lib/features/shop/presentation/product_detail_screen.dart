import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/router/safe_navigation.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_widgets.dart';
import '../application/shop_providers.dart';
import '../domain/shop_entities.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/presentation/widgets/login_required_modal.dart';
import '../../merchants/application/merchant_providers.dart';
import '../../merchants/domain/merchant_entities.dart';
import '../../wishlist/application/wishlist_providers.dart';
import '../../wishlist/presentation/widgets/wishlist_button.dart';
import 'widgets/about_seller_tab.dart';
import 'widgets/product_image_gallery_viewer.dart';

class ProductDetailScreen extends ConsumerStatefulWidget {
  const ProductDetailScreen({
    super.key,
    required this.productId,
    required String id,
  });
  final String productId;

  @override
  ConsumerState<ProductDetailScreen> createState() =>
      _ProductDetailScreenState();
}

class _ProductDetailScreenState extends ConsumerState<ProductDetailScreen> {
  int _selectedImageIndex = 0;
  String? _selectedColor;
  String? _selectedSize;
  int? _selectedVariantId;
  int _quantity = 1;

  final GlobalKey<_ProductInfoTabsState> _infoTabsKey = GlobalKey();
  final GlobalKey _aboutSellerKey = GlobalKey();
  final GlobalKey _reviewsKey = GlobalKey();

  void _scrollToInfoTab(_InfoTab tab) {
    _infoTabsKey.currentState?.setTab(tab);
    if (_infoTabsKey.currentContext != null) {
      Scrollable.ensureVisible(
        _infoTabsKey.currentContext!,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    }
  }

  void _scrollToAboutSeller() {
    if (_aboutSellerKey.currentContext != null) {
      Scrollable.ensureVisible(
        _aboutSellerKey.currentContext!,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    }
  }

  void _scrollToReviews() {
    final ctx = _reviewsKey.currentContext ?? _aboutSellerKey.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final productAsync = ref.watch(productDetailProvider(widget.productId));

    return productAsync.when(
      loading: () =>
          const Scaffold(body: LoadingState(message: 'Loading product…')),
      error: (e, _) => Scaffold(
        appBar: AppBar(),
        body: ErrorState(
          message: e.toString(),
          onRetry: () => ref.refresh(productDetailProvider(widget.productId)),
        ),
      ),
      data: (product) {
        if (product == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const ErrorState(message: 'Product not found.'),
          );
        }
        return _ProductDetailBody(
          product: product,
          selectedImageIndex: _selectedImageIndex,
          onImageSelect: (i) => setState(() => _selectedImageIndex = i),
          selectedColor: _selectedColor,
          onColorSelect: (c) => setState(() {
            _selectedColor = c;
            _selectedVariantId = null;
          }),
          selectedSize: _selectedSize,
          onSizeSelect: (s) => setState(() {
            _selectedSize = s;
            _selectedVariantId = null;
          }),
          selectedVariantId: _selectedVariantId,
          onVariantSelect: (id) => setState(() => _selectedVariantId = id),
          quantity: product.stock > 0 ? _quantity.clamp(1, product.stock) : 1,
          onQuantityChange: (q) => setState(() {
            _quantity = product.stock > 0 ? q.clamp(1, product.stock) : 1;
          }),
          infoTabsKey: _infoTabsKey,
          aboutSellerKey: _aboutSellerKey,
          reviewsKey: _reviewsKey,
          onScrollToDelivery: () => _scrollToInfoTab(_InfoTab.delivery),
          onScrollToAboutSeller: _scrollToAboutSeller,
          onScrollToReviews: _scrollToReviews,
        );
      },
    );
  }
}

/// Summons the platform's share sheet to share the product's storefront link.
void _shareProduct(BuildContext context, Product product) {
  final url = product.shareUrl;

  Rect? originRect;
  final renderBox = context.findRenderObject();
  if (renderBox is RenderBox && renderBox.hasSize) {
    originRect = renderBox.localToGlobal(Offset.zero) & renderBox.size;
  }

  try {
    SharePlus.instance.share(
      ShareParams(
        uri: Uri.parse(url),
        subject: product.name,
        title: product.name,
        sharePositionOrigin: originRect,
      ),
    );
  } catch (_) {
    SharePlus.instance.share(
      ShareParams(
        text: url,
        subject: product.name,
        title: product.name,
        sharePositionOrigin: originRect,
      ),
    );
  }
}

// ─── Detail body ──────────────────────────────────────────────────────────

class _ProductDetailBody extends ConsumerWidget {
  const _ProductDetailBody({
    required this.product,
    required this.selectedImageIndex,
    required this.onImageSelect,
    required this.selectedColor,
    required this.onColorSelect,
    required this.selectedSize,
    required this.onSizeSelect,
    required this.selectedVariantId,
    required this.onVariantSelect,
    required this.quantity,
    required this.onQuantityChange,
    required this.infoTabsKey,
    required this.aboutSellerKey,
    required this.reviewsKey,
    required this.onScrollToDelivery,
    required this.onScrollToAboutSeller,
    required this.onScrollToReviews,
  });

  final Product product;
  final int selectedImageIndex;
  final ValueChanged<int> onImageSelect;
  final String? selectedColor;
  final ValueChanged<String?> onColorSelect;
  final String? selectedSize;
  final ValueChanged<String?> onSizeSelect;
  final int? selectedVariantId;
  final ValueChanged<int?> onVariantSelect;
  final int quantity;
  final ValueChanged<int> onQuantityChange;
  final GlobalKey<_ProductInfoTabsState> infoTabsKey;
  final GlobalKey aboutSellerKey;
  final GlobalKey reviewsKey;
  final VoidCallback onScrollToDelivery;
  final VoidCallback onScrollToAboutSeller;
  final VoidCallback onScrollToReviews;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cartNotifier = ref.read(cartProvider.notifier);
    final cart = ref.watch(cartProvider).valueOrNull ?? const Cart();
    final inCart = cart.containsProduct(product);
    final isWishlisted = ref.watch(isProductInWishlistProvider(product.id));
    final merchantId = (product.merchantId ?? product.vendorId)?.toString();
    final merchantAsync = (merchantId != null && merchantId.isNotEmpty)
        ? ref.watch(merchantDetailProvider(merchantId))
        : null;
    final merchant = merchantAsync?.valueOrNull;
    final sellerName =
        (merchant?.name.isNotEmpty == true) ? merchant!.name : product.brand;
    final sellerSubtitle = _buildSellerSubtitle(merchant, merchantAsync);
    final pid = int.tryParse(product.id) ??
        int.tryParse(product.id.replaceAll(RegExp(r'[^0-9]'), ''));
    final reviewsState = ref.watch(paginatedReviewsNotifierProvider(pid));
    final effectiveReviewCount = reviewsState.totalCount > 0
        ? reviewsState.totalCount
        : product.reviewCount;
    final effectiveRating = product.rating > 0
        ? product.rating
        : (reviewsState.items.isNotEmpty
            ? reviewsState.items.fold<double>(0, (s, r) => s + r.rating) /
                reviewsState.items.length
            : 0.0);
    final selectedVariant = _resolveSelectedVariant(
      product,
      selectedColor,
      selectedSize,
      selectedVariantId,
    );
    final basePrice =
        (selectedVariant != null && selectedVariant.price > 0)
            ? selectedVariant.price
            : product.price;
    final effectivePrice = product.hasDiscount
        ? basePrice * (1 - product.discount! / 100)
        : basePrice;
    final effectiveQty =
        product.stock > 0 ? quantity.clamp(1, product.stock) : 1;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: CustomScrollView(
        slivers: [
          // Image gallery app bar
          _ImageSliverAppBar(
            product: product,
            selectedIndex: selectedImageIndex,
            onImageSelect: onImageSelect,
          ),

          // Content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.xl + AppSpacing.xxxl, // nav bar clearance
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Title & Share
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          product.name,
                          style: AppTypography.h4.copyWith(
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      IconButton(
                        tooltip: 'Share',
                        onPressed: () => _shareProduct(context, product),
                        icon: HugeIcon(
                          icon: HugeIcons.strokeRoundedShare01,
                          size: 24,
                          color: cs.onSurface,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),

                  // 2. Reviews & Rating Summary
                  GestureDetector(
                    onTap: onScrollToReviews,
                    behavior: HitTestBehavior.opaque,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          effectiveRating > 0
                              ? Icons.star_rounded
                              : Icons.star_border_rounded,
                          size: 18,
                          color: effectiveRating > 0
                              ? Colors.amber
                              : cs.onSurfaceVariant.withAlpha(100),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          effectiveRating > 0
                              ? effectiveRating.toStringAsFixed(1)
                              : '0.0',
                          style: AppTypography.bodySmall.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Text(
                          '•',
                          style: AppTypography.bodySmall.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Text(
                          '$effectiveReviewCount ${effectiveReviewCount == 1 ? 'Review' : 'Reviews'}',
                          style: AppTypography.bodySmall.copyWith(
                            color: isDark ? AppColors.secondary : cs.primary,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  const Divider(),
                  const SizedBox(height: AppSpacing.md),

                  // 3. Seller Info Mini Row
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: cs.surfaceContainerHighest,
                        child: HugeIcon(
                          icon: HugeIcons.strokeRoundedStore01,
                          size: 20,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              sellerName,
                              style: AppTypography.bodyMedium.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    sellerSubtitle,
                                    style: AppTypography.label.copyWith(
                                      color: cs.onSurfaceVariant,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '•',
                                  style: AppTypography.label.copyWith(
                                    color: cs.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                GestureDetector(
                                  onTap: onScrollToAboutSeller,
                                  child: Text(
                                    'Seller details',
                                    style: AppTypography.label.copyWith(
                                      color: isDark
                                          ? AppColors.secondary
                                          : cs.primary,
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      OutlinedButton(
                        onPressed: () =>
                            _messageSeller(context, ref, product, merchantId),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 32),
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                        ),
                        child: const Text(
                          'Message',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  const Divider(),
                  const SizedBox(height: AppSpacing.md),

                  // 4. Price
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        formatNaira(effectivePrice),
                        style: AppTypography.h3.copyWith(
                          fontWeight: FontWeight.w800,
                          color: isDark ? AppColors.secondary : cs.primary,
                        ),
                      ),
                      if (product.hasDiscount) ...[
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          formatNaira(basePrice),
                          style: AppTypography.bodyLarge.copyWith(
                            decoration: TextDecoration.lineThrough,
                            color: AppColors.grey,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.xs + 2,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.error.withAlpha(20),
                            borderRadius: AppSpacing.borderRadiusXS,
                          ),
                          child: Text(
                            '-${product.discount!.toInt()}%',
                            style: AppTypography.label.copyWith(
                              color: AppColors.error,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Prices include VAT.',
                    style: AppTypography.label.copyWith(
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Condition
                  Row(
                    children: [
                      SizedBox(
                        width: 80,
                        child: Text(
                          'Condition:',
                          style: AppTypography.bodySmall.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ),
                      Text(
                        'New ',
                        style: AppTypography.bodySmall.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        '"Brand new, sealed"',
                        style: AppTypography.bodySmall.copyWith(
                          color: cs.onSurfaceVariant,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  const Divider(),
                  const SizedBox(height: AppSpacing.md),

                  // Color & Size (Product Options)
                  if (product.colors != null && product.colors!.isNotEmpty) ...[
                    _SelectorRow(
                      title: 'Color',
                      selected: selectedColor,
                      options: product.colors!,
                      onSelect: onColorSelect,
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],

                  if (product.sizes != null && product.sizes!.isNotEmpty) ...[
                    _SelectorRow(
                      title: 'Size',
                      selected: selectedSize,
                      options: product.sizes!,
                      onSelect: onSizeSelect,
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],

                  if (product.variants.length > 1 &&
                      (product.colors == null || product.colors!.isEmpty) &&
                      (product.sizes == null || product.sizes!.isEmpty)) ...[
                    _SelectorRow(
                      title: 'Variant',
                      selected: selectedVariant?.name.isNotEmpty == true
                          ? selectedVariant!.name
                          : selectedVariant?.sku,
                      options: product.variants
                          .map((v) => v.name.isNotEmpty ? v.name : v.sku)
                          .where((s) => s.isNotEmpty)
                          .toList(),
                      onSelect: (label) {
                        if (label == null) {
                          onVariantSelect(null);
                          return;
                        }
                        final match = product.variants.firstWhere(
                          (v) => (v.name.isNotEmpty ? v.name : v.sku) == label,
                          orElse: () => product.variants.first,
                        );
                        onVariantSelect(match.id);
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],

                  // Quantity & Stock
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 80,
                        child: Text(
                          'Quantity:',
                          style: AppTypography.bodySmall.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ),
                      _QuantitySelector(
                        quantity: effectiveQty,
                        maxQuantity: product.stock,
                        onChanged: onQuantityChange,
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Text(
                          product.inStock
                              ? '${product.stock} available'
                              : 'Out of Stock',
                          style: AppTypography.bodySmall.copyWith(
                            color: product.inStock
                                ? const Color(0xFF10B981)
                                : AppColors.error,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xl),

                  // Actions
                  AppButton.primary(
                    label: 'Buy It Now',
                    onPressed: product.inStock
                        ? () async {
                            if (!ref.read(isAuthenticatedProvider)) {
                              await showCheckoutLoginModal(
                                context,
                                redirectPath: '/product/${product.id}',
                              );
                              return;
                            }
                            final directItem = CartItem(
                              product: product,
                              quantity: effectiveQty,
                              selectedColor:
                                  selectedColor ?? selectedVariant?.color,
                              selectedSize:
                                  selectedSize ?? selectedVariant?.size,
                              productVariantId: selectedVariant?.id,
                              variant: selectedVariant,
                              unitPrice: effectivePrice,
                            );
                            final directCart = Cart(items: [directItem]);
                            context.push('/checkout', extra: directCart);
                          }
                        : null,
                    backgroundColor: isDark ? AppColors.secondary : cs.primary,
                    foregroundColor: isDark ? cs.onPrimary : Colors.white,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AppButton.outlined(
                    label: isWishlisted
                        ? 'Saved in Watchlist'
                        : 'Add to Watchlist',
                    icon: HugeIcon(
                      icon: HugeIcons.strokeRoundedFavourite,
                      size: 20,
                      color: isWishlisted
                          ? AppColors.error
                          : (isDark ? AppColors.secondary : cs.primary),
                    ),
                    onPressed: () async {
                      try {
                        final nowAdded = await ref
                            .read(wishlistNotifierProvider.notifier)
                            .toggleWishlist(product);
                        if (context.mounted) {
                          AppSnackbar.show(
                            context,
                            message: nowAdded
                                ? '${product.name} saved to watchlist'
                                : '${product.name} removed from watchlist',
                            type: nowAdded
                                ? AppSnackbarType.success
                                : AppSnackbarType.info,
                          );
                        }
                      } catch (_) {
                        if (context.mounted) {
                          AppSnackbar.error(
                            context,
                            'Failed to update watchlist. Please try again.',
                          );
                        }
                      }
                    },
                    foregroundColor: isDark ? AppColors.secondary : cs.primary,
                    backgroundColor:
                        (isDark ? AppColors.secondary : cs.primary)
                            .withAlpha(10),
                    borderSide: BorderSide(
                      color: (isDark ? AppColors.secondary : cs.primary)
                          .withAlpha(50),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),

                  // Highlights
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: cs.surfaceContainerHighest.withAlpha(100),
                      borderRadius: AppSpacing.borderRadiusLG,
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            HugeIcon(
                              icon: HugeIcons.strokeRoundedTruckReturn,
                              size: 18,
                              color: cs.onSurface,
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: RichText(
                                text: TextSpan(
                                  style: AppTypography.bodySmall.copyWith(
                                    color: cs.onSurface,
                                  ),
                                  children: const [
                                    TextSpan(
                                      text: 'Breathe easy. ',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    TextSpan(text: 'Returns accepted.'),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const HugeIcon(
                              icon: HugeIcons.strokeRoundedFire,
                              size: 18,
                              color: AppColors.error,
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: RichText(
                                text: TextSpan(
                                  style: AppTypography.bodySmall.copyWith(
                                    color: cs.onSurface,
                                  ),
                                  children: const [
                                    TextSpan(
                                      text: 'People want this. ',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    TextSpan(
                                      text:
                                          'Over 20 people have this in their cart.',
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  const Divider(),
                  const SizedBox(height: AppSpacing.lg),

                  // Shipping & Returns
                  Text(
                    'Shipping, returns, and payments',
                    style: AppTypography.h6.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 80,
                        child: Text(
                          'Shipping:',
                          style: AppTypography.bodySmall.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              children: [
                                Text(
                                  'Delivery calculated at checkout. ',
                                  style: AppTypography.bodySmall.copyWith(
                                    color: cs.onSurface,
                                  ),
                                ),
                                GestureDetector(
                                  onTap: onScrollToDelivery,
                                  child: Text(
                                    'See details',
                                    style: TextStyle(
                                      color: isDark
                                          ? AppColors.secondary
                                          : cs.primary,
                                      decoration: TextDecoration.underline,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Located in: Lagos, Nigeria',
                              style: AppTypography.label.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 80,
                        child: Text(
                          'Delivery:',
                          style: AppTypography.bodySmall.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          'Estimated between 2-5 working days.',
                          style: AppTypography.bodySmall,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 80,
                        child: Text(
                          'Returns:',
                          style: AppTypography.bodySmall.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Wrap(
                          children: [
                            Text(
                              '14 days returns. Buyer pays for return shipping. ',
                              style: AppTypography.bodySmall.copyWith(
                                color: cs.onSurface,
                              ),
                            ),
                            GestureDetector(
                              onTap: onScrollToDelivery,
                              child: Text(
                                'See details',
                                style: TextStyle(
                                  color: isDark
                                      ? AppColors.secondary
                                      : cs.primary,
                                  decoration: TextDecoration.underline,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 80,
                        child: Text(
                          'Payments:',
                          style: AppTypography.bodySmall.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Wrap(
                          spacing: AppSpacing.xs,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                border: Border.all(color: AppColors.border),
                                borderRadius: BorderRadius.circular(4),
                                color: Colors.white,
                              ),
                              child: const Text(
                                'Paystack',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF0F172A),
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                border: Border.all(color: AppColors.border),
                                borderRadius: BorderRadius.circular(4),
                                color: Colors.white,
                              ),
                              child: Text(
                                'Cards',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: isDark
                                      ? AppColors.secondary
                                      : cs.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: AppSpacing.xl),
                  const Divider(),
                  const SizedBox(height: AppSpacing.lg),

                  // Guarantees
                  Text(
                    'Shop with confidence',
                    style: AppTypography.h6.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      HugeIcon(
                        icon: HugeIcons.strokeRoundedShield02,
                        size: 24,
                        color: isDark ? AppColors.secondary : cs.primary,
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Naijahands Protection',
                              style: AppTypography.bodySmall.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            RichText(
                              text: TextSpan(
                                style: AppTypography.label.copyWith(
                                  color: cs.onSurfaceVariant,
                                ),
                                children: [
                                  const TextSpan(
                                    text:
                                        'Get the item you ordered or get your money back. ',
                                  ),
                                  TextSpan(
                                    text: 'Learn more',
                                    style: TextStyle(
                                      color: isDark
                                          ? AppColors.secondary
                                          : cs.primary,
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      HugeIcon(
                        icon: HugeIcons.strokeRoundedTruckDelivery,
                        size: 24,
                        color: cs.onSurface,
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Trusted Logistics',
                              style: AppTypography.bodySmall.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Fast shipping and tracking provided for all orders.',
                              style: AppTypography.label.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: AppSpacing.xl),
                  const Divider(),
                  const SizedBox(height: AppSpacing.lg),

                  // Description Tabs
                  _ProductInfoTabs(key: infoTabsKey, product: product),
                  const SizedBox(height: AppSpacing.md),

                  // Tags
                  if (product.tags != null && product.tags!.isNotEmpty) ...[
                    Wrap(
                      spacing: AppSpacing.xs,
                      children: product.tags!
                          .map(
                            (t) => Chip(
                              label: Text('#$t', style: AppTypography.label),
                              padding: EdgeInsets.zero,
                              visualDensity: VisualDensity.compact,
                              backgroundColor: cs.surfaceContainerHighest
                                  .withAlpha(100),
                              side: const BorderSide(color: AppColors.border),
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],

                  // Related Items
                  const SizedBox(height: AppSpacing.xl),
                  const Divider(),
                  const SizedBox(height: AppSpacing.xl),
                  Text(
                    'Related items',
                    style: AppTypography.h6.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _RelatedProductsRail(
                    currentProductId: product.id,
                    category: product.category,
                  ),

                  // About Seller
                  const SizedBox(height: AppSpacing.xl),
                  const Divider(),
                  const SizedBox(height: AppSpacing.xl),
                  Text(
                    'About the Seller',
                    style: AppTypography.h6.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AboutSellerTab(
                    key: aboutSellerKey,
                    reviewsKey: reviewsKey,
                    merchantName: sellerName,
                    merchantId: merchantId,
                    merchant: merchant,
                    productId: product.id,
                    onMessageSeller: () =>
                        _messageSeller(context, ref, product, merchantId),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),

      // Bottom CTA bar
      bottomNavigationBar: _DetailBottomBar(
        product: product,
        inCart: inCart,
        quantity: effectiveQty,
        selectedColor: selectedColor ?? selectedVariant?.color,
        selectedSize: selectedSize ?? selectedVariant?.size,
        onAddToCart: () async {
          final ok = await cartNotifier.addToCart(
            product,
            quantity: effectiveQty,
            color: selectedColor ?? selectedVariant?.color,
            size: selectedSize ?? selectedVariant?.size,
            variantId: selectedVariant?.id,
            variant: selectedVariant,
            unitPrice: effectivePrice,
          );
          if (!context.mounted) return;
          if (ok) {
            final avail = await cartNotifier.checkAvailability();
            if (!context.mounted) return;
            final vId = selectedVariant?.id;
            final isVariantUnavailable = !avail.isAvailable &&
                (vId == null || avail.unavailableVariantIds.contains(vId));
            if (isVariantUnavailable) {
              AppSnackbar.warning(
                context,
                avail.message ?? 'Limited stock available for this item.',
                actionLabel: 'View Cart',
                onAction: () => context.push('/cart'),
              );
            } else {
              AppSnackbar.success(
                context,
                'Added to cart!',
                actionLabel: 'View Cart',
                onAction: () => context.push('/cart'),
              );
            }
          } else {
            AppSnackbar.error(
              context,
              cartNotifier.lastErrorMessage ?? 'Could not add item to cart.',
            );
          }
        },
      ),
    );
  }

  Future<void> _messageSeller(
    BuildContext context,
    WidgetRef ref,
    Product product,
    String? merchantId,
  ) async {
    var phone = '';
    var sellerName = product.brand;
    if (merchantId != null && merchantId.isNotEmpty) {
      try {
        final cached = ref.read(merchantDetailProvider(merchantId)).valueOrNull;
        final merchant =
            cached ?? await ref.read(merchantDetailProvider(merchantId).future);
        if (merchant != null) {
          phone = merchant.phone;
          if (merchant.name.isNotEmpty) sellerName = merchant.name;
        }
      } catch (_) {}
    }
    if (!context.mounted) return;
    await launchWhatsAppChat(
      context,
      phoneNumber: phone,
      sellerName: sellerName,
    );
  }
}

ProductVariant? _resolveSelectedVariant(
  Product product,
  String? selectedColor,
  String? selectedSize,
  int? selectedVariantId,
) {
  if (product.variants.isEmpty) return null;
  if (selectedVariantId != null) {
    for (final v in product.variants) {
      if (v.id == selectedVariantId) return v;
    }
  }
  if (selectedColor != null || selectedSize != null) {
    for (final v in product.variants) {
      final matchesColor = selectedColor == null ||
          v.color?.toLowerCase() == selectedColor.toLowerCase();
      final matchesSize = selectedSize == null ||
          v.size?.toLowerCase() == selectedSize.toLowerCase();
      if (matchesColor && matchesSize) return v;
    }
  }
  return product.variants.first;
}

String _buildSellerSubtitle(
  Merchant? merchant,
  AsyncValue<Merchant?>? merchantAsync,
) {
  if (merchant != null) {
    if (merchant.reviewCount > 0) {
      return '${merchant.rating.toStringAsFixed(1)} ★ (${merchant.reviewCount})';
    }
    if (merchant.city.isNotEmpty) {
      return merchant.state.isNotEmpty
          ? '${merchant.city}, ${merchant.state}'
          : merchant.city;
    }
    return merchant.isVerified ? 'Verified seller' : 'Marketplace seller';
  }
  if (merchantAsync?.isLoading == true) return 'Loading seller...';
  return 'Marketplace seller';
}

// ─── Image gallery sliver app bar ─────────────────────────────────────────

class _ImageSliverAppBar extends StatefulWidget {
  const _ImageSliverAppBar({
    required this.product,
    required this.selectedIndex,
    required this.onImageSelect,
  });
  final Product product;
  final int selectedIndex;
  final ValueChanged<int> onImageSelect;

  @override
  State<_ImageSliverAppBar> createState() => _ImageSliverAppBarState();
}

class _ImageSliverAppBarState extends State<_ImageSliverAppBar> {
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: widget.selectedIndex);
  }

  @override
  void didUpdateWidget(covariant _ImageSliverAppBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedIndex != widget.selectedIndex &&
        _pageController.hasClients &&
        _pageController.page?.round() != widget.selectedIndex) {
      _pageController.animateToPage(
        widget.selectedIndex,
        duration: AppSpacing.animationFast,
        curve: Curves.easeOut,
      );
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _openFullView() async {
    final images = widget.product.images;
    if (images.isEmpty) return;
    final returnedIndex = await ProductImageGalleryViewer.show(
      context,
      images: images,
      initialIndex: widget.selectedIndex,
      title: widget.product.name,
    );
    if (returnedIndex != null && returnedIndex != widget.selectedIndex) {
      widget.onImageSelect(returnedIndex);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final product = widget.product;
    final images = product.images;
    final selectedIndex = widget.selectedIndex;

    return SliverAppBar(
      expandedHeight: 360,
      pinned: true,
      backgroundColor: cs.surface,
      leading: GestureDetector(
        onTap: () => context.popOrGo('/shop'),
        child: Container(
          margin: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            color: Colors.white.withAlpha(220),
            shape: BoxShape.circle,
          ),
          child: const Center(
            child: HugeIcon(
              icon: HugeIcons.strokeRoundedArrowLeft01,
              size: AppSpacing.iconSizeSM,
              color: AppColors.onBackground,
            ),
          ),
        ),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: AppSpacing.xs),
          child: WishlistButton(product: product),
        ),
        GestureDetector(
          onTap: () => _shareProduct(context, product),
          child: Container(
            margin: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(220),
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Padding(
                padding: EdgeInsets.all(6),
                child: HugeIcon(
                  icon: HugeIcons.strokeRoundedShare01,
                  size: AppSpacing.iconSizeSM,
                  color: AppColors.onBackground,
                ),
              ),
            ),
          ),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            PageView.builder(
              controller: _pageController,
              itemCount: images.isEmpty ? 1 : images.length,
              onPageChanged: widget.onImageSelect,
              itemBuilder: (_, i) => GestureDetector(
                onTap: _openFullView,
                child: AppNetworkImage.product(
                  imageUrl: images.isNotEmpty ? images[i] : null,
                  fit: BoxFit.cover,
                ),
              ),
            ),

            // Full-view / count pill
            if (images.isNotEmpty)
              Positioned(
                bottom: AppSpacing.md,
                right: AppSpacing.md,
                child: GestureDetector(
                  onTap: _openFullView,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withAlpha(150),
                      borderRadius: AppSpacing.avatarRadius,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.fullscreen_rounded,
                          size: 16,
                          color: Colors.white,
                        ),
                        if (images.length > 1) ...[
                          const SizedBox(width: 4),
                          Text(
                            '${selectedIndex + 1}/${images.length}',
                            style: AppTypography.caption.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),

            // Thumbnail dots
            if (images.length > 1)
              Positioned(
                bottom: AppSpacing.md,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    images.length,
                    (i) => GestureDetector(
                      onTap: () => widget.onImageSelect(i),
                      child: AnimatedContainer(
                        duration: AppSpacing.animationFast,
                        margin: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xs / 2,
                        ),
                        width: selectedIndex == i ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: selectedIndex == i
                              ? cs.primary
                              : Colors.white.withAlpha(180),
                          borderRadius: AppSpacing.avatarRadius,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ─── Option selector ──────────────────────────────────────────────────────

class _SelectorRow extends StatelessWidget {
  const _SelectorRow({
    required this.title,
    required this.selected,
    required this.options,
    required this.onSelect,
  });
  final String title;
  final String? selected;
  final List<String> options;
  final ValueChanged<String?> onSelect;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              title,
              style: AppTypography.bodyMedium.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            if (selected != null) ...[
              const SizedBox(width: AppSpacing.xs),
              Text(
                ': $selected',
                style: AppTypography.bodySmall.copyWith(
                  color: isDark ? AppColors.secondary : cs.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: options.map((opt) {
            final isSel = opt == selected;
            return GestureDetector(
              onTap: () => onSelect(isSel ? null : opt),
              child: AnimatedContainer(
                duration: AppSpacing.animationFast,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xs + 2,
                ),
                decoration: BoxDecoration(
                  color: isSel
                      ? (isDark ? AppColors.secondary : cs.primary)
                      : Colors.transparent,
                  borderRadius: AppSpacing.borderRadiusSM,
                  border: Border.all(
                    color: isSel
                        ? (isDark ? AppColors.secondary : cs.primary)
                        : cs.outline.withAlpha(100),
                    width: 1.5,
                  ),
                ),
                child: Text(
                  opt,
                  style: AppTypography.bodySmall.copyWith(
                    color: isSel
                        ? (isDark ? cs.surface : Colors.white)
                        : cs.onSurface,
                    fontWeight: isSel ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

// ─── Quantity selector ────────────────────────────────────────────────────

class _QuantitySelector extends StatelessWidget {
  const _QuantitySelector({
    required this.quantity,
    required this.maxQuantity,
    required this.onChanged,
  });
  final int quantity;
  final int maxQuantity;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final canIncrement = maxQuantity > 0 && quantity < maxQuantity;
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2A2A2A) : cs.surfaceContainerHighest,
        borderRadius: AppSpacing.borderRadiusSM,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _QtyButton(
            icon: HugeIcons.strokeRoundedMinusSign,
            onTap: quantity > 1 ? () => onChanged(quantity - 1) : null,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Text(
              '$quantity',
              style: AppTypography.bodyMedium.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          _QtyButton(
            icon: HugeIcons.strokeRoundedPlusSign,
            onTap: canIncrement ? () => onChanged(quantity + 1) : null,
          ),
        ],
      ),
    );
  }
}

class _QtyButton extends StatelessWidget {
  const _QtyButton({required this.icon, this.onTap});
  final List<List<dynamic>> icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: HugeIcon(
          icon: icon,
          size: AppSpacing.iconSizeSM,
          color: onTap != null
              ? (isDark ? AppColors.secondary : cs.primary)
              : AppColors.grey,
        ),
      ),
    );
  }
}

// ─── Bottom CTA bar ───────────────────────────────────────────────────────

class _DetailBottomBar extends StatelessWidget {
  const _DetailBottomBar({
    required this.product,
    required this.inCart,
    required this.quantity,
    required this.selectedColor,
    required this.selectedSize,
    required this.onAddToCart,
  });

  final Product product;
  final bool inCart;
  final int quantity;
  final String? selectedColor;
  final String? selectedSize;
  final VoidCallback onAddToCart;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.md + MediaQuery.of(context).padding.bottom,
      ),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(isDark ? 60 : 15),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Wishlist button
          WishlistButton(
            product: product,
            size: 20,
            backgroundColor:
                isDark ? const Color(0xFF2A2A2A) : cs.surfaceContainerHighest,
          ),
          const SizedBox(width: AppSpacing.sm),

          // Add to cart / view cart button 
          Expanded(
            child: FilledButton.icon(
              onPressed: product.inStock
                  ? (inCart ? () => context.push('/cart') : onAddToCart)
                  : null,
              icon: HugeIcon(
                icon: inCart
                    ? HugeIcons.strokeRoundedShoppingCart01
                    : HugeIcons.strokeRoundedShoppingBag01,
                size: AppSpacing.iconSizeSM,
                color: Colors.white,
              ),
              label: Text(
                product.inStock
                    ? (inCart ? 'View Cart' : 'Add to Cart')
                    : 'Out of Stock',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Related Products Rail ──────────────────────────────────────────────────

class _RelatedProductsRail extends ConsumerWidget {
  const _RelatedProductsRail({
    required this.currentProductId,
    required this.category,
  });

  final String currentProductId;
  final String category;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catAsync = ref.watch(shopCatalogueProvider);

    return catAsync.maybeWhen(
      data: (catalogue) {
        final related = catalogue.products
            .where((p) => p.category == category && p.id != currentProductId)
            .take(6)
            .toList();

        if (related.isEmpty) {
          return const Text('No related products found.');
        }

        return SizedBox(
          height: 240,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: related.length,
            separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.md),
            itemBuilder: (context, i) {
              final p = related[i];
              return SizedBox(
                width: 140,
                child: GestureDetector(
                  onTap: () {
                    // Navigate to product detail
                    context.push('/product/${p.id}');
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: AppNetworkImage.product(
                          imageUrl: p.imageUrl,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          borderRadius: AppSpacing.borderRadiusMD,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        p.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.label.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        formatNaira(p.discountedPrice),
                        style: AppTypography.label.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
      orElse: () => const SizedBox.shrink(),
    );
  }
}

// ─── Product Info Tabs ──────────────────────────────────────────────────

enum _InfoTab { description, specifications, delivery }

class _ProductInfoTabs extends StatefulWidget {
  const _ProductInfoTabs({super.key, required this.product});
  final Product product;

  @override
  State<_ProductInfoTabs> createState() => _ProductInfoTabsState();
}

class _ProductInfoTabsState extends State<_ProductInfoTabs> {
  _InfoTab _activeTab = _InfoTab.description;

  void setTab(_InfoTab tab) {
    setState(() => _activeTab = tab);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = isDark ? AppColors.secondary : cs.primary;

    return Container(
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: AppSpacing.borderRadiusLG,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Tab Headers
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildTab(
                  icon: HugeIcons.strokeRoundedFile01,
                  label: 'Product Description',
                  tab: _InfoTab.description,
                  color: color,
                ),
                _buildTab(
                  icon: HugeIcons.strokeRoundedListView,
                  label: 'Specifications',
                  tab: _InfoTab.specifications,
                  color: color,
                ),
                _buildTab(
                  icon: HugeIcons.strokeRoundedTruckDelivery,
                  label: 'Delivery & Returns',
                  tab: _InfoTab.delivery,
                  color: color,
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          // Tab Content
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: _buildContent(color),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTab({
    required dynamic icon,
    required String label,
    required _InfoTab tab,
    required Color color,
  }) {
    final isActive = _activeTab == tab;
    final cs = Theme.of(context).colorScheme;

    return InkWell(
      onTap: () => setState(() => _activeTab = tab),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isActive ? color : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Row(
          children: [
            HugeIcon(
              icon: icon,
              size: 16,
              color: isActive ? color : cs.onSurfaceVariant,
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              label,
              style: AppTypography.bodySmall.copyWith(
                fontWeight: FontWeight.w600,
                color: isActive ? color : cs.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(Color color) {
    switch (_activeTab) {
      case _InfoTab.description:
        return _buildDescriptionTab(color);
      case _InfoTab.specifications:
        return _buildSpecificationsTab();
      case _InfoTab.delivery:
        return _buildDeliveryTab(color);
    }
  }

  Widget _buildDescriptionTab(Color color) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      key: const ValueKey('desc'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'About this product',
          style: AppTypography.h6.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          widget.product.description ??
              'No detailed description provided by the seller.',
          style: AppTypography.bodyMedium.copyWith(
            color: widget.product.description != null
                ? cs.onSurface
                : cs.onSurfaceVariant,
            fontStyle: widget.product.description != null
                ? FontStyle.normal
                : FontStyle.italic,
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        // Value Props
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: color.withAlpha(20),
                  border: Border.all(color: color.withAlpha(50)),
                  borderRadius: AppSpacing.borderRadiusSM,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    HugeIcon(
                      icon: HugeIcons.strokeRoundedShieldCheck,
                      size: 20,
                      color: color,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Quality Assured',
                            style: AppTypography.bodySmall.copyWith(
                              fontWeight: FontWeight.w700,
                              color: color,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'This product meets our strict quality standards.',
                            style: AppTypography.label.copyWith(
                              color: color.withAlpha(200),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: cs.surfaceContainerHighest,
                  border: Border.all(color: AppColors.border),
                  borderRadius: AppSpacing.borderRadiusSM,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    HugeIcon(
                      icon: HugeIcons.strokeRoundedTruckDelivery,
                      size: 20,
                      color: cs.onSurface,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Fast Dispatch',
                            style: AppTypography.bodySmall.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Usually ships within 24 hours of payment.',
                            style: AppTypography.label.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSpecificationsTab() {
    final cs = Theme.of(context).colorScheme;
    return Column(
      key: const ValueKey('spec'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Technical Specifications',
          style: AppTypography.h6.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: AppSpacing.md),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.xl),
          decoration: BoxDecoration(
            color: cs.surfaceContainerHighest.withAlpha(100),
            borderRadius: AppSpacing.borderRadiusSM,
            border: Border.all(
              color: AppColors.border,
              style: BorderStyle.solid,
            ),
          ),
          child: Column(
            children: [
              HugeIcon(
                icon: HugeIcons.strokeRoundedListView,
                size: 32,
                color: cs.onSurfaceVariant.withAlpha(100),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'No technical specifications available for this item.',
                style: AppTypography.bodyMedium.copyWith(
                  color: cs.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDeliveryTab(Color color) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      key: const ValueKey('deliv'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Shipping & Returns Information',
          style: AppTypography.h6.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: AppSpacing.xl),

        Row(
          children: [
            HugeIcon(
              icon: HugeIcons.strokeRoundedTruckDelivery,
              size: 20,
              color: color,
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              'Delivery Options',
              style: AppTypography.bodyMedium.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: cs.surfaceContainerHighest.withAlpha(100),
            borderRadius: AppSpacing.borderRadiusSM,
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Standard Delivery',
                          style: AppTypography.bodySmall.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          'Estimated 2-5 working days',
                          style: AppTypography.label.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    'Calculated at checkout',
                    style: AppTypography.bodySmall.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
                child: Divider(height: 1),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Express Delivery',
                          style: AppTypography.bodySmall.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          'Estimated 1-2 working days',
                          style: AppTypography.label.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    'Calculated at checkout',
                    style: AppTypography.bodySmall.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: AppSpacing.xl),

        Row(
          children: [
            HugeIcon(
              icon: HugeIcons.strokeRoundedShieldCheck,
              size: 20,
              color: color,
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              'Return Policy',
              style: AppTypography.bodyMedium.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: cs.surfaceContainerHighest.withAlpha(100),
            borderRadius: AppSpacing.borderRadiusSM,
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RichText(
                text: TextSpan(
                  style: AppTypography.bodySmall.copyWith(
                    color: cs.onSurfaceVariant,
                  ),
                  children: [
                    const TextSpan(
                      text:
                          'We want you to be completely satisfied with your purchase. If you change your mind, you can return the item within ',
                    ),
                    TextSpan(
                      text: '14 days',
                      style: AppTypography.bodySmall.copyWith(
                        fontWeight: FontWeight.w700,
                        color: cs.onSurface,
                      ),
                    ),
                    const TextSpan(text: ' of receiving it.'),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              _buildBullet(
                'Item must be in its original condition and packaging.',
                color,
                cs.onSurfaceVariant,
              ),
              _buildBullet(
                'Buyer is responsible for return shipping costs unless the item is defective.',
                color,
                cs.onSurfaceVariant,
              ),
              _buildBullet(
                'Refunds are processed within 3-5 business days of receiving the return.',
                color,
                cs.onSurfaceVariant,
              ),
              const SizedBox(height: AppSpacing.md),
              InkWell(
                onTap: () {},
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Read full return policy',
                      style: AppTypography.bodySmall.copyWith(
                        color: color,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 4),
                    HugeIcon(
                      icon: HugeIcons.strokeRoundedArrowRight01,
                      size: 14,
                      color: color,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBullet(String text, Color color, Color onSurfaceVariant) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: HugeIcon(
              icon: HugeIcons.strokeRoundedArrowRight01,
              size: 14,
              color: color,
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              text,
              style: AppTypography.bodySmall.copyWith(color: onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}
