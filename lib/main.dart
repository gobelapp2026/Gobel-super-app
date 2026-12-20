import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const GoBelApp());
}

const Color gobelGreen = Color(0xFF087F5B);
const Color gobelDark = Color(0xFF07543F);

class Food {
  Food({
    required this.id,
    required this.name,
    required this.category,
    required this.hotel,
    required this.price,
    required this.image,
    this.description = '',
    this.isVeg = true,
    this.available = true,
  });

  final String id, name, category, hotel, image, description;
  final double price;
  final bool isVeg;
  bool available;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'category': category,
        'hotel': hotel,
        'price': price,
        'image': image,
        'description': description,
        'isVeg': isVeg,
        'available': available,
      };

  factory Food.fromJson(Map<String, dynamic> j) => Food(
        id: j['id'] ?? '',
        name: j['name'] ?? '',
        category: j['category'] ?? 'All',
        hotel: j['hotel'] ?? 'GoBel Kitchen',
        price: (j['price'] as num?)?.toDouble() ?? 0,
        image: j['image'] ?? '',
        description: j['description'] ?? '',
        isVeg: j['isVeg'] ?? true,
        available: j['available'] ?? true,
      );
}

class CartLine {
  CartLine(this.food, this.qty);
  Food food;
  int qty;
}

class GoBelApp extends StatefulWidget {
  const GoBelApp({super.key});
  @override
  State<GoBelApp> createState() => _GoBelAppState();
}

class _GoBelAppState extends State<GoBelApp> {
  bool darkMode = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'GoBel Food',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: gobelGreen),
        scaffoldBackgroundColor: const Color(0xFFF7F9F7),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: gobelDark,
          elevation: 0,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 1,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: gobelGreen,
          brightness: Brightness.dark,
        ),
      ),
      themeMode: darkMode ? ThemeMode.dark : ThemeMode.light,
      home: FoodShell(
        darkMode: darkMode,
        onThemeChanged: (v) => setState(() => darkMode = v),
      ),
    );
  }
}

class FoodShell extends StatefulWidget {
  const FoodShell({
    super.key,
    required this.darkMode,
    required this.onThemeChanged,
  });
  final bool darkMode;
  final ValueChanged<bool> onThemeChanged;

  @override
  State<FoodShell> createState() => _FoodShellState();
}

class _FoodShellState extends State<FoodShell> {
  int tab = 0;
  bool loading = true;
  String customerName = 'GoBel Customer';
  String address = 'Select delivery address';
  final List<Food> foods = [];
  final Map<String, int> cart = {};
  final Set<String> favorites = {};
  final List<Map<String, dynamic>> orders = [];

