import 'package:flutter/material.dart';

void main() {
  runApp(const ModisMartApp());
}

class ModisMartApp extends StatelessWidget {
  const ModisMartApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ModisMart - Fashion & Accessories Marketplace',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFEE4D2D),
          primary: const Color(0xFFEE4D2D),
          secondary: const Color(0xFFFF7337),
        ),
        scaffoldBackgroundColor: const Color(0xFFF4F5F7),
        fontFamily: 'Roboto',
      ),
      home: const AuthScreen(),
    );
  }
}

// =====================================================================
// MODEL DATA PRODUK, KERANJANG & PESANAN
// =====================================================================
class Product {
  final int id;
  final String title;
  final String category;
  final String description;
  final int price;
  final int originalPrice;
  int stock;
  int soldCount;
  final List<String> sizes;
  final String location;
  final String sellerName;
  final String rating;
  final String badge;
  final bool freeShipping;
  final String imageUrl;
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
    required this.badge,
    required this.freeShipping,
    required this.imageUrl,
    required this.gradientColors,
    required this.icon,
  });
}

// Widget helper untuk menampilkan foto produk asli dengan fallback gradien & ikon
Widget buildProductVisual(
  Product prod, {
  double iconSize = 54,
  BoxFit fit = BoxFit.cover,
}) {
  return Container(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: prod.gradientColors,
      ),
    ),
    child: prod.imageUrl.isNotEmpty
        ? Image.network(
            prod.imageUrl,
            fit: fit,
            width: double.infinity,
            height: double.infinity,
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return Center(
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white.withValues(alpha: 0.85),
                ),
              );
            },
            errorBuilder: (context, error, stackTrace) {
              return Center(
                child: Icon(prod.icon, size: iconSize, color: Colors.white),
              );
            },
          )
        : Center(
            child: Icon(prod.icon, size: iconSize, color: Colors.white),
          ),
  );
}

class CartItem {
  final Product product;
  final String selectedSize;
  int qty;

  CartItem({
    required this.product,
    required this.selectedSize,
    this.qty = 1,
  });
}

class OrderRecord {
  final String orderId;
  final String date;
  final String paymentMethod;
  final String address;
  final String status;
  final int totalAmount;
  final List<String> itemSummaries;

  OrderRecord({
    required this.orderId,
    required this.date,
    required this.paymentMethod,
    required this.address,
    required this.status,
    required this.totalAmount,
    required this.itemSummaries,
  });
}

String formatRupiah(int amount) {
  final str = amount.toString();
  final buffer = StringBuffer();
  for (int i = 0; i < str.length; i++) {
    if (i > 0 && (str.length - i) % 3 == 0) {
      buffer.write('.');
    }
    buffer.write(str[i]);
  }
  return 'Rp $buffer';
}

