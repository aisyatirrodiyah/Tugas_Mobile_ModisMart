import 'package:flutter/material.dart';

class Product {
  final int id;
  String title;
  String category;
  String description;
  int price;
  int originalPrice;
  int stock;
  int soldCount;
  final List<String> sizes;
  final String location;
  final String sellerName;
  double rating;
  int reviewCount;
  final String badge;
  final bool freeShipping;
  final bool isFlashSale;
  String imagePath;
  final List<Color> gradientColors;
  final IconData icon;

  Product({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
    required this.price,
    required this.originalPrice,
    required this.stock,
    required this.soldCount,
    required this.sizes,
    required this.location,
    required this.sellerName,
    required this.rating,
    required this.reviewCount,
    required this.badge,
    required this.freeShipping,
    this.isFlashSale = false,
    required this.imagePath,
    required this.gradientColors,
    required this.icon,
  });

  int get discountPercent {
    if (originalPrice <= 0 || originalPrice <= price) return 0;
    return (((originalPrice - price) / originalPrice) * 100).round();
  }
}

class ProductReview {
  final String userName;
  final int stars;
  final String comment;
  final String date;
  final String variant;

  ProductReview({
    required this.userName,
    required this.stars,
    required this.comment,
    required this.date,
    required this.variant,
  });
}

class CartItem {
  final Product product;
  final String selectedSize;
  int qty;
  bool isSelected;

  CartItem({
    required this.product,
    required this.selectedSize,
    this.qty = 1,
    this.isSelected = true,
  });
}

class OrderItemSnapshot {
  final int productId;
  final String title;
  final String variant;
  final int unitPrice;
  final int qty;
  final String imagePath;

  OrderItemSnapshot({
    required this.productId,
    required this.title,
    required this.variant,
    required this.unitPrice,
    required this.qty,
    required this.imagePath,
  });
}

class OrderRecord {
  final String orderId;
  final String date;
  final String paymentMethod;
  final String shippingOption;
  final int shippingCost;
  final String? voucherCode;
  final int voucherDiscount;
  final String address;
  String status; // Sedang Dikemas | Dalam Pengiriman | Selesai | Dibatalkan
  final int totalAmount;
  final List<OrderItemSnapshot> items;
  bool isReviewed;

  OrderRecord({
    required this.orderId,
    required this.date,
    required this.paymentMethod,
    required this.shippingOption,
    required this.shippingCost,
    this.voucherCode,
    this.voucherDiscount = 0,
    required this.address,
    required this.status,
    required this.totalAmount,
    required this.items,
    this.isReviewed = false,
  });
}

class Voucher {
  final String code;
  final String title;
  final String subtitle;
  final int discountAmount;
  final int minSpend;
  final bool isFreeShipping;

  const Voucher({
    required this.code,
    required this.title,
    required this.subtitle,
    required this.discountAmount,
    required this.minSpend,
    this.isFreeShipping = false,
  });
}

class ChatMessage {
  final String text;
  final bool isFromBuyer;
  final String time;

  ChatMessage({
    required this.text,
    required this.isFromBuyer,
    required this.time,
  });
}

class AppUser {
  final String username;
  String name;
  final String password;
  String address;
  String phone;

  AppUser({
    required this.username,
    required this.name,
    required this.password,
    this.address = 'Jl. Veteran No. 12, Lowokwaru, Kota Malang',
    this.phone = '0812-3456-7890',
  });
}

String formatRupiah(int amount) {
  final negative = amount < 0;
  final str = amount.abs().toString();
  final buffer = StringBuffer();
  for (int i = 0; i < str.length; i++) {
    if (i > 0 && (str.length - i) % 3 == 0) {
      buffer.write('.');
    }
    buffer.write(str[i]);
  }
  return '${negative ? '-' : ''}Rp $buffer';
}