  final List<Food> starterFoods = [
    Food(id: 'f1', name: 'Masala Dosa', category: 'Breakfast', hotel: 'Udupi Garden', price: 60, image: 'https://images.unsplash.com/photo-1630383249896-424e482df921?w=900', description: 'Crispy dosa served with chutney and sambar.'),
    Food(id: 'f2', name: 'Idli Vada', category: 'Breakfast', hotel: 'Udupi Garden', price: 45, image: 'https://images.unsplash.com/photo-1589301760014-d929f3979dbc?w=900', description: 'Soft idli and vada with fresh chutney.'),
    Food(id: 'f3', name: 'Veg Meals', category: 'Lunch', hotel: 'Green Leaf Hotel', price: 110, image: 'https://images.unsplash.com/photo-1547592180-85f173990554?w=900', description: 'Homestyle vegetarian meals.'),
    Food(id: 'f4', name: 'Paneer Biryani', category: 'Biryani', hotel: 'Spice Hub', price: 150, image: 'https://images.unsplash.com/photo-1563379091339-03246963d96c?w=900', description: 'Aromatic rice with paneer and spices.'),
    Food(id: 'f5', name: 'Chicken Biryani', category: 'Biryani', hotel: 'Spice Hub', price: 180, image: 'https://images.unsplash.com/photo-1563379091339-03246963d96c?w=900', description: 'Flavourful biryani with chicken.'),
    Food(id: 'f6', name: 'Veg Fried Rice', category: 'Chinese', hotel: 'Wok Express', price: 100, image: 'https://images.unsplash.com/photo-1603133872878-684f208fb84b?w=900', description: 'Wok-tossed rice with vegetables.'),
    Food(id: 'f7', name: 'French Fries', category: 'Snacks', hotel: 'Cafe Corner', price: 80, image: 'https://images.unsplash.com/photo-1573080496219-bb080dd4f877?w=900', description: 'Golden crispy fries.'),
    Food(id: 'f8', name: 'Cold Coffee', category: 'Drinks', hotel: 'Cafe Corner', price: 90, image: 'https://images.unsplash.com/photo-1461023058943-07fcbe16d735?w=900', description: 'Chilled coffee.'),
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    final rawFoods = p.getString('gobel_foods_v1');
    if (rawFoods == null) {
      foods.addAll(starterFoods);
    } else {
      try {
        foods.addAll((jsonDecode(rawFoods) as List).map((e) => Food.fromJson(e)));
      } catch (_) {
        foods.addAll(starterFoods);
      }
    }
    customerName = p.getString('gobel_customer_name') ?? customerName;
    address = p.getString('gobel_address') ?? address;
    final rawCart = p.getString('gobel_cart_v1');
    if (rawCart != null) {
      try {
        final m = jsonDecode(rawCart) as Map<String, dynamic>;
        m.forEach((k, v) => cart[k] = (v as num).toInt());
      } catch (_) {}
    }
    final rawFav = p.getStringList('gobel_favorites') ?? [];
    favorites.addAll(rawFav);
    final rawOrders = p.getString('gobel_orders_v1');
    if (rawOrders != null) {
      try {
        orders.addAll((jsonDecode(rawOrders) as List).cast<Map<String, dynamic>>());
      } catch (_) {}
    }
    if (mounted) setState(() => loading = false);
  }

  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    await p.setString('gobel_foods_v1', jsonEncode(foods.map((e) => e.toJson()).toList()));
    await p.setString('gobel_cart_v1', jsonEncode(cart));
    await p.setStringList('gobel_favorites', favorites.toList());
    await p.setString('gobel_orders_v1', jsonEncode(orders));
    await p.setString('gobel_customer_name', customerName);
    await p.setString('gobel_address', address);
  }

  int get cartCount => cart.values.fold(0, (a, b) => a + b);
  double get subtotal => cart.entries.fold(0, (sum, e) {
        final f = foods.where((x) => x.id == e.key).firstOrNull;
        return sum + (f == null ? 0 : f.price * e.value);
      });
  double get deliveryFee => cart.isEmpty ? 0 : (subtotal >= 299 ? 0 : 20);
  double get discount => subtotal >= 199 ? subtotal * 0.10 : 0;
  double get total => subtotal + deliveryFee - discount;

  void add(Food f) {
    setState(() => cart[f.id] = (cart[f.id] ?? 0) + 1);
    _save();
  }

  void minus(Food f) {
    setState(() {
      final n = (cart[f.id] ?? 0) - 1;
      if (n <= 0) {
        cart.remove(f.id);
      } else {
        cart[f.id] = n;
      }
    });
    _save();
  }

  void toggleFavorite(Food f) {
    setState(() {
      if (!favorites.add(f.id)) favorites.remove(f.id);
    });
    _save();
  }

  void showFood(Food f) {
    Navigator.push(context, MaterialPageRoute(
      builder: (_) => FoodDetailPage(
        food: f,
        qty: cart[f.id] ?? 0,
        onAdd: () => add(f),
        onMinus: () => minus(f),
        isFavorite: favorites.contains(f.id),
        onFavorite: () => toggleFavorite(f),
      ),
    )).then((_) => setState(() {}));
  }

  void placeOrder() {
    if (cart.isEmpty) return;
    final id = 'GB${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
    setState(() {
      orders.insert(0, {
        'id': id,
        'date': DateTime.now().toString().substring(0, 16),
        'status': 'Order placed',
        'total': total,
        'items': cart.entries.map((e) {
          final f = foods.firstWhere((x) => x.id == e.key);
          return {'name': f.name, 'qty': e.value, 'price': f.price};
        }).toList(),
      });
      cart.clear();
      tab = 3;
    });
    _save();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Demo order placed successfully!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final pages = [
      _home(),
      _explore(),
      _cartPage(),
      _ordersPage(),
      _profilePage(),
    ];
    return Scaffold(
      appBar: AppBar(
        title: Row(children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(color: gobelGreen, borderRadius: BorderRadius.circular(10)),
            child: const Icon(Icons.restaurant, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 9),
          const Text('GoBel', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: .3)),
          const Text(' FOOD', style: TextStyle(fontSize: 11, color: gobelGreen, fontWeight: FontWeight.bold)),
        ]),
        actions: [
          IconButton(
            tooltip: 'Favorites',
            onPressed: () => setState(() => tab = 1),
            icon: const Icon(Icons.favorite_border),
          ),
          IconButton(
            tooltip: 'Cart',
            onPressed: () => setState(() => tab = 2),
            icon: Badge(label: Text('$cartCount'), child: const Icon(Icons.shopping_bag_outlined)),
          ),
          const SizedBox(width: 5),
        ],
      ),
      body: IndexedStack(index: tab, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (v) => setState(() => tab = v),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.explore_outlined), selectedIcon: Icon(Icons.explore), label: 'Explore'),
          NavigationDestination(icon: Icon(Icons.shopping_cart_outlined), selectedIcon: Icon(Icons.shopping_cart), label: 'Cart'),
          NavigationDestination(icon: Icon(Icons.receipt_long_outlined), selectedIcon: Icon(Icons.receipt_long), label: 'Orders'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }

  Widget _home() {
    final popular = foods.where((f) => f.available).take(6).toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        InkWell(
          onTap: _editAddress,
          child: Row(children: [
            const Icon(Icons.location_on, color: gobelGreen),
            const SizedBox(width: 7),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Deliver to', style: TextStyle(fontSize: 11, color: Colors.grey)),
              Text(address, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold)),
            ])),
            const Icon(Icons.keyboard_arrow_down),
          ]),
        ),
        const SizedBox(height: 16),
        Container(
          height: 168,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(colors: [Color(0xFF07543F), Color(0xFF13A879)], begin: Alignment.topLeft, end: Alignment.bottomRight),
          ),
          child: Stack(children: [
            const Positioned(right: -8, bottom: -20, child: Icon(Icons.fastfood, size: 145, color: Color(0x33FFFFFF))),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('GOOD FOOD, GOOD MOOD!', style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1)),
              const SizedBox(height: 8),
              const Text('Your cravings,\\nour delivery.', style: TextStyle(color: Colors.white, fontSize: 25, fontWeight: FontWeight.w900, height: 1.05)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                child: const Text('Explore food  鈫�', style: TextStyle(color: gobelDark, fontWeight: FontWeight.bold, fontSize: 12)),
              ),
            ]),
          ]),
        ),
        const SizedBox(height: 18),
        _searchBar(),
        const SizedBox(height: 20),
        _sectionTitle('What are you craving?', 'See all', () => setState(() => tab = 1)),
        const SizedBox(height: 12),
        SizedBox(
          height: 100,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _category('Breakfast', Icons.free_breakfast, const Color(0xFFFFE7C2)),
              _category('Lunch', Icons.lunch_dining, const Color(0xFFDDF3E8)),
              _category('Biryani', Icons.rice_bowl, const Color(0xFFFFE2DC)),
              _category('Snacks', Icons.fastfood, const Color(0xFFE9E1FF)),
              _category('Drinks', Icons.local_cafe, const Color(0xFFDDF0FF)),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: const Color(0xFFFFF3D9), borderRadius: BorderRadius.circular(16)),
          child: const Row(children: [
            Icon(Icons.local_offer, color: Color(0xFFB66B00), size: 28),
            SizedBox(width: 10),
            Expanded(child: Text('10% OFF on orders above 鈧�199\\nUse offer automatically at checkout', style: TextStyle(color: Color(0xFF704500), fontWeight: FontWeight.w600))),
          ]),
        ),
        const SizedBox(height: 20),
        _sectionTitle('Popular near you', 'View all', () => setState(() => tab = 1)),
        const SizedBox(height: 10),
        ...popular.map((f) => _foodTile(f)),
      ],
    );
  }

  Widget _searchBar() => InkWell(
        onTap: () => setState(() => tab = 1),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
          decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(15), border: Border.all(color: Colors.black12)),
          child: const Row(children: [
            Icon(Icons.search, color: gobelGreen),
            SizedBox(width: 10),
            Text('Search dishes, hotels and cuisines', style: TextStyle(color: Colors.grey)),
          ]),
        ),
      );

  Widget _sectionTitle(String title, String action, VoidCallback onTap) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          TextButton(onPressed: onTap, child: Text(action)),
        ],
      );

  Widget _category(String name, IconData icon, Color color) => InkWell(
        onTap: () => setState(() => tab = 1),
        child: Container(
          width: 82,
          margin: const EdgeInsets.only(right: 10),
          child: Column(children: [
            Container(
              height: 62,
              width: 62,
              decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(20)),
              child: Icon(icon, color: gobelDark, size: 29),
            ),
            const SizedBox(height: 6),
            Text(name, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
          ]),
        ),
      );

  Widget _foodTile(Food f) => Card(
        margin: const EdgeInsets.only(bottom: 12),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => showFood(f),
          child: Row(children: [
            FoodImage(url: f.image, width: 118, height: 112),
            Expanded(child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(f.name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text('${f.hotel} 鈥� ${f.category}', style: const TextStyle(color: Colors.grey, fontSize: 11)),
                const SizedBox(height: 8),
                Row(children: [
                  Text('鈧�${f.price.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  const Spacer(),
                  _qtyButton(f),
                ]),
              ]),
            )),
          ]),
        ),
      );

  Widget _qtyButton(Food f) {
    final q = cart[f.id] ?? 0;
    if (q == 0) {
      return OutlinedButton(
        onPressed: f.available ? () => add(f) : null,
        style: OutlinedButton.styleFrom(foregroundColor: gobelGreen, side: const BorderSide(color: gobelGreen), padding: const EdgeInsets.symmetric(horizontal: 16)),
        child: const Text('ADD', style: TextStyle(fontWeight: FontWeight.bold)),
      );
    }
    return Container(
      decoration: BoxDecoration(color: gobelGreen, borderRadius: BorderRadius.circular(10)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        IconButton(onPressed: () => minus(f), icon: const Icon(Icons.remove, color: Colors.white, size: 17), visualDensity: VisualDensity.compact),
        Text('$q', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        IconButton(onPressed: () => add(f), icon: const Icon(Icons.add, color: Colors.white, size: 17), visualDensity: VisualDensity.compact),
      ]),
    );
  }

  Widget _explore() => ExplorePage(
        foods: foods,
        favorites: favorites,
        cart: cart,
        onOpen: showFood,
        onAdd: add,
        onMinus: minus,
        onFavorite: toggleFavorite,
      );

  Widget _cartPage() {
    final lines = cart.entries.map((e) => MapEntry(foods.firstWhere((f) => f.id == e.key), e.value)).toList();
    if (lines.isEmpty) {
      return _emptyState(Icons.shopping_bag_outlined, 'Your cart is empty', 'Add your favourite food to get started.');
    }
    return ListView(padding: const EdgeInsets.all(16), children: [
      const Text('Your Cart', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900)),
      const SizedBox(height: 5),
      const Text('Review your delicious picks', style: TextStyle(color: Colors.grey)),
      const SizedBox(height: 15),
      ...lines.map((line) => Card(
            child: ListTile(
              leading: ClipRRect(borderRadius: BorderRadius.circular(10), child: FoodImage(url: line.key.image, width: 58, height: 58)),
              title: Text(line.key.name, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('鈧�${line.key.price.toStringAsFixed(0)} 脳 ${line.value}'),
              trailing: _qtyButton(line.key),
            ),
          )),
      const SizedBox(height: 12),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(children: [
            _priceRow('Item total', subtotal),
            _priceRow('Delivery fee', deliveryFee),
            _priceRow('Offer discount', -discount),
            const Divider(),
            _priceRow('To pay', total, bold: true),
            if (subtotal < 199) const Align(alignment: Alignment.centerLeft, child: Text('Add items worth 鈧�199 to unlock 10% off.', style: TextStyle(color: gobelGreen, fontSize: 11))),
            if (subtotal >= 299) const Align(alignment: Alignment.centerLeft, child: Text('You unlocked free delivery!', style: TextStyle(color: gobelGreen, fontSize: 11))),
          ]),
        ),
      ),
      const SizedBox(height: 12),
      OutlinedButton.icon(onPressed: _editAddress, icon: const Icon(Icons.location_on), label: Text(address)),
      const SizedBox(height: 8),
      FilledButton(
        onPressed: () {
          if (address == 'Select delivery address') {
            _editAddress();
          } else {
            _confirmOrder();
          }
        },
        style: FilledButton.styleFrom(backgroundColor: gobelGreen, padding: const EdgeInsets.symmetric(vertical: 16)),
        child: Text('PLACE DEMO ORDER 鈥� 鈧�${total.toStringAsFixed(0)}'),
      ),
      const Padding(
        padding: EdgeInsets.only(top: 10),
        child: Text('Demo only: this does not send an order to a real restaurant or process payment.', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey, fontSize: 11)),
      ),
    ]);
  }

  Widget _priceRow(String label, double value, {bool bold = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(children: [
          Expanded(child: Text(label, style: TextStyle(fontWeight: bold ? FontWeight.w800 : FontWeight.normal))),
          Text('${value < 0 ? '- ' : ''}鈧�${value.abs().toStringAsFixed(0)}', style: TextStyle(fontWeight: bold ? FontWeight.w900 : FontWeight.w600)),
        ]),
      );

  void _confirmOrder() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Confirm demo order?'),
        content: Text('Delivery address:\\n$address\\n\\nTotal: 鈧�${total.toStringAsFixed(0)}\\n\\nThis is a local demo order. No payment will be collected.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: () { Navigator.pop(context); placeOrder(); }, child: const Text('Confirm')),
        ],
      ),
    );
  }

  Widget _ordersPage() {
    if (orders.isEmpty) return _emptyState(Icons.receipt_long, 'No orders yet', 'Your placed demo orders will appear here.');
    return ListView(padding: const EdgeInsets.all(16), children: [
      const Text('My Orders', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900)),
      const SizedBox(height: 12),
      ...orders.map((o) => Card(
            child: ExpansionTile(
              leading: const CircleAvatar(backgroundColor: Color(0xFFDDF3E8), child: Icon(Icons.receipt, color: gobelDark)),
              title: Text('Order #${o['id']}', style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('${o['date']} 鈥� ${o['status']}'),
              trailing: Text('鈧�${(o['total'] as num).toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold)),
              children: [
                ...(o['items'] as List).map((i) => ListTile(dense: true, title: Text(i['name']), trailing: Text('${i['qty']} 脳 鈧�${(i['price'] as num).toStringAsFixed(0)}'))),
                const Padding(padding: EdgeInsets.all(12), child: Text('Demo order history stored on this device.', style: TextStyle(color: Colors.grey, fontSize: 11))),
              ],
            ),
          )),
    ]);
  }

  Widget _profilePage() => ListView(padding: const EdgeInsets.all(16), children: [
        const Text('My Profile', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900)),
        const SizedBox(height: 16),
        Card(child: ListTile(
          leading: const CircleAvatar(backgroundColor: gobelGreen, child: Icon(Icons.person, color: Colors.white)),
          title: Text(customerName, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: const Text('GoBel Food customer'),
          trailing: IconButton(icon: const Icon(Icons.edit), onPressed: _editName),
        )),
        Card(child: ListTile(leading: const Icon(Icons.location_on, color: gobelGreen), title: const Text('Delivery address'), subtitle: Text(address), trailing: const Icon(Icons.chevron_right), onTap: _editAddress)),
        Card(child: SwitchListTile(
          secondary: const Icon(Icons.dark_mode, color: gobelGreen),
          title: const Text('Dark mode'),
          value: widget.darkMode,
          onChanged: widget.onThemeChanged,
        )),
        Card(child: ListTile(
          leading: const Icon(Icons.favorite, color: Colors.pink),
          title: const Text('My favourites'),
          subtitle: Text('${favorites.length} saved dishes'),
          onTap: () => setState(() => tab = 1),
        )),
        Card(child: ListTile(
          leading: const Icon(Icons.storefront, color: gobelGreen),
          title: const Text('Hotel demo management'),
          subtitle: const Text('Add and manage menu items on this device'),
          trailing: const Icon(Icons.chevron_right),
          onTap: _hotelManagement,
        )),
        const SizedBox(height: 12),
        const Text('GoBel Food 鈥� Demo version', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
      ]);

  void _editName() {
    final c = TextEditingController(text: customerName);
    showDialog(context: context, builder: (_) => AlertDialog(
      title: const Text('Your name'),
      content: TextField(controller: c, decoration: const InputDecoration(labelText: 'Name')),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: () { setState(() => customerName = c.text.trim().isEmpty ? 'GoBel Customer' : c.text.trim()); _save(); Navigator.pop(context); }, child: const Text('Save')),
      ],
    ));
  }

  void _editAddress() {
    final c = TextEditingController(text: address == 'Select delivery address' ? '' : address);
    showDialog(context: context, builder: (_) => AlertDialog(
      title: const Text('Delivery address'),
      content: TextField(controller: c, maxLines: 3, decoration: const InputDecoration(hintText: 'House number, street, area', border: OutlineInputBorder())),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: () { if (c.text.trim().isNotEmpty) setState(() => address = c.text.trim()); _save(); Navigator.pop(context); }, child: const Text('Save')),
      ],
    ));
  }

  void _hotelManagement() {
    Navigator.push(context, MaterialPageRoute(builder: (_) => HotelManagementPage(
      foods: foods,
      onChanged: () { setState(() {}); _save(); },
    )));
  }

  Widget _emptyState(IconData icon, String title, String subtitle) => Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 70, color: gobelGreen.withOpacity(.65)),
            const SizedBox(height: 14),
            Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Text(subtitle, textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 16),
            FilledButton(onPressed: () => setState(() => tab = 1), child: const Text('Explore food')),
          ]),
        ),
      );
}

