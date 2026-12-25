import 'dart:async';
import 'package:flutter/material.dart';
import '../data/catalog_data.dart';
import '../models/models.dart';
import '../widgets/product_visual.dart';
import 'auth_screen.dart';

class MarketplaceHomeScreen extends StatefulWidget {
  final AppUser user;
  const MarketplaceHomeScreen({super.key, required this.user});

  @override
  State<MarketplaceHomeScreen> createState() => _MarketplaceHomeScreenState();
}

class _MarketplaceHomeScreenState extends State<MarketplaceHomeScreen> {
  String _selectedCategory = 'Semua';
  String _searchKeyword = '';
  String _sortBy = 'Terkait'; // Terkait | Terlaris | Termurah | Termahal | Rating
  bool _onlyFreeShipping = false;
  bool _onlyFlashSale = false;
  bool _onlyFavorites = false;
  String? _sellerFilter;
  String _orderStatusFilter = 'Semua';
  int _selectedNavIndex = 0; // 0 = Beranda, 1 = Pesanan Saya, 2 = Profil

  final _searchCtrl = TextEditingController();
  late Timer _flashTimer;
  int _flashSecondsLeft = 2 * 3600 + 14 * 60 + 55;

  late final List<Product> _products;
  late final Map<int, List<ProductReview>> _reviewsByProduct;
  late final List<OrderRecord> _orders;
  final List<CartItem> _cart = [];
  final Set<int> _favoriteIds = {1, 2};
  final Map<String, List<ChatMessage>> _chatsBySeller = {};

