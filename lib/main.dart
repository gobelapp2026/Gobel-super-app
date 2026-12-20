import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const green = Color(0xFF087F5B);
const orange = Color(0xFFFF8A00);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const GoBelApp());
}

class Food {
  final int id;
  final String name;
  final String category;
  final String hotel;
  final String image;
  final String description;
  final double price;
  final double rating;
  final bool veg;

  const Food({
    required this.id,
    required this.name,
    required this.category,
    required this.hotel,
    required this.image,
    required this.description,
    required this.price,
    required this.rating,
    required this.veg,
  });
}

const foods = [
  Food(
    id: 1, name: 'Masala Dosa', category: 'South Indian',
    hotel: 'GoBel Kitchen',
    image: 'https://images.unsplash.com/photo-1668236543090-82eba5ee5976?w=900',
    description: 'Crispy dosa served with chutney and sambar.',
    price: 60, rating: 4.6, veg: true,
  ),
  Food(
    id: 2, name: 'Idli Vada', category: 'South Indian',
    hotel: 'Sri Krishna Hotel',
    image: 'https://images.unsplash.com/photo-1589301760014-d929f3979dbc?w=900',
    description: 'Soft idli and crispy vada with chutney.',
    price: 40, rating: 4.5, veg: true,
  ),
  Food(
    id: 3, name: 'Veg Meals', category: 'Meals',
    hotel: 'GoBel Kitchen',
    image: 'https://images.unsplash.com/photo-1546833999-b9f581a1996d?w=900',
    description: 'Traditional delicious vegetarian meals.',
    price: 100, rating: 4.7, veg: true,
  ),
  Food(
    id: 4, name: 'Paneer Biryani', category: 'Biryani',
    hotel: 'Royal Biryani',
    image: 'https://images.unsplash.com/photo-1563379091339-03246963d96c?w=900',
    description: 'Aromatic rice with delicious paneer.',
    price: 130, rating: 4.4, veg: true,
  ),
  Food(
    id: 5, name: 'Chicken Biryani', category: 'Biryani',
    hotel: 'Royal Biryani',
    image: 'https://images.unsplash.com/photo-1563379091339-03246963d96c?w=900',
    description: 'Flavourful biryani with spices.',
    price: 160, rating: 4.7, veg: false,
  ),
  Food(
    id: 6, name: 'Veg Fried Rice', category: 'Chinese',
    hotel: 'Chinese Corner',
    image: 'https://images.unsplash.com/photo-1603133872878-684f208fb84b?w=900',
    description: 'Fresh vegetables tossed with rice.',
    price: 90, rating: 4.3, veg: true,
  ),
  Food(
    id: 7, name: 'French Fries', category: 'Snacks',
    hotel: 'GoBel Snacks',
    image: 'https://images.unsplash.com/photo-1573080496219-bb080dd4f877?w=900',
    description: 'Golden crispy potato fries.',
    price: 70, rating: 4.2, veg: true,
  ),
  Food(
    id: 8, name: 'Cold Coffee', category: 'Drinks',
    hotel: 'Coffee House',
    image: 'https://images.unsplash.com/photo-1461023058943-07fcbe16d735?w=900',
    description: 'Refreshing chilled coffee.',
    price: 80, rating: 4.5, veg: true,
  ),
];

class GoBelApp extends StatelessWidget {
  const GoBelApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GoBel Food',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: green),
        scaffoldBackgroundColor: const Color(0xFFF7F8F7),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0,
        ),
      ),
      home: const GoBelHome(),
    );
  }
}

class GoBelHome extends StatefulWidget {
  const GoBelHome({super.key});

  @override
  State<GoBelHome> createState() => _GoBelHomeState();
}

class _GoBelHomeState extends State<GoBelHome> {
  int tab = 0;
  String category = 'All';
  String search = '';
  bool loading = true;

  final Map<int, int> cart = {};
  final Set<int> favourites = {};
  final List<String> orders = [];