class ExplorePage extends StatefulWidget {
  const ExplorePage({
    super.key,
    required this.foods,
    required this.favorites,
    required this.cart,
    required this.onOpen,
    required this.onAdd,
    required this.onMinus,
    required this.onFavorite,
  });
  final List<Food> foods;
  final Set<String> favorites;
  final Map<String, int> cart;
  final ValueChanged<Food> onOpen, onAdd, onMinus, onFavorite;

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  final search = TextEditingController();
  String category = 'All';
  bool onlyFavorites = false;
  final categories = ['All', 'Breakfast', 'Lunch', 'Biryani', 'Chinese', 'Snacks', 'Drinks'];

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = search.text.toLowerCase();
    final list = widget.foods.where((f) =>
      f.available &&
      (category == 'All' || f.category == category) &&
      (!onlyFavorites || widget.favorites.contains(f.id)) &&
      (q.isEmpty || f.name.toLowerCase().contains(q) || f.hotel.toLowerCase().contains(q) || f.category.toLowerCase().contains(q))
    ).toList();
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
        child: TextField(
          controller: search,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: 'Search food or hotel',
            prefixIcon: const Icon(Icons.search, color: gobelGreen),
            suffixIcon: search.text.isEmpty ? null : IconButton(icon: const Icon(Icons.close), onPressed: () { search.clear(); setState(() {}); }),
            filled: true,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
          ),
        ),
      ),
      SizedBox(
        height: 48,
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          scrollDirection: Axis.horizontal,
          children: categories.map((c) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 5),
            child: ChoiceChip(label: Text(c), selected: category == c, onSelected: (_) => setState(() => category = c)),
          )).toList(),
        ),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Row(children: [
          Text('${list.length} dishes', style: const TextStyle(fontWeight: FontWeight.bold)),
          const Spacer(),
          FilterChip(label: const Text('Favourites'), selected: onlyFavorites, onSelected: (v) => setState(() => onlyFavorites = v)),
        ]),
      ),
      Expanded(
        child: list.isEmpty
          ? const Center(child: Text('No food found. Try another search.'))
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              itemCount: list.length,
              itemBuilder: (_, i) {
                final f = list[i];
                final qty = widget.cart[f.id] ?? 0;
                return Card(
                  clipBehavior: Clip.antiAlias,
                  margin: const EdgeInsets.only(bottom: 12),
                  child: InkWell(
                    onTap: () => widget.onOpen(f),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Stack(children: [
                        SizedBox(width: double.infinity, height: 150, child: FoodImage(url: f.image, width: double.infinity, height: 150)),
                        Positioned(top: 10, right: 10, child: CircleAvatar(
                          backgroundColor: Colors.white,
                          child: IconButton(
                            padding: EdgeInsets.zero,
                            onPressed: () => widget.onFavorite(f),
                            icon: Icon(widget.favorites.contains(f.id) ? Icons.favorite : Icons.favorite_border, color: Colors.pink),
                          ),
                        )),
                      ]),
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(children: [
                          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(f.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                            const SizedBox(height: 4),
                            Text('${f.hotel} 鈥� ${f.category}', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                            const SizedBox(height: 6),
                            Text('鈧�${f.price.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                          ])),
                          qty == 0
                            ? FilledButton.tonal(onPressed: () => widget.onAdd(f), child: const Text('ADD'))
                            : Row(children: [
                                IconButton(onPressed: () => widget.onMinus(f), icon: const Icon(Icons.remove_circle_outline)),
                                Text('$qty', style: const TextStyle(fontWeight: FontWeight.bold)),
                                IconButton(onPressed: () => widget.onAdd(f), icon: const Icon(Icons.add_circle, color: gobelGreen)),
                              ]),
                        ]),
                      ),
                    ]),
                  ),
                );
              },
            ),
      ),
    ]);
  }
}