// =====================================================================
// HALAMAN 1: LOGIN & REGISTER MODERN
// =====================================================================
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool isLoginMode = true;
  bool obscurePass = true;
  final _nameCtrl = TextEditingController();
  final _userCtrl = TextEditingController();
  final _passCtrl = TextEditingController();

  final Map<String, Map<String, String>> _users = {
    'demo': {'name': 'Rafi Pratama', 'password': '123'},
  };

  void _showSnack(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError ? Icons.error_outline : Icons.check_circle_outline,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: isError ? Colors.red.shade700 : const Color(0xFF1E293B),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _submitAuth() {
    final username = _userCtrl.text.trim().toLowerCase();
    final password = _passCtrl.text.trim();

    if (username.isEmpty || password.isEmpty) {
      _showSnack('Username dan password wajib diisi!', isError: true);
      return;
    }

    if (isLoginMode) {
      if (_users.containsKey(username) &&
          _users[username]!['password'] == password) {
        _enterMarketplace(_users[username]!['name']!, username);
      } else {
        _showSnack('Username atau password salah!', isError: true);
      }
    } else {
      final fullName = _nameCtrl.text.trim();
      if (fullName.isEmpty) {
        _showSnack('Nama lengkap wajib diisi!', isError: true);
        return;
      }
      if (_users.containsKey(username)) {
        _showSnack('Username sudah digunakan!', isError: true);
        return;
      }
      _users[username] = {'name': fullName, 'password': password};
      _showSnack('Akun berhasil dibuat! Silakan masuk.');
      setState(() => isLoginMode = true);
    }
  }

  void _enterMarketplace(String userName, String username) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) =>
            MarketplaceHomeScreen(userName: userName, username: username),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 820;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFD73211),
              Color(0xFFEE4D2D),
              Color(0xFFFF7A45),
            ],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 960),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (isWide) ...[
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(right: 40),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(30),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.local_fire_department,
                                      color: Colors.amber, size: 18),
                                  SizedBox(width: 6),
                                  Text(
                                    '12.12 MEGA FASHION SALE',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),
                            const Text(
                              'Tampil Gaya & Percaya Diri Setiap Hari.',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 38,
                                fontWeight: FontWeight.w900,
                                height: 1.15,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Temukan koleksi pakaian kekinian, jaket streetwear, jam tangan elegan, kacamata, topi, hingga tas & sneakers favoritmu dalam satu genggaman.',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.9),
                                fontSize: 15,
                                height: 1.5,
                              ),
                            ),
                            const SizedBox(height: 28),
                            Row(
                              children: [
                                _buildFeatureChip(
                                    Icons.verified_outlined, '100% Original'),
                                const SizedBox(width: 12),
                                _buildFeatureChip(
                                    Icons.local_shipping_outlined,
                                    'Gratis Ongkir'),
                                const SizedBox(width: 12),
                                _buildFeatureChip(
                                    Icons.payments_outlined, 'Bisa COD'),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Card(
                      elevation: 16,
                      shadowColor: Colors.black38,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(30),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFFEE4D2D),
                                    Color(0xFFFF7337)
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(18),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFFEE4D2D)
                                        .withValues(alpha: 0.35),
                                    blurRadius: 12,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.shopping_bag_rounded,
                                size: 36,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 14),
                            const Text(
                              'ModisMart',
                              style: TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFFEE4D2D),
                                letterSpacing: -0.5,
                              ),
                            ),
                            const Text(
                              'Fashion, Outfit & Accessories Store',
                              style:
                                  TextStyle(fontSize: 12.5, color: Colors.grey),
                            ),
                            const SizedBox(height: 22),
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.grey.shade100,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              padding: const EdgeInsets.all(4),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: () =>
                                          setState(() => isLoginMode = true),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 10),
                                        decoration: BoxDecoration(
                                          color: isLoginMode
                                              ? Colors.white
                                              : Colors.transparent,
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          boxShadow: isLoginMode
                                              ? [
                                                  const BoxShadow(
                                                    color: Colors.black12,
                                                    blurRadius: 4,
                                                  )
                                                ]
                                              : null,
                                        ),
                                        child: Text(
                                          'Masuk',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: isLoginMode
                                                ? const Color(0xFFEE4D2D)
                                                : Colors.grey.shade600,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: () =>
                                          setState(() => isLoginMode = false),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 10),
                                        decoration: BoxDecoration(
                                          color: !isLoginMode
                                              ? Colors.white
                                              : Colors.transparent,
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          boxShadow: !isLoginMode
                                              ? [
                                                  const BoxShadow(
                                                    color: Colors.black12,
                                                    blurRadius: 4,
                                                  )
                                                ]
                                              : null,
                                        ),
                                        child: Text(
                                          'Daftar Akun',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: !isLoginMode
                                                ? const Color(0xFFEE4D2D)
                                                : Colors.grey.shade600,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),
                            if (!isLoginMode) ...[
                              TextField(
                                controller: _nameCtrl,
                                decoration: InputDecoration(
                                  labelText: 'Nama Lengkap / Nama Toko',
                                  prefixIcon: const Icon(Icons.storefront),
                                  filled: true,
                                  fillColor: Colors.grey.shade50,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 14),
                            ],
                            TextField(
                              controller: _userCtrl,
                              decoration: InputDecoration(
                                labelText: 'Username',
                                prefixIcon: const Icon(Icons.person_outline),
                                filled: true,
                                fillColor: Colors.grey.shade50,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            TextField(
                              controller: _passCtrl,
                              obscureText: obscurePass,
                              decoration: InputDecoration(
                                labelText: 'Password',
                                prefixIcon: const Icon(Icons.lock_outline),
                                suffixIcon: IconButton(
                                  icon: Icon(obscurePass
                                      ? Icons.visibility_off
                                      : Icons.visibility),
                                  onPressed: () => setState(
                                      () => obscurePass = !obscurePass),
                                ),
                                filled: true,
                                fillColor: Colors.grey.shade50,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                            SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: ElevatedButton(
                                onPressed: _submitAuth,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFEE4D2D),
                                  foregroundColor: Colors.white,
                                  elevation: 3,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: Text(
                                  isLoginMode
                                      ? 'MASUK SEKARANG'
                                      : 'DAFTAR & BELANJA',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            const Row(
                              children: [
                                Expanded(child: Divider()),
                                Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 10),
                                  child: Text('atau coba langsung',
                                      style: TextStyle(
                                          fontSize: 11, color: Colors.grey)),
                                ),
                                Expanded(child: Divider()),
                              ],
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              height: 44,
                              child: OutlinedButton.icon(
                                onPressed: () => _enterMarketplace(
                                    'Rafi Pratama (Demo)', 'demo'),
                                icon: const Icon(Icons.bolt, size: 20),
                                label:
                                    const Text('Masuk Cepat dengan Akun Demo'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: const Color(0xFFEE4D2D),
                                  side: const BorderSide(
                                      color: Color(0xFFEE4D2D), width: 1.5),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 16),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// =====================================================================
// HALAMAN 2: MARKETPLACE UTAMA LENGKAP
// =====================================================================
class MarketplaceHomeScreen extends StatefulWidget {
  final String userName;
  final String username;
  const MarketplaceHomeScreen({
    super.key,
    required this.userName,
    required this.username,
  });

  @override
  State<MarketplaceHomeScreen> createState() => _MarketplaceHomeScreenState();
}

class _MarketplaceHomeScreenState extends State<MarketplaceHomeScreen> {
  String _selectedCategory = 'Semua';
  String _searchKeyword = '';
  int _selectedNavIndex = 0; // 0 = Beranda, 1 = Pesanan Saya, 2 = Profil Saya

  final List<Map<String, dynamic>> _categoryItems = [
    {'name': 'Semua', 'icon': Icons.grid_view_rounded, 'color': 0xFFEE4D2D},
    {'name': 'Baju & Atasan', 'icon': Icons.checkroom, 'color': 0xFFE11D48},
    {'name': 'Jaket & Celana', 'icon': Icons.layers, 'color': 0xFFD97706},
    {'name': 'Jam & Perhiasan', 'icon': Icons.watch, 'color': 0xFF7C3AED},
    {'name': 'Topi & Kacamata', 'icon': Icons.face, 'color': 0xFF0284C7},
    {'name': 'Tas & Sepatu', 'icon': Icons.work_outline, 'color': 0xFF059669},
  ];

  final List<Product> _products = [
    Product(
      id: 1,
      title: 'Kaos Oversized Boxy Heavyweight Cotton 24s',
      category: 'Baju & Atasan',
      description:
          'Bahan 100% Cotton Combed 24s tebal, adem, menyerap keringat dengan potongan boxy modern yang cocok untuk kuliah maupun hangout.',
      price: 59000,
      originalPrice: 129000,
      stock: 18,
      soldCount: 1420,
      sizes: ['M', 'L', 'XL'],
      location: 'Kota Bandung',
      sellerName: 'Distro Lokal Official',
      rating: '4.9',
      badge: 'Mall',
      freeShipping: true,
      imageUrl:
          'https://images.unsplash.com/photo-1521572163474-6864f9cf17ab?auto=format&fit=crop&w=600&q=80',
      gradientColors: [const Color(0xFFFF512F), const Color(0xFFDD2476)],
      icon: Icons.checkroom,
    ),
    Product(
      id: 2,
      title: 'Jam Tangan Chronograph Kulit Klasik Waterproof',
      category: 'Jam & Perhiasan',
      description:
          'Desain elegan minimalis dengan strap kulit sintetis premium tahan air ringan (3 ATM) dan mesin quartz presisi tinggi.',
      price: 89000,
      originalPrice: 220000,
      stock: 11,
      soldCount: 830,
      sizes: ['Coklat', 'Hitam'],
      location: 'Jakarta Barat',
      sellerName: 'ChronoWatch Official',
      rating: '4.9',
      badge: 'Star+',
      freeShipping: true,
      imageUrl:
          'https://images.unsplash.com/photo-1524592094714-0f0654e20314?auto=format&fit=crop&w=600&q=80',
      gradientColors: [const Color(0xFF4F46E5), const Color(0xFF7C3AED)],
      icon: Icons.watch,
    ),
    Product(
      id: 3,
      title: 'Kemeja Flanel Tartan Kotak-Kotak Lengan Panjang',
      category: 'Baju & Atasan',
      description:
          'Kemeja flanel lembut dengan motif kotak-kotak timeless, nyaman dipakai sebagai outer maupun kemeja kasual harian.',
      price: 85000,
      originalPrice: 175000,
      stock: 9,
      soldCount: 615,
      sizes: ['M', 'L', 'XL'],
      location: 'Kota Malang',
      sellerName: 'Outfit Kampus ID',
      rating: '4.8',
      badge: 'Star Seller',
      freeShipping: true,
      imageUrl:
          'https://images.unsplash.com/photo-1596755094514-f87e34085b2c?auto=format&fit=crop&w=600&q=80',
      gradientColors: [const Color(0xFFEA580C), const Color(0xFFF59E0B)],
      icon: Icons.checkroom,
    ),
    Product(
      id: 4,
      title: 'Topi Baseball Cap Polo Bordir Katun Twill',
      category: 'Topi & Kacamata',
      description:
          'Topi kasual berbahan katun twill tebal dengan pengait besi belakang yang dapat disesuaikan ukuran lingkar kepala.',
      price: 35000,
      originalPrice: 80000,
      stock: 25,
      soldCount: 2190,
      sizes: ['Hitam', 'Cream', 'Navy'],
      location: 'Kota Surabaya',
      sellerName: 'Headwear Studio',
      rating: '4.9',
      badge: 'Terlaris',
      freeShipping: false,
      imageUrl:
          'https://images.unsplash.com/photo-1588850561407-ed78c282e89b?auto=format&fit=crop&w=600&q=80',
      gradientColors: [const Color(0xFF0284C7), const Color(0xFF2563EB)],
      icon: Icons.face,
    ),
    Product(
      id: 5,
      title: 'Hoodie Zipper Fleece Tebal Streetwear Unisex',
      category: 'Jaket & Celana',
      description:
          'Jaket hoodie berbahan cotton fleece 280gsm yang hangat, lembut di bagian dalam, dilengkapi resleting besi YKK.',
      price: 119000,
      originalPrice: 250000,
      stock: 7,
      soldCount: 540,
      sizes: ['L', 'XL'],
      location: 'Kota Bandung',
      sellerName: 'Bandung Apparel',
      rating: '5.0',
      badge: 'Mall',
      freeShipping: true,
      imageUrl:
          'https://images.unsplash.com/photo-1556821840-3a63f95609a7?auto=format&fit=crop&w=600&q=80',
      gradientColors: [const Color(0xFFD97706), const Color(0xFFB45309)],
      icon: Icons.layers,
    ),
    Product(
      id: 6,
      title: 'Tas Selempang Sling Bag Waterproof + Slot Tablet',
      category: 'Tas & Sepatu',
      description:
          'Tas selempang ringkas anti percikan air dengan kompartemen luas untuk menyimpan dompet, powerbank, dan buku catatan.',
      price: 68000,
      originalPrice: 150000,
      stock: 14,
      soldCount: 912,
      sizes: ['Hitam', 'Abu-Abu'],
      location: 'Yogyakarta',
      sellerName: 'UrbanBag Official',
      rating: '4.9',
      badge: 'Star Seller',
      freeShipping: true,
      imageUrl:
          'https://images.unsplash.com/photo-1548036328-c9fa89d128fa?auto=format&fit=crop&w=600&q=80',
      gradientColors: [const Color(0xFF059669), const Color(0xFF0D9488)],
      icon: Icons.work,
    ),
    Product(
      id: 7,
      title: 'Kacamata Anti Radiasi Blueray Frame Korea',
      category: 'Topi & Kacamata',
      description:
          'Melindungi mata dari sinar biru layar laptop dan smartphone saat mengerjakan tugas kuliah, ringan dan stylish.',
      price: 29000,
      originalPrice: 75000,
      stock: 30,
      soldCount: 1850,
      sizes: ['Hitam Matte', 'Transparan'],
      location: 'Tangerang',
      sellerName: 'Optik Gaya Modern',
      rating: '4.8',
      badge: 'Star+',
      freeShipping: false,
      imageUrl:
          'https://images.unsplash.com/photo-1511499767150-a48a237f0083?auto=format&fit=crop&w=600&q=80',
      gradientColors: [const Color(0xFF0891B2), const Color(0xFF0284C7)],
      icon: Icons.visibility,
    ),
    Product(
      id: 8,
      title: 'Celana Cargo Loose Fit Twill Stretch Premium',
      category: 'Jaket & Celana',
      description:
          'Celana panjang model loose fit dengan 6 saku fungsional dan bahan katun twill stretch yang bebas bergerak.',
      price: 98000,
      originalPrice: 195000,
      stock: 12,
      soldCount: 740,
      sizes: ['30', '32', '34'],
      location: 'Kota Bandung',
      sellerName: 'Denim & Cargo ID',
      rating: '4.9',
      badge: 'Mall',
      freeShipping: true,
      imageUrl:
          'https://images.unsplash.com/photo-1624378439575-d8705ad7ae80?auto=format&fit=crop&w=600&q=80',
      gradientColors: [const Color(0xFF475569), const Color(0xFF1E293B)],
      icon: Icons.straighten,
    ),
  ];

  final List<CartItem> _cart = [];
  final List<OrderRecord> _orders = [
    OrderRecord(
      orderId: 'MDM-20261211-01',
      date: '11 Des 2026 • 10:15 WIB',
      paymentMethod: 'ShopeePay / QRIS Instan',
      address: 'Jl. Veteran No. 12, Kos Mahasiswa, Malang',
      status: 'Sedang Dikemas',
      totalAmount: 94000,
      itemSummaries: [
        'Kaos Oversized Boxy (Varian: L) x1 — Rp 59.000',
        'Topi Baseball Cap Polo (Varian: Hitam) x1 — Rp 35.000',
      ],
    ),
  ];

  int get _totalCartQty => _cart.fold<int>(0, (sum, item) => sum + item.qty);

  void _addToCart(Product product, {String? chosenSize}) {
    if (product.stock <= 0) return;
    final size = chosenSize ?? product.sizes.first;
    setState(() {
      final index = _cart.indexWhere(
          (c) => c.product.id == product.id && c.selectedSize == size);
      if (index != -1) {
        if (_cart[index].qty < product.stock) {
          _cart[index].qty++;
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('Sudah mencapai batas maksimal stok!')),
          );
          return;
        }
      } else {
        _cart.add(CartItem(product: product, selectedSize: size));
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('+1 "${product.title}" ($size) masuk keranjang!'),
        duration: const Duration(seconds: 1),
        backgroundColor: const Color(0xFF1E293B),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // Modal Detail Produk saat kartu diklik
  void _showProductDetail(Product prod) {
    String selectedSize = prod.sizes.first;
    final discount =
        (((prod.originalPrice - prod.price) / prod.originalPrice) * 100)
            .round();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDetailState) {
          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: SizedBox(
                    height: 185,
                    width: double.infinity,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        buildProductVisual(prod, iconSize: 70),
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.black.withValues(alpha: 0.35),
                                Colors.transparent,
                                Colors.black.withValues(alpha: 0.25),
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          top: 12,
                          left: 12,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.black54,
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
                        Positioned(
                          top: 12,
                          right: 12,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.amber,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'HEMAT $discount%',
                              style: const TextStyle(
                                  color: Colors.black87,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w900),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Text(
                      formatRupiah(prod.price),
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFFEE4D2D),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      formatRupiah(prod.originalPrice),
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.grey,
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  prod.title,
                  style: const TextStyle(
                      fontSize: 17, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.star, color: Colors.amber, size: 16),
                    Text(' ${prod.rating}  •  ${prod.soldCount} Terjual  •  ',
                        style: const TextStyle(fontSize: 12)),
                    Icon(Icons.store, size: 15, color: Colors.grey.shade600),
                    Text(' ${prod.sellerName} (${prod.location})',
                        style: TextStyle(
                            fontSize: 12, color: Colors.grey.shade700)),
                  ],
                ),
                const Divider(height: 24),
                const Text(
                  'Deskripsi Produk',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
                const SizedBox(height: 4),
                Text(
                  prod.description,
                  style: TextStyle(
                      fontSize: 12.5,
                      color: Colors.grey.shade700,
                      height: 1.4),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Pilih Ukuran / Varian:',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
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
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: prod.stock > 0
                        ? () {
                            Navigator.pop(ctx);
                            _addToCart(prod, chosenSize: selectedSize);
                          }
                        : null,
                    icon: const Icon(Icons.add_shopping_cart),
                    label: Text(
                      prod.stock > 0
                          ? 'TAMBAH KE KERANJANG (Sisa ${prod.stock})'
                          : 'STOK HABIS',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFEE4D2D),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _openCartSheet() {
    String selectedPayment = 'ShopeePay / QRIS Instan';
    bool usePromoVoucher = true;
    final addressCtrl =
        TextEditingController(text: 'Jl. Veteran No. 12, Kos Mahasiswa, Malang');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final subtotal = _cart.fold<int>(
              0,
              (sum, item) => sum + (item.product.price * item.qty),
            );
            final voucherDiscount =
                (usePromoVoucher && subtotal >= 50000) ? 10000 : 0;
            final finalTotal = subtotal - voucherDiscount;

            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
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
                            'Keranjang Belanja',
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
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 210),
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: _cart.length,
                        separatorBuilder: (_, __) => const Divider(),
                        itemBuilder: (_, idx) {
                          final item = _cart[idx];
                          return Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: SizedBox(
                                  width: 48,
                                  height: 48,
                                  child: buildProductVisual(item.product,
                                      iconSize: 22),
                                ),
                              ),
                              const SizedBox(width: 10),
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
                                          fontSize: 13),
                                    ),
                                    Text(
                                      'Varian: ${item.selectedSize} • ${formatRupiah(item.product.price)}',
                                      style: const TextStyle(
                                          color: Color(0xFFEE4D2D),
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600),
                                    ),
                                  ],
                                ),
                              ),
                              Row(
                                children: [
                                  IconButton(
                                    icon:
                                        const Icon(Icons.remove_circle_outline),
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
                                  Text('${item.qty}',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold)),
                                  IconButton(
                                    icon: const Icon(Icons.add_circle_outline),
                                    onPressed: () {
                                      if (item.qty < item.product.stock) {
                                        setModalState(() => item.qty++);
                                        setState(() {});
                                      }
                                    },
                                  ),
                                ],
                              )
                            ],
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Gunakan Voucher MODIS10K (Potongan Rp 10.000)',
                        style: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                      subtitle: const Text('Min. belanja Rp 50.000',
                          style: TextStyle(fontSize: 11)),
                      value: usePromoVoucher,
                      activeColor: const Color(0xFFEE4D2D),
                      onChanged: (v) =>
                          setModalState(() => usePromoVoucher = v),
                    ),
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
                      ],
                      onChanged: (val) {
                        if (val != null) selectedPayment = val;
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total Pembayaran:',
                            style: TextStyle(fontWeight: FontWeight.w600)),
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
                        onPressed: () {
                          final summaries = <String>[];
                          for (final c in _cart) {
                            c.product.stock -= c.qty;
                            c.product.soldCount += c.qty;
                            summaries.add(
                              '${c.product.title} (${c.selectedSize}) x${c.qty} — ${formatRupiah(c.product.price * c.qty)}',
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
                                address: addressCtrl.text,
                                status: 'Sedang Dikemas',
                                totalAmount: finalTotal,
                                itemSummaries: summaries,
                              ),
                            );
                            _cart.clear();
                            _selectedNavIndex = 1;
                          });
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                  'Checkout berhasil! Pesananmu sedang diproses 🎉'),
                              backgroundColor: Colors.green,
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFEE4D2D),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'CHECKOUT SEKARANG',
                          style: TextStyle(fontWeight: FontWeight.bold),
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

  void _openSellDialog() {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController(
        text: 'Produk fashion berkualitas tinggi dengan bahan nyaman dipakai.');
    final imageCtrl = TextEditingController();
    final priceCtrl = TextEditingController(text: '65000');
    final origPriceCtrl = TextEditingController(text: '150000');
    final stockCtrl = TextEditingController(text: '10');
    final variantCtrl = TextEditingController(text: 'L');
    String chosenCat = 'Baju & Atasan';

    final Map<String, String> defaultCategoryImages = {
      'Baju & Atasan':
          'https://images.unsplash.com/photo-1576566588028-4147f3842f27?auto=format&fit=crop&w=600&q=80',
      'Jaket & Celana':
          'https://images.unsplash.com/photo-1591047139829-d91aecb6caea?auto=format&fit=crop&w=600&q=80',
      'Jam & Perhiasan':
          'https://images.unsplash.com/photo-1523275335684-37898b6baf30?auto=format&fit=crop&w=600&q=80',
      'Topi & Kacamata':
          'https://images.unsplash.com/photo-1572635196237-14b3f281503f?auto=format&fit=crop&w=600&q=80',
      'Tas & Sepatu':
          'https://images.unsplash.com/photo-1542291026-7eec264c27ff?auto=format&fit=crop&w=600&q=80',
    };

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Seller Centre — Jual Produk Baru'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(labelText: 'Nama Produk'),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: chosenCat,
                items: _categoryItems
                    .where((c) => c['name'] != 'Semua')
                    .map((c) => DropdownMenuItem<String>(
                        value: c['name'], child: Text(c['name'])))
                    .toList(),
                onChanged: (v) {
                  if (v != null) chosenCat = v;
                },
                decoration: const InputDecoration(labelText: 'Kategori'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: origPriceCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Harga Normal (Rp)'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: priceCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Harga Promo (Rp)'),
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
                decoration: const InputDecoration(labelText: 'Varian Utama'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: imageCtrl,
                decoration: const InputDecoration(
                  labelText: 'URL Foto Produk (Opsional)',
                  hintText: 'Kosongkan untuk foto otomatis sesuai kategori',
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: descCtrl,
                decoration: const InputDecoration(labelText: 'Deskripsi Singkat'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              if (titleCtrl.text.trim().isEmpty) return;
              final chosenImg = imageCtrl.text.trim().isNotEmpty
                  ? imageCtrl.text.trim()
                  : (defaultCategoryImages[chosenCat] ?? '');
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
                    sizes: [variantCtrl.text.trim()],
                    location: 'Kota Malang',
                    sellerName: widget.userName,
                    rating: '5.0',
                    badge: 'Produk Baru',
                    freeShipping: true,
                    imageUrl: chosenImg,
                    gradientColors: [
                      const Color(0xFFEE4D2D),
                      const Color(0xFFFF7337)
                    ],
                    icon: Icons.shopping_bag,
                  ),
                );
              });
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEE4D2D),
              foregroundColor: Colors.white,
            ),
            child: const Text('Tampilkan di Etalase'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredProducts = _products.where((p) {
      final matchCat =
          _selectedCategory == 'Semua' || p.category == _selectedCategory;
      final matchSearch =
          p.title.toLowerCase().contains(_searchKeyword.toLowerCase()) ||
              p.category.toLowerCase().contains(_searchKeyword.toLowerCase()) ||
              p.sellerName.toLowerCase().contains(_searchKeyword.toLowerCase());
      return matchCat && matchSearch;
    }).toList();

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
            const SizedBox(width: 10),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('ModisMart',
                    style:
                        TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
                Text('Fashion & Accessories',
                    style: TextStyle(fontSize: 10, color: Colors.white70)),
              ],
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
          IconButton(
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const AuthScreen()),
              );
            },
            tooltip: 'Keluar',
            icon: const Icon(Icons.logout),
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

  Widget _buildHomeTab(List<Product> filteredProducts) {
    return CustomScrollView(
      slivers: [
        // Search Bar Header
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
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
            child: Column(
              children: [
                TextField(
                  onChanged: (val) => setState(() => _searchKeyword = val),
                  decoration: InputDecoration(
                    hintText:
                        'Cari kaos boxy, jam tangan, kemeja flanel, topi...',
                    hintStyle:
                        TextStyle(color: Colors.grey.shade500, fontSize: 13),
                    prefixIcon:
                        const Icon(Icons.search, color: Color(0xFFEE4D2D)),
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
                // Hero Promo Banner
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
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
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: Colors.amber,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text(
                                'FLASH SALE HARI INI',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.black87,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Diskon Outfit & Aksesoris s/d 60%',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Pakai voucher MODIS10K + Gratis Ongkir!',
                              style: TextStyle(
                                  color: Colors.white70, fontSize: 11.5),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEE4D2D),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(Icons.local_offer_rounded,
                            color: Colors.white, size: 34),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        // Kategori Ikon Horizontal
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Kategori Pilihan',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 84,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _categoryItems.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 10),
                    itemBuilder: (_, idx) {
                      final item = _categoryItems[idx];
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
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.03),
                                blurRadius: 6,
                              ),
                            ],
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

        // Header Rekomendasi
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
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

        // Grid Produk
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 250,
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
              childAspectRatio: 0.62,
            ),
            delegate: SliverChildBuilderDelegate(
              (_, idx) {
                final prod = filteredProducts[idx];
                final discount =
                    (((prod.originalPrice - prod.price) / prod.originalPrice) *
                            100)
                        .round();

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
                          height: 145,
                          width: double.infinity,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              buildProductVisual(prod, iconSize: 54),
                              // Lapisan gradien halus agar badge tetap terbaca jelas di atas foto
                              Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Colors.black.withValues(alpha: 0.30),
                                      Colors.transparent,
                                      Colors.black.withValues(alpha: 0.25),
                                    ],
                                  ),
                                ),
                              ),
                              Positioned(
                                top: 10,
                                left: 10,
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
                              Positioned(
                                top: 10,
                                right: 10,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 7, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: Colors.amber,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    '-$discount%',
                                    style: const TextStyle(
                                        color: Colors.black87,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w900),
                                  ),
                                ),
                              ),
                              if (prod.freeShipping)
                                Positioned(
                                  bottom: 8,
                                  left: 10,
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
                            padding: const EdgeInsets.all(11),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      formatRupiah(prod.originalPrice),
                                      style: const TextStyle(
                                        fontSize: 10.5,
                                        color: Colors.grey,
                                        decoration: TextDecoration.lineThrough,
                                      ),
                                    ),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          formatRupiah(prod.price),
                                          style: const TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w900,
                                            color: Color(0xFFEE4D2D),
                                          ),
                                        ),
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
                                          '⭐ ${prod.rating}',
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

  Widget _buildOrdersTab() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _orders.length,
      itemBuilder: (_, idx) {
        final ord = _orders[idx];
        return Card(
          margin: const EdgeInsets.only(bottom: 14),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
                            color: Colors.green.shade50,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            ord.status,
                            style: TextStyle(
                              color: Colors.green.shade700,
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
                        style:
                            const TextStyle(fontSize: 11, color: Colors.grey)),
                  ],
                ),
                const Divider(height: 20),
                ...ord.itemSummaries.map((s) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Text('• $s',
                          style: const TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w500)),
                    )),
                const Divider(height: 20),
                Text('Metode Bayar: ${ord.paymentMethod}',
                    style: const TextStyle(fontSize: 12)),
                Text('Alamat Kirim: ${ord.address}',
                    style: const TextStyle(fontSize: 11.5, color: Colors.grey)),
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
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildProfileTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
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
                          widget.userName.substring(0, 1).toUpperCase(),
                          style: const TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        widget.userName,
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '@${widget.username} • Member Gold ModisMart',
                        style:
                            const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      const Divider(height: 28),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildProfileStat('${_orders.length}', 'Transaksi'),
                          _buildProfileStat('$_totalCartQty', 'Di Keranjang'),
                          _buildProfileStat('3', 'Voucher Aktif'),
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
                      leading: const Icon(Icons.storefront,
                          color: Color(0xFFEE4D2D)),
                      title: const Text('Buka Toko / Jual Produk Baru'),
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
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (_) => const AuthScreen()),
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

  Widget _buildProfileStat(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w900,
            color: Color(0xFFEE4D2D),
          ),
        ),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }
}