  final categories = [
    'All', 'South Indian', 'Meals', 'Biryani',
    'Chinese', 'Snacks', 'Drinks'
  ];

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final savedCart = prefs.getString('gobel_cart');
    final savedOrders = prefs.getStringList('gobel_orders') ?? [];
    final savedFav = prefs.getStringList('gobel_favourites') ?? [];

    if (!mounted) return;

    setState(() {
      if (savedCart != null) {
        final data = jsonDecode(savedCart) as Map<String, dynamic>;
        data.forEach((k, v) {
          cart[int.parse(k)] = v as int;
        });
      }
      orders.addAll(savedOrders);
      favourites.addAll(savedFav.map(int.parse));
      loading = false;
    });
  }

  Future<void> saveData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'gobel_cart',
      jsonEncode(cart.map((k, v) => MapEntry(k.toString(), v)),
      ),
    );
    await prefs.setStringList('gobel_orders', orders);
    await prefs.setStringList(
      'gobel_favourites',
      favourites.map((e) => e.toString()).toList(),
    );
  }

  int quantity(int id) => cart[id] ?? 0;

  double get subtotal {
    double total = 0;
    for (final item in foods) {
      total += item.price * quantity(item.id);
    }
    return total;
  }

  double get delivery => subtotal == 0 || subtotal >= 299 ? 0 : 30;

  void addFood(Food food) {
    setState(() {
      cart[food.id] = quantity(food.id) + 1;
    });
    saveData();
  }

  void removeFood(Food food) {
    setState(() {
      if (quantity(food.id) <= 1) {
        cart.remove(food.id);
      } else {
        cart[food.id] = quantity(food.id) - 1;
      }
    });
    saveData();
  }

  void toggleFavourite(Food food) {
    setState(() {
      if (!favourites.add(food.id)) {
        favourites.remove(food.id);
      }
    });
    saveData();
  }

  void placeOrder() {
    if (cart.isEmpty) return;

    final date = DateTime.now();
    final id = 'GB${date.millisecondsSinceEpoch.toString().substring(7)}';

    setState(() {
      orders.insert(
        0,
        '$id | ₹${(subtotal + delivery).toStringAsFixed(0)} | ${DateTime.now().toString().substring(0, 16)}',
      );
      cart.clear();
      tab = 2;
    });
    saveData();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Demo order placed successfully!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: green)),
      );
    }

    final pages = [
      homePage(),
      searchPage(),
      ordersPage(),
      profilePage(),
    ];

    return Scaffold(
      body: SafeArea(child: pages[tab]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() => tab = i),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          const NavigationDestination(
            icon: Icon(Icons.search),
            label: 'Search',
          ),
          const NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            label: 'Orders',
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
      floatingActionButton: cart.isEmpty
          ? null
          : FloatingActionButton.extended(
              backgroundColor: green,
              foregroundColor: Colors.white,
              onPressed: openCart,
              icon: const Icon(Icons.shopping_bag_outlined),
              label: Text('Cart • ₹${subtotal.toStringAsFixed(0)}'),
            ),
    );
  }

  Widget homePage() {
    final filtered = foods.where((f) {
      final matchCategory = category == 'All' || f.category == category;
      final matchSearch =
          f.name.toLowerCase().contains(search.toLowerCase());
      return matchCategory && matchSearch;
    }).toList();

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: header()),
        SliverToBoxAdapter(child: searchBox()),
        SliverToBoxAdapter(child: banner()),
        SliverToBoxAdapter(child: sectionTitle('What are you craving?')),
        SliverToBoxAdapter(child: categoryList()),
        SliverToBoxAdapter(child: sectionTitle('Popular near you')),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 90),
          sliver: SliverGrid(
            delegate: SliverChildBuilderDelegate(
              (context, index) => foodCard(filtered[index]),
              childCount: filtered.length,
            ),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.69,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
          ),
        ),
      ],
    );
  }

  Widget header() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: green,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.restaurant, color: Colors.white),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('GoBel',
                    style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: green)),
                Text('Food delivered with happiness',
                    style: TextStyle(fontSize: 11, color: Colors.grey)),
              ],
            ),
          ),
          IconButton(
            onPressed: openCart,
            icon: const Icon(Icons.shopping_bag_outlined, size: 27),
          ),
        ],
      ),
    );
  }

  Widget searchBox() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: TextField(
        onChanged: (v) => setState(() => search = v),
        decoration: InputDecoration(
          hintText: 'Search dishes, restaurants...',
          prefixIcon: const Icon(Icons.search, color: green),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget banner() {
    return Container(
      height: 160,
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF064E3B), Color(0xFF12A878)],
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('GOOD FOOD\nGOOD MOOD!',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w900)),
                SizedBox(height: 8),
                Text('Delicious food, delivered to you.',
                    style: TextStyle(color: Colors.white70)),
              ],
            ),
          ),
          const Icon(Icons.delivery_dining,
              size: 75, color: Colors.white),
        ],
      ),
    );
  }

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Text(title,
          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
    );
  }

  Widget categoryList() {
    return SizedBox(
      height: 48,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final value = categories[index];
          final selected = category == value;
          return ChoiceChip(
            label: Text(value),
            selected: selected,
            selectedColor: green,
            labelStyle: TextStyle(
              color: selected ? Colors.white : Colors.black87,
              fontWeight: FontWeight.w600,
            ),
            onSelected: (_) => setState(() => category = value),
          );
        },
      ),
    );
  }

  Widget foodCard(Food food) {
    return InkWell(
      onTap: () => openDetails(food),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(18),
                    ),
                    child: foodImage(food.image),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: CircleAvatar(
                      backgroundColor: Colors.white,
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        onPressed: () => toggleFavourite(food),
                        icon: Icon(
                          favourites.contains(food.id)
                              ? Icons.favorite
                              : Icons.favorite_border,
                          color: Colors.red,
                          size: 21,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(food.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontWeight: FontWeight.w800, fontSize: 15)),
                  const SizedBox(height: 4),
                  Text(food.hotel,
                      style: const TextStyle(
                          color: Colors.grey, fontSize: 11)),
                  const SizedBox(height: 7),
                  Row(
                    children: [
                      const Icon(Icons.star, color: orange, size: 16),
                      Text(' ${food.rating}'),
                      const Spacer(),
                      Text('₹${food.price.toStringAsFixed(0)}',
                          style: const TextStyle(
                              fontWeight: FontWeight.w900, fontSize: 16)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    height: 34,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: green,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => addFood(food),
                      child: Text(
                        quantity(food.id) == 0
                            ? 'ADD +'
                            : 'ADD MORE (${quantity(food.id)})',
                        style: const TextStyle(fontSize: 11),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget foodImage(String url) {
    return SizedBox(
      width: double.infinity,
      height: double.infinity,
      child: Image.network(
        url,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(
          color: Colors.green.shade50,
          child: const Center(
            child: Icon(Icons.restaurant, size: 45, color: green),
          ),
        ),
      ),
    );
  }

  Widget searchPage() {
    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.all(18),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text('Search Food',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TextField(
            onChanged: (v) => setState(() => search = v),
            decoration: InputDecoration(
              hintText: 'Search your favourite food',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        Expanded(
          child: ListView(
            children: foods
                .where((f) =>
                    f.name.toLowerCase().contains(search.toLowerCase()))
                .map((f) => ListTile(
                      leading: SizedBox(
                        width: 55,
                        height: 55,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: foodImage(f.image),
                        ),
                      ),
                      title: Text(f.name),
                      subtitle: Text('₹${f.price.toStringAsFixed(0)} • ${f.hotel}'),
                      trailing: IconButton(
                        icon: const Icon(Icons.add_circle, color: green),
                        onPressed: () => addFood(f),
                      ),
                      onTap: () => openDetails(f),
                    ))
                .toList(),
          ),
        ),
      ],
    );
  }

  Widget ordersPage() {
    return Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('My Orders',
              style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold)),
          const SizedBox(height: 18),
          if (orders.isEmpty)
            const Expanded(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.receipt_long, size: 65, color: Colors.grey),
                    SizedBox(height: 10),
                    Text('No orders yet'),
                    Text('Your demo orders will appear here.'),
                  ],
                ),
              ),
            )
          else
            Expanded(
              child: ListView.builder(
                itemCount: orders.length,
                itemBuilder: (_, i) => Card(
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Color(0xFFE0F2E9),
                      child: Icon(Icons.restaurant, color: green),
                    ),
                    title: Text('Order ${orders[i].split(' | ')[0]}'),
                    subtitle: Text(orders[i]),
                    trailing: const Icon(Icons.check_circle, color: green),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget profilePage() {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const SizedBox(height: 20),
        const CircleAvatar(
          radius: 42,
          backgroundColor: green,
          child: Icon(Icons.person, size: 48, color: Colors.white),
        ),
        const SizedBox(height: 12),
        const Center(
          child: Text('Welcome to GoBel',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        ),
        const Center(
          child: Text('Your food, your happiness'),
        ),
        const SizedBox(height: 25),
        profileTile(Icons.favorite, 'My Favourites',
            '${favourites.length} saved foods'),
        profileTile(Icons.receipt_long, 'My Orders',
            '${orders.length} demo orders'),
        profileTile(Icons.shopping_bag, 'My Cart',
            '${cart.values.fold(0, (a, b) => a + b)} items'),
        profileTile(Icons.info_outline, 'About GoBel',
            'GoBel Food Delivery Demo App'),
      ],
    );
  }

  Widget profileTile(IconData icon, String title, String subtitle) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: green),
        title: Text(title),
        subtitle: Text(subtitle),
      ),
    );
  }

  void openDetails(Food food) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: SizedBox(height: 210, width: double.infinity,
                  child: foodImage(food.image)),
            ),
            const SizedBox(height: 15),
            Text(food.name,
                style: const TextStyle(
                    fontSize: 23, fontWeight: FontWeight.bold)),
            Text(food.hotel, style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 8),
            Text(food.description),
            const SizedBox(height: 10),
            Text('₹${food.price.toStringAsFixed(0)}',
                style: const TextStyle(
                    fontSize: 22, fontWeight: FontWeight.bold, color: green)),
            const SizedBox(height: 15),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                    backgroundColor: green, foregroundColor: Colors.white),
                onPressed: () {
                  addFood(food);
                  Navigator.pop(ctx);
                },
                child: const Text('ADD TO CART'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void openCart() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, modalSetState) {
          return Padding(
            padding: EdgeInsets.fromLTRB(
              18, 20, 18, MediaQuery.of(ctx).viewInsets.bottom + 20),
            child: SizedBox(
              height: MediaQuery.of(ctx).size.height * 0.65,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Your Cart',
                      style: TextStyle(
                          fontSize: 23, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Expanded(
                    child: cart.isEmpty
                        ? const Center(child: Text('Your cart is empty'))
                        : ListView(
                            children: foods.where((f) => quantity(f.id) > 0)
                                .map((f) => ListTile(
                                      title: Text(f.name),
                                      subtitle: Text(
                                          '₹${f.price.toStringAsFixed(0)}'),
                                      trailing: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          IconButton(
                                            onPressed: () {
                                              removeFood(f);
                                              modalSetState(() {});
                                            },
                                            icon: const Icon(Icons.remove_circle_outline),
                                          ),
                                          Text('${quantity(f.id)}'),
                                          IconButton(
                                            onPressed: () {
                                              addFood(f);
                                              modalSetState(() {});
                                            },
                                            icon: const Icon(Icons.add_circle_outline),
                                          ),
                                        ],
                                      ),
                                    ))
                                .toList(),
                          ),
                  ),
                  const Divider(),
                  priceRow('Subtotal', subtotal),
                  priceRow('Delivery', delivery),
                  priceRow('Total', subtotal + delivery),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: green,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.all(15)),
                      onPressed: cart.isEmpty
                          ? null
                          : () {
                              Navigator.pop(ctx);
                              placeOrder();
                            },
                      child: const Text('PLACE DEMO ORDER'),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget priceRow(String label, double amount) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text('₹${amount.toStringAsFixed(0)}',
              style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