class FoodDetailPage extends StatelessWidget {
  const FoodDetailPage({
    super.key,
    required this.food,
    required this.qty,
    required this.onAdd,
    required this.onMinus,
    required this.isFavorite,
    required this.onFavorite,
  });
  final Food food;
  final int qty;
  final VoidCallback onAdd, onMinus, onFavorite;
  final bool isFavorite;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Food details')),
    body: ListView(children: [
      FoodImage(url: food.image, width: double.infinity, height: 270),
      Padding(
        padding: const EdgeInsets.all(18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text(food.name, style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w900))),
            IconButton(onPressed: onFavorite, icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border, color: Colors.pink, size: 28)),
          ]),
          Text('${food.hotel} 鈥� ${food.category}', style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 12),
          Text('鈧�${food.price.toStringAsFixed(0)}', style: const TextStyle(fontSize: 22, color: gobelGreen, fontWeight: FontWeight.w900)),
          const SizedBox(height: 16),
          Text(food.description.isEmpty ? 'Freshly prepared and ready to enjoy.' : food.description, style: const TextStyle(fontSize: 15, height: 1.5)),
          const SizedBox(height: 25),
          Row(children: [
            if (qty > 0) ...[
              IconButton(onPressed: onMinus, icon: const Icon(Icons.remove_circle_outline)),
              Text('$qty', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
              IconButton(onPressed: onAdd, icon: const Icon(Icons.add_circle, color: gobelGreen)),
            ] else
              Expanded(child: FilledButton.icon(onPressed: onAdd, icon: const Icon(Icons.add_shopping_cart), label: const Text('Add to cart'), style: FilledButton.styleFrom(backgroundColor: gobelGreen, padding: const EdgeInsets.all(15)))),
          ]),
        ]),
      ),
    ]),
  );
}