  @override
  void initState() {
    super.initState();
    _products = AppDataStore.createInitialProducts();
    _reviewsByProduct = AppDataStore.createInitialReviews();
    _orders = AppDataStore.createInitialOrders();
    _flashTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        _flashSecondsLeft =
            _flashSecondsLeft > 0 ? _flashSecondsLeft - 1 : 2 * 3600;
      });
    });
  }

  @override
  void dispose() {
    _flashTimer.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  int get _totalCartQty => _cart.fold<int>(0, (sum, item) => sum + item.qty);

  String get _formattedFlashTimer {
    final h = (_flashSecondsLeft ~/ 3600).toString().padLeft(2, '0');
    final m = ((_flashSecondsLeft % 3600) ~/ 60).toString().padLeft(2, '0');
    final s = (_flashSecondsLeft % 60).toString().padLeft(2, '0');
    return '$h : $m : $s';
  }

  void _showSnack(String message, {Color bg = const Color(0xFF1E293B)}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
        backgroundColor: bg,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _toggleFavorite(Product product) {
    setState(() {
      if (_favoriteIds.contains(product.id)) {
        _favoriteIds.remove(product.id);
        _showSnack('"${product.title}" dihapus dari Favorit');
      } else {
        _favoriteIds.add(product.id);
        _showSnack('"${product.title}" disimpan ke Favorit');
      }
    });
  }

  void _addToCart(Product product, {String? chosenSize, bool silent = false}) {
    if (product.stock <= 0) {
      _showSnack('Maaf, stok produk ini sedang habis!', bg: Colors.red.shade700);
      return;
    }
    final size = chosenSize ?? product.sizes.first;
    bool added = true;
    setState(() {
      final index = _cart.indexWhere(
          (c) => c.product.id == product.id && c.selectedSize == size);
      if (index != -1) {
        if (_cart[index].qty < product.stock) {
          _cart[index].qty++;
          _cart[index].isSelected = true;
        } else {
          added = false;
        }
      } else {
        _cart.add(CartItem(product: product, selectedSize: size));
      }
    });
    if (!added) {
      _showSnack('Sudah mencapai batas maksimal stok!', bg: Colors.orange.shade800);
    } else if (!silent) {
      _showSnack('+1 "${product.title}" ($size) masuk keranjang!');
    }
  }

  void _resetAllFilters() {
    setState(() {
      _selectedCategory = 'Semua';
      _searchKeyword = '';
      _searchCtrl.clear();
      _sortBy = 'Terkait';
      _onlyFreeShipping = false;
      _onlyFlashSale = false;
      _onlyFavorites = false;
      _sellerFilter = null;
    });
  }

  List<Product> _getFilteredProducts() {
    final kw = _searchKeyword.trim().toLowerCase();
    final list = _products.where((p) {
      if (_selectedCategory != 'Semua' && p.category != _selectedCategory) {
        return false;
      }
      if (_onlyFreeShipping && !p.freeShipping) return false;
      if (_onlyFlashSale && !p.isFlashSale) return false;
      if (_onlyFavorites && !_favoriteIds.contains(p.id)) return false;
      if (_sellerFilter != null && p.sellerName != _sellerFilter) return false;
      if (kw.isNotEmpty) {
        final match = p.title.toLowerCase().contains(kw) ||
            p.category.toLowerCase().contains(kw) ||
            p.sellerName.toLowerCase().contains(kw) ||
            p.location.toLowerCase().contains(kw);
        if (!match) return false;
      }
      return true;
    }).toList();

    switch (_sortBy) {
      case 'Terlaris':
        list.sort((a, b) => b.soldCount.compareTo(a.soldCount));
        break;
      case 'Termurah':
        list.sort((a, b) => a.price.compareTo(b.price));
        break;
      case 'Termahal':
        list.sort((a, b) => b.price.compareTo(a.price));
        break;
      case 'Rating':
        list.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      default:
        break;
    }
    return list;
  }

  // ===================================================================
  // MODAL DETAIL PRODUK ALA SHOPEE
  // ===================================================================
  void _showProductDetail(Product prod) {
    String selectedSize = prod.sizes.first;
    final reviews = _reviewsByProduct[prod.id] ?? [];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.88,
        minChildSize: 0.55,
        maxChildSize: 0.96,
        expand: false,
        builder: (_, scrollCtrl) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: StatefulBuilder(
            builder: (context, setDetailState) {
              final isFav = _favoriteIds.contains(prod.id);
              return Column(
                children: [
                  const SizedBox(height: 10),
                  Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      controller: scrollCtrl,
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: Container(
                            height: 240,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey.shade200),
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                buildProductVisual(prod,
                                    iconSize: 70, fit: BoxFit.contain),
                                Positioned(
                                  top: 10,
                                  left: 10,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFEE4D2D),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      '${prod.badge} • ${prod.category}',
                                      style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ),
                                if (prod.discountPercent > 0)
                                  Positioned(
                                    top: 10,
                                    right: 10,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: Colors.amber,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        'HEMAT ${prod.discountPercent}%',
                                        style: const TextStyle(
                                            color: Colors.black87,
                                            fontSize: 11,
                                            fontWeight: FontWeight.w900),
                                      ),
                                    ),
                                  ),
                                if (prod.freeShipping)
                                  Positioned(
                                    bottom: 10,
                                    left: 10,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: Colors.teal.shade700,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: const Text(
                                        'GRATIS ONGKIR',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(
                              formatRupiah(prod.price),
                              style: const TextStyle(
                                fontSize: 23,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFFEE4D2D),
                              ),
                            ),
                            const SizedBox(width: 10),
                            if (prod.originalPrice > prod.price)
                              Text(
                                formatRupiah(prod.originalPrice),
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: Colors.grey,
                                  decoration: TextDecoration.lineThrough,
                                ),
                              ),
                            const Spacer(),
                            IconButton(
                              onPressed: () {
                                _toggleFavorite(prod);
                                setDetailState(() {});
                              },
                              icon: Icon(
                                isFav ? Icons.favorite : Icons.favorite_border,
                                color: isFav ? Colors.red : Colors.grey,
                              ),
                              tooltip: 'Favorit',
                            ),
                            IconButton(
                              onPressed: () => _showSnack(
                                  'Link "${prod.title}" disalin untuk dibagikan!'),
                              icon: const Icon(Icons.share_outlined,
                                  color: Colors.grey),
                              tooltip: 'Bagikan',
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          prod.title,
                          style: const TextStyle(
                              fontSize: 17, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(Icons.star,
                                color: Colors.amber, size: 16),
                            Text(
                              ' ${prod.rating.toStringAsFixed(1)} (${prod.reviewCount} ulasan) • ${prod.soldCount} Terjual',
                              style: const TextStyle(fontSize: 12.5),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey.shade200),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: const Color(0xFFEE4D2D)
                                    .withValues(alpha: 0.12),
                                child: const Icon(Icons.storefront,
                                    color: Color(0xFFEE4D2D)),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      prod.sellerName,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13),
                                    ),
                                    Text(
                                      '${prod.location} • Aktif sekarang',
                                      style: TextStyle(
                                          fontSize: 11,
                                          color: Colors.grey.shade600),
                                    ),
                                  ],
                                ),
                              ),
                              OutlinedButton(
                                onPressed: () {
                                  Navigator.pop(ctx);
                                  setState(() {
                                    _selectedNavIndex = 0;
                                    _selectedCategory = 'Semua';
                                    _sellerFilter = prod.sellerName;
                                  });
                                },
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: const Color(0xFFEE4D2D),
                                  side: const BorderSide(
                                      color: Color(0xFFEE4D2D)),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 4),
                                ),
                                child: const Text('Kunjungi Toko',
                                    style: TextStyle(fontSize: 11.5)),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'Pilih Ukuran / Varian:',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: prod.sizes.map((sz) {
                            final active = sz == selectedSize;
                            return ChoiceChip(
                              label: Text(sz),
                              selected: active,
                              selectedColor: const Color(0xFFEE4D2D),
                              labelStyle: TextStyle(
                                color: active ? Colors.white : Colors.black87,
                                fontWeight: FontWeight.bold,
                              ),
                              onSelected: (_) =>
                                  setDetailState(() => selectedSize = sz),
                            );
                          }).toList(),
                        ),
                        const Divider(height: 24),
                        const Text(
                          'Deskripsi Produk',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 13.5),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          prod.description,
                          style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey.shade700,
                              height: 1.45),
                        ),
                        const Divider(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Penilaian Pembeli (${reviews.length})',
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 13.5),
                            ),
                            Text(
                              '⭐ ${prod.rating.toStringAsFixed(1)} / 5.0',
                              style: const TextStyle(
                                  color: Color(0xFFEE4D2D),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12.5),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        if (reviews.isEmpty)
                          Text(
                            'Belum ada ulasan tertulis. Jadilah pembeli pertama yang memberi penilaian!',
                            style: TextStyle(
                                fontSize: 12, color: Colors.grey.shade600),
                          )
                        else
                          ...reviews.map(
                            (r) => Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade50,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(r.userName,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 12)),
                                      Text('${'★' * r.stars} • ${r.date}',
                                          style: const TextStyle(
                                              fontSize: 11,
                                              color: Colors.amber)),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text('Varian: ${r.variant}',
                                      style: TextStyle(
                                          fontSize: 11,
                                          color: Colors.grey.shade600)),
                                  const SizedBox(height: 4),
                                  Text(r.comment,
                                      style: const TextStyle(fontSize: 12.5)),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.08),
                          blurRadius: 10,
                          offset: const Offset(0, -3),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        OutlinedButton(
                          onPressed: () {
                            Navigator.pop(ctx);
                            _openChatSheet(prod.sellerName, product: prod);
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.teal.shade700,
                            side: BorderSide(color: Colors.teal.shade700),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Icon(Icons.chat_outlined, size: 20),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: prod.stock > 0
                                ? () {
                                    Navigator.pop(ctx);
                                    _addToCart(prod, chosenSize: selectedSize);
                                  }
                                : null,
                            icon: const Icon(Icons.add_shopping_cart, size: 18),
                            label: const Text('+ Keranjang',
                                style: TextStyle(fontWeight: FontWeight.bold)),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFFEE4D2D),
                              side: const BorderSide(color: Color(0xFFEE4D2D)),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: prod.stock > 0
                                ? () {
                                    Navigator.pop(ctx);
                                    _addToCart(prod,
                                        chosenSize: selectedSize, silent: true);
                                    _openCartSheet();
                                  }
                                : null,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFEE4D2D),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text(
                              prod.stock > 0 ? 'Beli Sekarang' : 'Stok Habis',
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  // ===================================================================
  // CHAT PENJUAL INTERAKTIF
  // ===================================================================
  void _openChatSheet(String sellerName, {Product? product}) {
    final msgs = _chatsBySeller.putIfAbsent(
      sellerName,
      () => [
        ChatMessage(
          text:
              'Halo Kak ${widget.user.name}! Selamat datang di $sellerName. Ada yang bisa kami bantu?',
          isFromBuyer: false,
          time: 'Baru saja',
        ),
      ],
    );
    final msgCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setChatState) {
          void sendMsg(String text) {
            final trimmed = text.trim();
            if (trimmed.isEmpty) return;
            setChatState(() {
              msgs.add(ChatMessage(
                text: trimmed,
                isFromBuyer: true,
                time: 'Sekarang',
              ));
              String reply =
                  'Siap Kak! Produk di etalase kami ready stock dan siap kirim hari ini ya.';
              if (trimmed.toLowerCase().contains('ukuran') ||
                  trimmed.toLowerCase().contains('size')) {
                reply =
                    'Untuk ukuran standar lokal Indonesia Kak, silakan pilih varian yang tersedia di halaman produk.';
              } else if (trimmed.toLowerCase().contains('ongkir') ||
                  trimmed.toLowerCase().contains('kirim')) {
                reply =
                    'Pengiriman setiap hari jam 16.00 WIB. Jangan lupa pakai voucher GRATISONGKIR saat checkout ya!';
              }
              msgs.add(ChatMessage(
                text: reply,
                isFromBuyer: false,
                time: 'Sekarang',
              ));
            });
            msgCtrl.clear();
          }

          return Padding(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 16,
              bottom: MediaQuery.of(context).viewInsets.bottom + 16,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: const Color(0xFFEE4D2D),
                      child: const Icon(Icons.storefront, color: Colors.white),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(sellerName,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 15)),
                          const Text('Online • Balas cepat',
                              style:
                                  TextStyle(fontSize: 11, color: Colors.green)),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(ctx),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                if (product != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: SizedBox(
                            width: 40,
                            height: 40,
                            child: buildProductVisual(product, iconSize: 20),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(product.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold)),
                              Text(formatRupiah(product.price),
                                  style: const TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFFEE4D2D),
                                      fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const Divider(),
                SizedBox(
                  height: 230,
                  child: ListView.builder(
                    itemCount: msgs.length,
                    itemBuilder: (_, idx) {
                      final m = msgs[idx];
                      return Align(
                        alignment: m.isFromBuyer
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          constraints: const BoxConstraints(maxWidth: 280),
                          decoration: BoxDecoration(
                            color: m.isFromBuyer
                                ? const Color(0xFFEE4D2D)
                                : Colors.grey.shade200,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            m.text,
                            style: TextStyle(
                              fontSize: 12.5,
                              color:
                                  m.isFromBuyer ? Colors.white : Colors.black87,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 6),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      'Apakah stok ready?',
                      'Ukuran apa yang pas?',
                      'Kapan bisa dikirim?',
                    ].map((q) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ActionChip(
                          label: Text(q, style: const TextStyle(fontSize: 11)),
                          onPressed: () => sendMsg(q),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: msgCtrl,
                        onSubmitted: sendMsg,
                        decoration: InputDecoration(
                          hintText: 'Tulis pesan ke penjual...',
                          isDense: true,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    CircleAvatar(
                      backgroundColor: const Color(0xFFEE4D2D),
                      child: IconButton(
                        onPressed: () => sendMsg(msgCtrl.text),
                        icon: const Icon(Icons.send,
                            color: Colors.white, size: 18),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // ===================================================================
  // KERANJANG & CHECKOUT LENGKAP ALA SHOPEE
  // ===================================================================
  void _openCartSheet({Voucher? initialVoucher}) {
    String selectedPayment = 'ShopeePay / QRIS Instan';
    String selectedShipping = 'Reguler (2-3 hari)';
    Voucher? activeVoucher = initialVoucher ?? AppDataStore.vouchers.first;
    final addressCtrl = TextEditingController(text: widget.user.address);

    const shippingCosts = {
      'Hemat (4-5 hari)': 8000,
      'Reguler (2-3 hari)': 15000,
      'Instant (Hari Ini)': 25000,
    };

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final selectedItems =
                _cart.where((item) => item.isSelected).toList();
            final allSelected =
                _cart.isNotEmpty && _cart.every((item) => item.isSelected);
            final subtotal = selectedItems.fold<int>(
              0,
              (sum, item) => sum + (item.product.price * item.qty),
            );
            final baseShipping = selectedItems.isEmpty
                ? 0
                : (shippingCosts[selectedShipping] ?? 15000);

            int discount = 0;
            if (activeVoucher != null &&
                subtotal >= activeVoucher!.minSpend &&
                selectedItems.isNotEmpty) {
              if (activeVoucher!.isFreeShipping) {
                discount = baseShipping < activeVoucher!.discountAmount
                    ? baseShipping
                    : activeVoucher!.discountAmount;
              } else {
                discount = activeVoucher!.discountAmount;
              }
            }
            final finalTotal =
                (subtotal + baseShipping - discount).clamp(0, 999999999);

            return SingleChildScrollView(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 18,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.shopping_cart, color: Color(0xFFEE4D2D)),
                          SizedBox(width: 8),
                          Text(
                            'Keranjang & Checkout',
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(ctx),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  const Divider(),
                  if (_cart.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 36),
                      child: Center(
                        child: Column(
                          children: [
                            Icon(Icons.shopping_bag_outlined,
                                size: 48, color: Colors.grey),
                            SizedBox(height: 8),
                            Text('Keranjang belanjamu masih kosong.'),
                          ],
                        ),
                      ),
                    )
                  else ...[
                    Row(
                      children: [
                        Checkbox(
                          value: allSelected,
                          activeColor: const Color(0xFFEE4D2D),
                          onChanged: (v) {
                            setModalState(() {
                              for (final item in _cart) {
                                item.isSelected = v ?? true;
                              }
                            });
                          },
                        ),
                        const Text('Pilih Semua',
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 13)),
                        const Spacer(),
                        Text('${selectedItems.length} item dipilih',
                            style: const TextStyle(
                                fontSize: 12, color: Colors.grey)),
                      ],
                    ),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 200),
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: _cart.length,
                        separatorBuilder: (_, __) => const Divider(height: 8),
                        itemBuilder: (_, idx) {
                          final item = _cart[idx];
                          return Row(
                            children: [
                              Checkbox(
                                value: item.isSelected,
                                activeColor: const Color(0xFFEE4D2D),
                                materialTapTargetSize:
                                    MaterialTapTargetSize.shrinkWrap,
                                visualDensity: VisualDensity.compact,
                                onChanged: (v) {
                                  setModalState(
                                      () => item.isSelected = v ?? false);
                                },
                              ),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: SizedBox(
                                  width: 46,
                                  height: 46,
                                  child: buildProductVisual(item.product,
                                      iconSize: 22),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.product.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12.5),
                                    ),
                                    Text(
                                      'Varian: ${item.selectedSize} • ${formatRupiah(item.product.price)}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                          color: Color(0xFFEE4D2D),
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w600),
                                    ),
                                    const SizedBox(height: 2),
                                    Row(
                                      children: [
                                        IconButton(
                                          constraints: const BoxConstraints(
                                              minWidth: 28, minHeight: 28),
                                          padding: EdgeInsets.zero,
                                          visualDensity: VisualDensity.compact,
                                          tooltip: 'Kurangi jumlah',
                                          icon: const Icon(
                                              Icons.remove_circle_outline,
                                              size: 19),
                                          onPressed: () {
                                            setModalState(() {
                                              if (item.qty > 1) {
                                                item.qty--;
                                              } else {
                                                _cart.removeAt(idx);
                                              }
                                            });
                                            setState(() {});
                                          },
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 6),
                                          child: Text('${item.qty}',
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 13)),
                                        ),
                                        IconButton(
                                          constraints: const BoxConstraints(
                                              minWidth: 28, minHeight: 28),
                                          padding: EdgeInsets.zero,
                                          visualDensity: VisualDensity.compact,
                                          tooltip: 'Tambah jumlah',
                                          icon: const Icon(
                                              Icons.add_circle_outline,
                                              size: 19),
                                          onPressed: () {
                                            if (item.qty < item.product.stock) {
                                              setModalState(() => item.qty++);
                                              setState(() {});
                                            }
                                          },
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                tooltip: 'Hapus item',
                                constraints: const BoxConstraints(
                                    minWidth: 32, minHeight: 32),
                                padding: EdgeInsets.zero,
                                icon: Icon(Icons.delete_outline,
                                    color: Colors.red.shade400, size: 20),
                                onPressed: () {
                                  setModalState(() {
                                    _cart.removeAt(idx);
                                  });
                                  setState(() {});
                                },
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text('Pilih Voucher ModisMart:',
                        style: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          ChoiceChip(
                            label: const Text('Tanpa Voucher',
                                style: TextStyle(fontSize: 11)),
                            selected: activeVoucher == null,
                            onSelected: (_) =>
                                setModalState(() => activeVoucher = null),
                          ),
                          const SizedBox(width: 6),
                          ...AppDataStore.vouchers.map((v) {
                            final selected = activeVoucher?.code == v.code;
                            final eligible = subtotal >= v.minSpend;
                            return Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: ChoiceChip(
                                label: Text(
                                  eligible
                                      ? v.code
                                      : '${v.code} (Min ${formatRupiah(v.minSpend)})',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: selected
                                        ? Colors.white
                                        : (eligible
                                            ? Colors.black87
                                            : Colors.grey),
                                  ),
                                ),
                                selected: selected,
                                selectedColor: const Color(0xFFEE4D2D),
                                onSelected: (_) =>
                                    setModalState(() => activeVoucher = v),
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      initialValue: selectedShipping,
                      decoration: const InputDecoration(
                        labelText: 'Opsi Pengiriman',
                        border: OutlineInputBorder(),
                        contentPadding:
                            EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      ),
                      items: shippingCosts.entries
                          .map((e) => DropdownMenuItem(
                                value: e.key,
                                child: Text(
                                    '${e.key} — ${formatRupiah(e.value)}'),
                              ))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setModalState(() => selectedShipping = val);
                        }
                      },
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      initialValue: selectedPayment,
                      decoration: const InputDecoration(
                        labelText: 'Metode Pembayaran',
                        border: OutlineInputBorder(),
                        contentPadding:
                            EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      ),
                      items: const [
                        DropdownMenuItem(
                            value: 'ShopeePay / QRIS Instan',
                            child: Text('ShopeePay / QRIS Instan')),
                        DropdownMenuItem(
                            value: 'COD (Bayar di Tempat)',
                            child: Text('COD (Bayar di Tempat)')),
                        DropdownMenuItem(
                            value: 'Transfer Bank VA',
                            child: Text('Transfer Bank VA')),
                        DropdownMenuItem(
                            value: 'SPayLater (Cicilan 0%)',
                            child: Text('SPayLater (Cicilan 0%)')),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          setModalState(() => selectedPayment = val);
                        }
                      },
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: addressCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Alamat Pengiriman',
                        border: OutlineInputBorder(),
                        contentPadding:
                            EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _summaryRow('Subtotal Produk', formatRupiah(subtotal)),
                    _summaryRow('Ongkos Kirim', formatRupiah(baseShipping)),
                    if (discount > 0)
                      _summaryRow(
                        'Diskon (${activeVoucher!.code})',
                        '-${formatRupiah(discount)}',
                        valueColor: Colors.green.shade700,
                      ),
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total Pembayaran:',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        Text(
                          formatRupiah(finalTotal),
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFFEE4D2D),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: selectedItems.isEmpty
                            ? null
                            : () {
                                final addr = addressCtrl.text.trim();
                                if (addr.isEmpty) {
                                  _showSnack('Alamat pengiriman wajib diisi!',
                                      bg: Colors.red.shade700);
                                  return;
                                }
                                widget.user.address = addr;
                                final snapshots = <OrderItemSnapshot>[];
                                for (final c in selectedItems) {
                                  c.product.stock -= c.qty;
                                  c.product.soldCount += c.qty;
                                  snapshots.add(
                                    OrderItemSnapshot(
                                      productId: c.product.id,
                                      title: c.product.title,
                                      variant: c.selectedSize,
                                      unitPrice: c.product.price,
                                      qty: c.qty,
                                      imagePath: c.product.imagePath,
                                    ),
                                  );
                                }
                                setState(() {
                                  _orders.insert(
                                    0,
                                    OrderRecord(
                                      orderId:
                                          'MDM-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
                                      date: 'Hari ini • Baru Saja',
                                      paymentMethod: selectedPayment,
                                      shippingOption: selectedShipping,
                                      shippingCost: baseShipping,
                                      voucherCode: discount > 0
                                          ? activeVoucher?.code
                                          : null,
                                      voucherDiscount: discount,
                                      address: addr,
                                      status: 'Sedang Dikemas',
                                      totalAmount: finalTotal,
                                      items: snapshots,
                                    ),
                                  );
                                  _cart.removeWhere((c) => c.isSelected);
                                  _selectedNavIndex = 1;
                                });
                                Navigator.pop(ctx);
                                _showSnack(
                                  'Checkout berhasil! Pesananmu sedang dikemas 🎉',
                                  bg: Colors.green.shade700,
                                );
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFEE4D2D),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          'CHECKOUT (${selectedItems.length} ITEM)',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _summaryRow(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade700)),
          Text(
            value,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: valueColor ?? Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  // ===================================================================
  // SELLER CENTRE: JUAL PRODUK BARU + PILIH FOTO PRODUK
  // ===================================================================
  void _openSellDialog() {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController(
        text: 'Produk fashion berkualitas tinggi dengan bahan nyaman dipakai.');
    final priceCtrl = TextEditingController(text: '65000');
    final origPriceCtrl = TextEditingController(text: '150000');
    final stockCtrl = TextEditingController(text: '10');
    final variantCtrl = TextEditingController(text: 'M, L, XL');
    String chosenCat = 'Baju & Atasan';
    String selectedImagePath = AppDataStore.presetCatalogImages.first['path']!;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Seller Centre — Jual Produk Baru'),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: titleCtrl,
                    decoration: const InputDecoration(labelText: 'Nama Produk'),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    initialValue: chosenCat,
                    items: AppDataStore.categoryItems
                        .where((c) => c['name'] != 'Semua')
                        .map((c) => DropdownMenuItem<String>(
                            value: c['name'], child: Text(c['name'])))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) {
                        setDialogState(() => chosenCat = v);
                      }
                    },
                    decoration: const InputDecoration(labelText: 'Kategori'),
                  ),
                  const SizedBox(height: 10),
                  const Text('Pilih Foto Produk:',
                      style:
                          TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  SizedBox(
                    height: 82,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: AppDataStore.presetCatalogImages.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (_, idx) {
                        final item = AppDataStore.presetCatalogImages[idx];
                        final path = item['path']!;
                        final isSelected = path == selectedImagePath;
                        return GestureDetector(
                          onTap: () =>
                              setDialogState(() => selectedImagePath = path),
                          child: Container(
                            width: 66,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: isSelected
                                    ? const Color(0xFFEE4D2D)
                                    : Colors.grey.shade300,
                                width: isSelected ? 2.5 : 1,
                              ),
                            ),
                            child: Column(
                              children: [
                                Expanded(
                                  child: ClipRRect(
                                    borderRadius: const BorderRadius.vertical(
                                        top: Radius.circular(8)),
                                    child: buildImageByPath(path, iconSize: 22),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 2, vertical: 2),
                                  child: Text(
                                    item['label']!,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 9.5),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: origPriceCtrl,
                    keyboardType: TextInputType.number,
                    decoration:
                        const InputDecoration(labelText: 'Harga Normal (Rp)'),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: priceCtrl,
                    keyboardType: TextInputType.number,
                    decoration:
                        const InputDecoration(labelText: 'Harga Promo (Rp)'),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: stockCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Stok (Pcs)'),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: variantCtrl,
                    decoration: const InputDecoration(
                        labelText: 'Varian (pisahkan dengan koma)'),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: descCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Deskripsi Singkat'),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                if (titleCtrl.text.trim().isEmpty) {
                  _showSnack('Nama produk wajib diisi!',
                      bg: Colors.red.shade700);
                  return;
                }
                final parsedVariants = variantCtrl.text
                    .split(',')
                    .map((s) => s.trim())
                    .where((s) => s.isNotEmpty)
                    .toList();
                setState(() {
                  _products.insert(
                    0,
                    Product(
                      id: DateTime.now().millisecondsSinceEpoch,
                      title: titleCtrl.text.trim(),
                      category: chosenCat,
                      description: descCtrl.text.trim(),
                      price: int.tryParse(priceCtrl.text) ?? 50000,
                      originalPrice: int.tryParse(origPriceCtrl.text) ?? 120000,
                      stock: int.tryParse(stockCtrl.text) ?? 5,
                      soldCount: 0,
                      sizes:
                          parsedVariants.isEmpty ? ['All Size'] : parsedVariants,
                      location: 'Kota Malang',
                      sellerName: widget.user.name,
                      rating: 5.0,
                      reviewCount: 0,
                      badge: 'Produk Baru',
                      freeShipping: true,
                      imagePath: selectedImagePath,
                      gradientColors: [
                        const Color(0xFFEE4D2D),
                        const Color(0xFFFF7337)
                      ],
                      icon: Icons.shopping_bag,
                    ),
                  );
                  _selectedNavIndex = 0;
                  _selectedCategory = 'Semua';
                });
                Navigator.pop(ctx);
                _showSnack('Produk baru berhasil ditampilkan di etalase!',
                    bg: Colors.green.shade700);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFEE4D2D),
                foregroundColor: Colors.white,
              ),
              child: const Text('Tampilkan di Etalase'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredProducts = _getFilteredProducts();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFEE4D2D),
        foregroundColor: Colors.white,
        elevation: 0,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.shopping_bag_rounded,
                  color: Color(0xFFEE4D2D), size: 20),
            ),
            const SizedBox(width: 8),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('ModisMart',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style:
                          TextStyle(fontWeight: FontWeight.w900, fontSize: 17)),
                  Text('Fashion & Accessories',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 10, color: Colors.white70)),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: _openSellDialog,
            icon: const Icon(Icons.storefront, color: Colors.white, size: 18),
            label: const Text('Jual',
                style: TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold)),
          ),
          IconButton(
            onPressed: () => _openChatSheet('CS ModisMart Official'),
            tooltip: 'Chat Penjual',
            icon: const Icon(Icons.chat_bubble_outline),
          ),
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                onPressed: _openCartSheet,
                tooltip: 'Keranjang Belanja',
                icon: const Icon(Icons.shopping_cart_outlined),
              ),
              if (_totalCartQty > 0)
                Positioned(
                  right: 6,
                  top: 6,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '$_totalCartQty',
                      style: const TextStyle(
                        color: Color(0xFFEE4D2D),
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: _selectedNavIndex == 0
          ? _buildHomeTab(filteredProducts)
          : _selectedNavIndex == 1
              ? _buildOrdersTab()
              : _buildProfileTab(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedNavIndex,
        indicatorColor: const Color(0xFFEE4D2D).withValues(alpha: 0.15),
        onDestinationSelected: (idx) => setState(() => _selectedNavIndex = idx),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            selectedIcon: Icon(Icons.storefront, color: Color(0xFFEE4D2D)),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long, color: Color(0xFFEE4D2D)),
            label: 'Pesanan Saya',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person, color: Color(0xFFEE4D2D)),
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  // ===================================================================
  // TAB 1: BERANDA BELANJA
  // ===================================================================
  Widget _buildHomeTab(List<Product> filteredProducts) {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFEE4D2D), Color(0xFFFF6B3D)],
              ),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
            ),
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 18),
            child: Column(
              children: [
                TextField(
                  controller: _searchCtrl,
                  onChanged: (val) => setState(() => _searchKeyword = val),
                  decoration: InputDecoration(
                    hintText:
                        'Cari baju, tas kulit, jam tangan, sneakers, topi...',
                    hintStyle:
                        TextStyle(color: Colors.grey.shade500, fontSize: 13),
                    prefixIcon:
                        const Icon(Icons.search, color: Color(0xFFEE4D2D)),
                    suffixIcon: _searchKeyword.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close, size: 18),
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() => _searchKeyword = '');
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                GestureDetector(
                  onTap: () =>
                      setState(() => _onlyFlashSale = !_onlyFlashSale),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF1E293B), Color(0xFF334155)],
                      ),
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.2),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: Colors.amber,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: const Text(
                                      'FLASH SALE',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w900,
                                        color: Colors.black87,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: Colors.white12,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      _formattedFlashTimer,
                                      style: const TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.amber,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Diskon Outfit & Aksesoris s/d 60%',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _onlyFlashSale
                                    ? 'Menampilkan produk Flash Sale (Tap untuk semua)'
                                    : 'Tap di sini untuk lihat produk Flash Sale!',
                                style: const TextStyle(
                                    color: Colors.white70, fontSize: 11.5),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEE4D2D),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(Icons.bolt_rounded,
                              color: Colors.white, size: 30),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // Kategori Ikon Horizontal
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Kategori Pilihan',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 82,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: AppDataStore.categoryItems.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 10),
                    itemBuilder: (_, idx) {
                      final item = AppDataStore.categoryItems[idx];
                      final name = item['name'] as String;
                      final icon = item['icon'] as IconData;
                      final color = Color(item['color'] as int);
                      final isSelected = name == _selectedCategory;

                      return GestureDetector(
                        onTap: () => setState(() => _selectedCategory = name),
                        child: Container(
                          width: 92,
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? const Color(0xFFEE4D2D)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isSelected
                                  ? const Color(0xFFEE4D2D)
                                  : Colors.grey.shade200,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              CircleAvatar(
                                radius: 17,
                                backgroundColor: isSelected
                                    ? Colors.white
                                    : color.withValues(alpha: 0.12),
                                child: Icon(
                                  icon,
                                  size: 18,
                                  color: isSelected
                                      ? const Color(0xFFEE4D2D)
                                      : color,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.bold,
                                  color: isSelected
                                      ? Colors.white
                                      : Colors.black87,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),

        // Bar Urutkan & Filter ala Shopee
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 4),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ...['Terkait', 'Terlaris', 'Termurah', 'Termahal', 'Rating']
                      .map((sort) {
                    final active = _sortBy == sort;
                    return Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ChoiceChip(
                        label: Text(sort, style: const TextStyle(fontSize: 11)),
                        selected: active,
                        selectedColor: const Color(0xFFEE4D2D),
                        labelStyle: TextStyle(
                          color: active ? Colors.white : Colors.black87,
                          fontWeight: FontWeight.w600,
                        ),
                        onSelected: (_) => setState(() => _sortBy = sort),
                      ),
                    );
                  }),
                  FilterChip(
                    label: const Text('Gratis Ongkir',
                        style: TextStyle(fontSize: 11)),
                    selected: _onlyFreeShipping,
                    selectedColor: Colors.teal.shade100,
                    onSelected: (v) => setState(() => _onlyFreeShipping = v),
                  ),
                  const SizedBox(width: 6),
                  FilterChip(
                    label: Text('Favorit (${_favoriteIds.length})',
                        style: const TextStyle(fontSize: 11)),
                    selected: _onlyFavorites,
                    selectedColor: Colors.pink.shade100,
                    onSelected: (v) => setState(() => _onlyFavorites = v),
                  ),
                  if (_sellerFilter != null) ...[
                    const SizedBox(width: 6),
                    InputChip(
                      label: Text('Toko: $_sellerFilter',
                          style: const TextStyle(fontSize: 11)),
                      onDeleted: () => setState(() => _sellerFilter = null),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),

        // Header Rekomendasi
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.whatshot, color: Color(0xFFEE4D2D), size: 20),
                    SizedBox(width: 6),
                    Text(
                      'REKOMENDASI TERLARIS',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 14,
                        color: Color(0xFFEE4D2D),
                      ),
                    ),
                  ],
                ),
                Text(
                  '${filteredProducts.length} Produk',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
        ),

        if (filteredProducts.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(36),
              child: Center(
                child: Column(
                  children: [
                    const Icon(Icons.search_off, size: 54, color: Colors.grey),
                    const SizedBox(height: 10),
                    const Text(
                      'Produk tidak ditemukan.',
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton(
                      onPressed: _resetAllFilters,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFEE4D2D),
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Reset Semua Filter'),
                    ),
                  ],
                ),
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 250,
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                childAspectRatio: 0.60,
              ),
              delegate: SliverChildBuilderDelegate(
                (_, idx) {
                  final prod = filteredProducts[idx];
                  final isFav = _favoriteIds.contains(prod.id);

                  return GestureDetector(
                    onTap: () => _showProductDetail(prod),
                    child: Card(
                      clipBehavior: Clip.antiAlias,
                      elevation: 2,
                      shadowColor: Colors.black12,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            height: 148,
                            width: double.infinity,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                buildProductVisual(prod, iconSize: 54),
                                Positioned(
                                  top: 8,
                                  left: 8,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 7, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFEE4D2D),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      prod.badge,
                                      style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ),
                                if (prod.discountPercent > 0)
                                  Positioned(
                                    top: 8,
                                    right: 8,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 7, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: Colors.amber,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        '-${prod.discountPercent}%',
                                        style: const TextStyle(
                                            color: Colors.black87,
                                            fontSize: 10,
                                            fontWeight: FontWeight.w900),
                                      ),
                                    ),
                                  ),
                                Positioned(
                                  bottom: 6,
                                  right: 6,
                                  child: Material(
                                    color: Colors.white.withValues(alpha: 0.9),
                                    shape: const CircleBorder(),
                                    child: InkWell(
                                      customBorder: const CircleBorder(),
                                      onTap: () => _toggleFavorite(prod),
                                      child: Padding(
                                        padding: const EdgeInsets.all(5),
                                        child: Icon(
                                          isFav
                                              ? Icons.favorite
                                              : Icons.favorite_border,
                                          size: 16,
                                          color:
                                              isFav ? Colors.red : Colors.grey,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                if (prod.freeShipping)
                                  Positioned(
                                    bottom: 8,
                                    left: 8,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: Colors.teal.shade700,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: const Text(
                                        'GRATIS ONGKIR',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 8.5,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.all(10),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    prod.title,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 12.5,
                                        height: 1.25),
                                  ),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      if (prod.originalPrice > prod.price)
                                        Text(
                                          formatRupiah(prod.originalPrice),
                                          style: const TextStyle(
                                            fontSize: 10.5,
                                            color: Colors.grey,
                                            decoration:
                                                TextDecoration.lineThrough,
                                          ),
                                        ),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Flexible(
                                            child: Text(
                                              formatRupiah(prod.price),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w900,
                                                color: Color(0xFFEE4D2D),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            '${prod.soldCount} terjual',
                                            style: const TextStyle(
                                                fontSize: 10,
                                                color: Colors.grey),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              prod.location,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                  fontSize: 10,
                                                  color: Colors.grey),
                                            ),
                                          ),
                                          Text(
                                            '⭐ ${prod.rating.toStringAsFixed(1)}',
                                            style: const TextStyle(
                                                fontSize: 10.5,
                                                fontWeight: FontWeight.bold),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      SizedBox(
                                        width: double.infinity,
                                        height: 34,
                                        child: ElevatedButton.icon(
                                          onPressed: prod.stock > 0
                                              ? () => _addToCart(prod)
                                              : null,
                                          icon: const Icon(
                                              Icons.add_shopping_cart,
                                              size: 14),
                                          label: Text(
                                            prod.stock > 0
                                                ? '+ Keranjang (${prod.stock})'
                                                : 'Habis',
                                            style: const TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.bold),
                                          ),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor:
                                                const Color(0xFFEE4D2D),
                                            foregroundColor: Colors.white,
                                            padding: EdgeInsets.zero,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
                childCount: filteredProducts.length,
              ),
            ),
          ),
      ],
    );
  }

  // ===================================================================
  // TAB 2: PESANAN SAYA (INTERAKTIF LENGKAP)
  // ===================================================================
  Widget _buildOrdersTab() {
    final statuses = [
      'Semua',
      'Sedang Dikemas',
      'Dalam Pengiriman',
      'Selesai',
      'Dibatalkan',
    ];
    final filteredOrders = _orderStatusFilter == 'Semua'
        ? _orders
        : _orders.where((o) => o.status == _orderStatusFilter).toList();

    return Column(
      children: [
        Container(
          color: Colors.white,
          height: 52,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            itemCount: statuses.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, idx) {
              final st = statuses[idx];
              final active = st == _orderStatusFilter;
              return ChoiceChip(
                label: Text(st, style: const TextStyle(fontSize: 11.5)),
                selected: active,
                selectedColor: const Color(0xFFEE4D2D),
                labelStyle: TextStyle(
                  color: active ? Colors.white : Colors.black87,
                  fontWeight: FontWeight.w600,
                ),
                onSelected: (_) => setState(() => _orderStatusFilter = st),
              );
            },
          ),
        ),
        Expanded(
          child: filteredOrders.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.receipt_long_outlined,
                          size: 56, color: Colors.grey),
                      SizedBox(height: 8),
                      Text('Belum ada pesanan di status ini.'),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filteredOrders.length,
                  itemBuilder: (_, idx) {
                    final ord = filteredOrders[idx];
                    Color statusColor = Colors.orange.shade800;
                    if (ord.status == 'Dalam Pengiriman') {
                      statusColor = Colors.blue.shade700;
                    } else if (ord.status == 'Selesai') {
                      statusColor = Colors.green.shade700;
                    } else if (ord.status == 'Dibatalkan') {
                      statusColor = Colors.red.shade700;
                    }

                    return Card(
                      margin: const EdgeInsets.only(bottom: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(
                                        color:
                                            statusColor.withValues(alpha: 0.12),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        ord.status,
                                        style: TextStyle(
                                          color: statusColor,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      ord.orderId,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFFEE4D2D)),
                                    ),
                                  ],
                                ),
                                Text(ord.date,
                                    style: const TextStyle(
                                        fontSize: 11, color: Colors.grey)),
                              ],
                            ),
                            const Divider(height: 20),
                            ...ord.items.map((item) => Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 4),
                                  child: Row(
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: SizedBox(
                                          width: 44,
                                          height: 44,
                                          child:
                                              buildImageByPath(item.imagePath),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(item.title,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                    fontSize: 13,
                                                    fontWeight:
                                                        FontWeight.w600)),
                                            Text(
                                              'Varian: ${item.variant} • x${item.qty}',
                                              style: TextStyle(
                                                  fontSize: 11.5,
                                                  color: Colors.grey.shade600),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Text(
                                        formatRupiah(item.unitPrice * item.qty),
                                        style: const TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.bold),
                                      ),
                                    ],
                                  ),
                                )),
                            const Divider(height: 20),
                            Text(
                                'Pengiriman: ${ord.shippingOption} • Bayar: ${ord.paymentMethod}',
                                style: const TextStyle(fontSize: 11.5)),
                            Text('Alamat: ${ord.address}',
                                style: const TextStyle(
                                    fontSize: 11.5, color: Colors.grey)),
                            if (ord.voucherCode != null)
                              Text(
                                'Voucher: ${ord.voucherCode} (-${formatRupiah(ord.voucherDiscount)})',
                                style: TextStyle(
                                    fontSize: 11.5,
                                    color: Colors.green.shade700),
                              ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Total Pembayaran:',
                                    style: TextStyle(fontSize: 12.5)),
                                Text(
                                  formatRupiah(ord.totalAmount),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w900,
                                    fontSize: 16,
                                    color: Color(0xFFEE4D2D),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                if (ord.status == 'Sedang Dikemas') ...[
                                  OutlinedButton(
                                    onPressed: () => _cancelOrder(ord),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: Colors.red,
                                      side: const BorderSide(color: Colors.red),
                                    ),
                                    child: const Text('Batalkan'),
                                  ),
                                  const SizedBox(width: 8),
                                  ElevatedButton(
                                    onPressed: () {
                                      setState(() =>
                                          ord.status = 'Dalam Pengiriman');
                                      _showSnack(
                                          'Paket ${ord.orderId} sedang dalam perjalanan!');
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.blue.shade700,
                                      foregroundColor: Colors.white,
                                    ),
                                    child: const Text('Kirim / Lacak Paket'),
                                  ),
                                ] else if (ord.status ==
                                    'Dalam Pengiriman') ...[
                                  ElevatedButton(
                                    onPressed: () {
                                      setState(() => ord.status = 'Selesai');
                                      _showSnack(
                                          'Pesanan diterima! Terima kasih sudah belanja di ModisMart.',
                                          bg: Colors.green.shade700);
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFFEE4D2D),
                                      foregroundColor: Colors.white,
                                    ),
                                    child: const Text('Pesanan Diterima'),
                                  ),
                                ] else if (ord.status == 'Selesai') ...[
                                  if (!ord.isReviewed)
                                    OutlinedButton(
                                      onPressed: () => _openReviewDialog(ord),
                                      child: const Text('Beri Nilai'),
                                    ),
                                  const SizedBox(width: 8),
                                  ElevatedButton(
                                    onPressed: () => _buyAgain(ord),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFFEE4D2D),
                                      foregroundColor: Colors.white,
                                    ),
                                    child: const Text('Beli Lagi'),
                                  ),
                                ] else ...[
                                  ElevatedButton(
                                    onPressed: () => _buyAgain(ord),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFFEE4D2D),
                                      foregroundColor: Colors.white,
                                    ),
                                    child: const Text('Beli Lagi'),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  void _cancelOrder(OrderRecord ord) {
    setState(() {
      ord.status = 'Dibatalkan';
      for (final item in ord.items) {
        final idx = _products.indexWhere((p) => p.id == item.productId);
        if (idx != -1) {
          _products[idx].stock += item.qty;
          _products[idx].soldCount =
              (_products[idx].soldCount - item.qty).clamp(0, 999999);
        }
      }
    });
    _showSnack('Pesanan ${ord.orderId} dibatalkan dan stok dikembalikan.');
  }

  void _buyAgain(OrderRecord ord) {
    for (final item in ord.items) {
      final idx = _products.indexWhere((p) => p.id == item.productId);
      if (idx != -1 && _products[idx].stock > 0) {
        _addToCart(_products[idx], chosenSize: item.variant, silent: true);
      }
    }
    _openCartSheet();
  }

  void _openReviewDialog(OrderRecord ord) {
    int stars = 5;
    final commentCtrl = TextEditingController(
        text: 'Produk sesuai deskripsi, bahan bagus, pengiriman cepat!');

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setReviewState) => AlertDialog(
          title: const Text('Beri Penilaian Produk'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (i) {
                  final starVal = i + 1;
                  return IconButton(
                    onPressed: () => setReviewState(() => stars = starVal),
                    icon: Icon(
                      starVal <= stars ? Icons.star : Icons.star_border,
                      color: Colors.amber,
                      size: 30,
                    ),
                  );
                }),
              ),
              TextField(
                controller: commentCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Ulasan Anda',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  ord.isReviewed = true;
                  for (final item in ord.items) {
                    _reviewsByProduct
                        .putIfAbsent(item.productId, () => [])
                        .insert(
                          0,
                          ProductReview(
                            userName: widget.user.username,
                            stars: stars,
                            comment: commentCtrl.text.trim(),
                            date: 'Hari ini',
                            variant: item.variant,
                          ),
                        );
                    final pIdx =
                        _products.indexWhere((p) => p.id == item.productId);
                    if (pIdx != -1) {
                      final p = _products[pIdx];
                      final totalScore = p.rating * p.reviewCount + stars;
                      p.reviewCount += 1;
                      p.rating = double.parse(
                          (totalScore / p.reviewCount).toStringAsFixed(1));
                    }
                  }
                });
                Navigator.pop(ctx);
                _showSnack('Terima kasih atas penilaian Anda! ⭐',
                    bg: Colors.green.shade700);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFEE4D2D),
                foregroundColor: Colors.white,
              ),
              child: const Text('Kirim Penilaian'),
            ),
          ],
        ),
      ),
    );
  }

  // ===================================================================
  // TAB 3: PROFIL & TOKO SAYA
  // ===================================================================
  Widget _buildProfileTab() {
    final myProducts =
        _products.where((p) => p.sellerName == widget.user.name).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 540),
          child: Column(
            children: [
              Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20)),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 36,
                        backgroundColor: const Color(0xFFEE4D2D),
                        child: Text(
                          widget.user.name.isNotEmpty
                              ? widget.user.name.substring(0, 1).toUpperCase()
                              : 'M',
                          style: const TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        widget.user.name,
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '@${widget.user.username} • Member Gold ModisMart',
                        style:
                            const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.user.address,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: 11.5, color: Colors.grey.shade600),
                      ),
                      const Divider(height: 28),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildProfileStat('${_orders.length}', 'Transaksi'),
                          _buildProfileStat('$_totalCartQty', 'Keranjang'),
                          _buildProfileStat(
                              '${_favoriteIds.length}', 'Favorit'),
                          _buildProfileStat(
                              '${AppDataStore.vouchers.length}', 'Voucher'),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                child: Column(
                  children: [
                    ListTile(
                      leading:
                          const Icon(Icons.edit_outlined, color: Color(0xFFEE4D2D)),
                      title: const Text('Edit Profil & Alamat Pengiriman'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: _openEditProfileDialog,
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.favorite_outline,
                          color: Color(0xFFEE4D2D)),
                      title: Text('Produk Favorit (${_favoriteIds.length})'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: _openFavoritesSheet,
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.confirmation_number_outlined,
                          color: Color(0xFFEE4D2D)),
                      title: Text(
                          'Voucher Saya (${AppDataStore.vouchers.length} Aktif)'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: _openVouchersSheet,
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.storefront,
                          color: Color(0xFFEE4D2D)),
                      title: Text(
                          'Toko Saya (${myProducts.length} Produk Dijual)'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: _openMyStoreSheet,
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.add_business_outlined,
                          color: Color(0xFFEE4D2D)),
                      title: const Text('Jual Produk Baru'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: _openSellDialog,
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.receipt_long,
                          color: Color(0xFFEE4D2D)),
                      title: const Text('Riwayat Pesanan Saya'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => setState(() => _selectedNavIndex = 1),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.logout, color: Colors.red),
                      title: const Text('Keluar dari Akun',
                          style: TextStyle(color: Colors.red)),
                      onTap: () {
                        showDialog(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('Keluar dari ModisMart?'),
                            content: const Text(
                                'Anda harus login kembali untuk berbelanja.'),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx),
                                child: const Text('Batal'),
                              ),
                              ElevatedButton(
                                onPressed: () {
                                  Navigator.pop(ctx);
                                  Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(
                                        builder: (_) => const AuthScreen()),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red,
                                  foregroundColor: Colors.white,
                                ),
                                child: const Text('Keluar'),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openEditProfileDialog() {
    final nameCtrl = TextEditingController(text: widget.user.name);
    final phoneCtrl = TextEditingController(text: widget.user.phone);
    final addrCtrl = TextEditingController(text: widget.user.address);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Profil & Alamat'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Nama Lengkap'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: phoneCtrl,
              decoration: const InputDecoration(labelText: 'Nomor HP'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: addrCtrl,
              maxLines: 2,
              decoration: const InputDecoration(labelText: 'Alamat Pengiriman'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                if (nameCtrl.text.trim().isNotEmpty) {
                  widget.user.name = nameCtrl.text.trim();
                }
                widget.user.phone = phoneCtrl.text.trim();
                widget.user.address = addrCtrl.text.trim();
              });
              Navigator.pop(ctx);
              _showSnack('Profil berhasil diperbarui!');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEE4D2D),
              foregroundColor: Colors.white,
            ),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  void _openFavoritesSheet() {
    final favs = _products.where((p) => _favoriteIds.contains(p.id)).toList();
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Produk Favorit Saya',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const Divider(),
            if (favs.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(child: Text('Belum ada produk favorit.')),
              )
            else
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 320),
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: favs.length,
                  itemBuilder: (_, idx) {
                    final p = favs[idx];
                    return ListTile(
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: SizedBox(
                            width: 48,
                            height: 48,
                            child: buildProductVisual(p)),
                      ),
                      title: Text(p.title,
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                      subtitle: Text(formatRupiah(p.price),
                          style: const TextStyle(
                              color: Color(0xFFEE4D2D),
                              fontWeight: FontWeight.bold)),
                      trailing: IconButton(
                        icon: const Icon(Icons.add_shopping_cart,
                            color: Color(0xFFEE4D2D)),
                        onPressed: () {
                          Navigator.pop(ctx);
                          _addToCart(p);
                        },
                      ),
                      onTap: () {
                        Navigator.pop(ctx);
                        _showProductDetail(p);
                      },
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _openVouchersSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Voucher ModisMart Saya',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const Divider(),
            ...AppDataStore.vouchers.map((v) => Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Color(0xFFEE4D2D),
                      child: Icon(Icons.confirmation_number,
                          color: Colors.white),
                    ),
                    title: Text(v.title,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 13.5)),
                    subtitle: Text('${v.code} • ${v.subtitle}',
                        style: const TextStyle(fontSize: 11.5)),
                    trailing: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(ctx);
                        if (_cart.isEmpty) {
                          setState(() => _selectedNavIndex = 0);
                          _showSnack(
                              'Pilih produk dulu, lalu pakai voucher ${v.code} di keranjang!');
                        } else {
                          _openCartSheet(initialVoucher: v);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFEE4D2D),
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Pakai'),
                    ),
                  ),
                )),
          ],
        ),
      ),
    );
  }

  void _openMyStoreSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setStoreState) {
          final myProducts = _products
              .where((p) => p.sellerName == widget.user.name)
              .toList();
          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Toko Saya (Kelola Produk)',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    TextButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        _openSellDialog();
                      },
                      icon: const Icon(Icons.add),
                      label: const Text('Tambah'),
                    ),
                  ],
                ),
                const Divider(),
                if (myProducts.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 28),
                    child: Center(
                      child: Text(
                          'Anda belum menjual produk. Tap "Tambah" untuk mulai berjualan!'),
                    ),
                  )
                else
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 320),
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: myProducts.length,
                      itemBuilder: (_, idx) {
                        final p = myProducts[idx];
                        return ListTile(
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: SizedBox(
                              width: 46,
                              height: 46,
                              child: buildProductVisual(p),
                            ),
                          ),
                          title: Text(p.title,
                              maxLines: 1, overflow: TextOverflow.ellipsis),
                          subtitle: Text(
                              '${formatRupiah(p.price)} • Stok: ${p.stock}'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.add_box_outlined,
                                    color: Colors.green),
                                tooltip: 'Tambah Stok +5',
                                onPressed: () {
                                  setStoreState(() => p.stock += 5);
                                  setState(() {});
                                },
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline,
                                    color: Colors.red),
                                tooltip: 'Hapus Produk',
                                onPressed: () {
                                  setStoreState(() => _products
                                      .removeWhere((x) => x.id == p.id));
                                  setState(() {});
                                },
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildProfileStat(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w900,
            color: Color(0xFFEE4D2D),
          ),
        ),
        Text(label, style: const TextStyle(fontSize: 11.5, color: Colors.grey)),
      ],
    );
  }
}
