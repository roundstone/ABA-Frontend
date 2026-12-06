import 'package:app/core/router/router_redirect.dart';
import 'package:app/features/auth/domain/customer_registration_validator.dart';
import 'package:app/features/shop/data/shop_remote_helpers.dart';
import 'package:app/features/shop/domain/shop_entities.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CustomerRegistrationValidator', () {
    test('collects all errors at once when fields are invalid', () {
      final errors = CustomerRegistrationValidator.validateAll(
        name: 'Single',
        username: 'a',
        email: 'bad-email',
        phone: '123',
        password: 'short',
        confirmPassword: 'other',
        acceptTerms: false,
      );
      expect(errors.length, 7);
    });

    test('enforces 8+ chars and alphanumeric password', () {
      expect(
        CustomerRegistrationValidator.validatePassword('12345678'),
        isNotNull,
      );
      expect(
        CustomerRegistrationValidator.validatePassword('abcdefgh'),
        isNotNull,
      );
      expect(
        CustomerRegistrationValidator.validatePassword('abc12345'),
        isNull,
      );
    });
  });

  group('isSafePostAuthRedirect', () {
    test('allows product deep link for customer', () {
      expect(
        isSafePostAuthRedirect('/product/123', isMerchant: false),
        isTrue,
      );
    });

    test('blocks merchant route for customer and auth routes', () {
      expect(
        isSafePostAuthRedirect('/merchant/orders', isMerchant: false),
        isFalse,
      );
      expect(
        isSafePostAuthRedirect('/merchant/orders', isMerchant: true),
        isTrue,
      );
      expect(
        isSafePostAuthRedirect('/login', isMerchant: false),
        isFalse,
      );
      expect(
        isSafePostAuthRedirect('//evil.com', isMerchant: false),
        isFalse,
      );
    });
  });

  group('ShopRemoteHelpers.applyClientFilters', () {
    const products = [
      Product(
        id: '1',
        name: 'Aba Shoe',
        slug: 'aba-shoe',
        price: 15000,
        category: 'Footwear',
        brand: 'Aba Craft',
        rating: 4.5,
        reviewCount: 10,
        stock: 5,
        images: [],
        colors: ['Brown'],
      ),
      Product(
        id: '2',
        name: 'Out of Stock Bag',
        slug: 'bag',
        price: 30000,
        category: 'Bags',
        brand: 'Naija Leather',
        rating: 3.5,
        reviewCount: 2,
        stock: 0,
        images: [],
        colors: ['Black'],
      ),
    ];

    test('filters by brand, color, and priceRange', () {
      final filtered = ShopRemoteHelpers.applyClientFilters(
        products,
        const ShopFilter(
          brands: ['Aba Craft'],
          colors: ['Brown'],
          priceRange: (10000.0, 20000.0),
        ),
      );
      expect(filtered.map((p) => p.id), ['1']);
    });
  });
}