class HotelManagementPage extends StatefulWidget {
  const HotelManagementPage({super.key, required this.foods, required this.onChanged});
  final List<Food> foods;
  final VoidCallback onChanged;

  @override
  State<HotelManagementPage> createState() => _HotelManagementPageState();
}

class _HotelManagementPageState extends State<HotelManagementPage> {
  void _form({Food? existing}) {
    final name = TextEditingController(text: existing?.name ?? '');
    final hotel = TextEditingController(text: existing?.hotel ?? 'My Hotel');
    final price = TextEditingController(text: existing == null ? '' : existing.price.toStringAsFixed(0));
    final image = TextEditingController(text: existing?.image ?? '');
    final description = TextEditingController(text: existing?.description ?? '');
    String cat = existing?.category ?? 'Breakfast';
    bool veg = existing?.isVeg ?? true;
    showDialog(context: context, builder: (_) => StatefulBuilder(builder: (context, setD) => AlertDialog(
      title: Text(existing == null ? 'Add food item' : 'Edit food item'),
      content: SizedBox(width: 400, child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: name, decoration: const InputDecoration(labelText: 'Food name')),
        TextField(controller: hotel, decoration: const InputDecoration(labelText: 'Hotel name')),
        TextField(controller: price, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Price (鈧�)')),
        TextField(controller: image, decoration: const InputDecoration(labelText: 'Image URL (optional)')),
        TextField(controller: description, decoration: const InputDecoration(labelText: 'Description')),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(value: cat, decoration: const InputDecoration(labelText: 'Category'), items: ['Breakfast', 'Lunch', 'Biryani', 'Chinese', 'Snacks', 'Drinks'].map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(), onChanged: (v) => setD(() => cat = v ?? cat)),
        SwitchListTile(title: const Text('Vegetarian'), value: veg, onChanged: (v) => setD(() => veg = v), contentPadding: EdgeInsets.zero),
      ]))),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: () {
          final p = double.tryParse(price.text.trim());
          if (name.text.trim().isEmpty || p == null || p <= 0) {
            ScaffoldMessenger.of(this.context).showSnackBar(const SnackBar(content: Text('Enter a food name and valid price.')));
            return;
          }
          setState(() {
            if (existing == null) {
              widget.foods.add(Food(id: DateTime.now().microsecondsSinceEpoch.toString(), name: name.text.trim(), hotel: hotel.text.trim().isEmpty ? 'My Hotel' : hotel.text.trim(), price: p, category: cat, image: image.text.trim(), description: description.text.trim(), isVeg: veg));
            } else {
              final index = widget.foods.indexWhere((f) => f.id == existing.id);
              if (index >= 0) {
                widget.foods[index] = Food(id: existing.id, name: name.text.trim(), hotel: hotel.text.trim(), price: p, category: cat, image: image.text.trim(), description: description.text.trim(), isVeg: veg, available: existing.available);
              }
            }
          });
          widget.onChanged();
          Navigator.pop(context);
        }, child: const Text('Save')),
      ],
    )));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Hotel menu management'), actions: [IconButton(onPressed: () => _form(), icon: const Icon(Icons.add))]),
    floatingActionButton: FloatingActionButton.extended(onPressed: () => _form(), icon: const Icon(Icons.add), label: const Text('Add food')),
    body: ListView(padding: const EdgeInsets.all(16), children: [
      const Text('Manage menu on this device', style: TextStyle(color: Colors.grey)),
      const SizedBox(height: 12),
      ...widget.foods.map((f) => Card(child: ListTile(
        leading: ClipRRect(borderRadius: BorderRadius.circular(8), child: FoodImage(url: f.image, width: 52, height: 52)),
        title: Text(f.name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('${f.hotel} 鈥� 鈧�${f.price.toStringAsFixed(0)} 鈥� ${f.available ? 'Available' : 'Unavailable'}'),
        trailing: PopupMenuButton<String>(
          onSelected: (v) {
            if (v == 'edit') _form(existing: f);
            if (v == 'toggle') { setState(() => f.available = !f.available); widget.onChanged(); }
            if (v == 'delete') {
              setState(() => widget.foods.removeWhere((x) => x.id == f.id));
              widget.onChanged();
            }
          },
          itemBuilder: (_) => [
            const PopupMenuItem(value: 'edit', child: Text('Edit')),
            PopupMenuItem(value: 'toggle', child: Text(f.available ? 'Mark unavailable' : 'Mark available')),
            const PopupMenuItem(value: 'delete', child: Text('Delete')),
          ],
        ),
      ))),
      const SizedBox(height: 70),
      const Text('This is a local demo menu. It is not connected to a real hotel account or customer database.', style: TextStyle(color: Colors.grey, fontSize: 11)),
    ]),
  );
}

class FoodImage extends StatelessWidget {
  const FoodImage({super.key, required this.url, required this.width, required this.height});
  final String url;
  final double width, height;

  @override
  Widget build(BuildContext context) {
    final valid = url.startsWith('http') && !url.contains('images.unsplash.com/photo-146 are');
    if (!valid) {
      return Container(width: width, height: height, color: const Color(0xFFE4F2EA), child: const Icon(Icons.restaurant, color: gobelGreen, size: 38));
    }
    return Image.network(
      url,
      width: width,
      height: height,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => Container(width: width, height: height, color: const Color(0xFFE4F2EA), child: const Icon(Icons.restaurant, color: gobelGreen, size: 38)),
      loadingBuilder: (context, child, progress) => progress == null ? child : Container(width: width, height: height, color: const Color(0xFFE4F2EA), child: const Center(child: CircularProgressIndicator(strokeWidth: 2))),
    );
  }
}
