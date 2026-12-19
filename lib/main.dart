import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const GoBelApp());
}

class FoodItem {
  String id;
  String name;
  String category;
  double price;
  String image;
  String description;
  bool veg;
  bool available;

  FoodItem({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.image,
    this.description = '',
    this.veg = true,
    this.available = true,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'category': category,
        'price': price,
        'image': image,
        'description': description,
        'veg': veg,
        'available': available,
      };

  factory FoodItem.fromJson(Map<String, dynamic> j) {
    return FoodItem(
      id: j['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
      name: j['name'] ?? '',
      category: j['category'] ?? 'Other',
      price: (j['price'] as num).toDouble(),
      image: j['image'] ?? '',
      description: j['description'] ?? '',
      veg: j['veg'] ?? true,
      available: j['available'] ?? true,
    );
  }
}

class OrderItem {
  String id;
  String items;
  double total;
  String status;

  OrderItem({
    required this.id,
    required this.items,
    required this.total,
    this.status = 'Order Placed',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'items': items,
        'total': total,
        'status': status,
      };

  factory OrderItem.fromJson(Map<String, dynamic> j) {
    return OrderItem(
      id: j['id'],
      items: j['items'],
      total: (j['total'] as num).toDouble(),
      status: j['status'] ?? 'Order Placed',
    );
  }
}

class GoBelApp extends StatefulWidget {
  const GoBelApp({super.key});

  @override
  State<GoBelApp> createState() => _GoBelAppState();
}

class _GoBelAppState extends State<GoBelApp> {
  int selectedIndex = 0;
  bool loading = true;
  String hotelName = 'GoBel Food Hotel';

  List<FoodItem> foods = [];
  List<OrderItem> orders = [];
  Map<String, int> cart = {};

  final List<String> banners = [
    'assets/banners/GoBel_Food_Delivery_Orange.png',
    'assets/banners/GoBel_Grocery_Green.png',
    'assets/banners/GoBel_Auto_Cab_Blue.png',
    'assets/banners/GoBel_Local_Shopping_Purple.png',
  ];

  final PageController bannerController = PageController();
  int bannerIndex = 0;
  Timer? bannerTimer;

  final List<FoodItem> defaultFoods = [
    FoodItem(
      id: '1',
      name: 'Masala Dosa',
      category: 'Breakfast',
      price: 60,
      image: 'https://images.unsplash.com/photo-1589301760014-d929f3979dbc?w=500',
      veg: true,
      description: 'Crispy masala dosa with chutney and sambar.',
    ),
    FoodItem(
      id: '2',
      name: 'Idli Vada',
      category: 'Breakfast',
      price: 40,
      image: 'https://images.unsplash.com/photo-1589301760014-d929f3979dbc?w=500',
      veg: true,
      description: 'Soft idli and crispy vada.',
    ),
    FoodItem(
      id: '3',
      name: 'Veg Meals',
      category: 'Meals',
      price: 100,
      image: 'https://images.unsplash.com/photo-1546833999-b9f581a1996d?w=500',
      veg: true,
      description: 'Traditional vegetarian meals.',
    ),
    FoodItem(
      id: '4',
      name: 'Paneer Biryani',
      category: 'Biryani',
      price: 130,
      image: 'https://images.unsplash.com/photo-1563379091339-03246963d96c?w=500',
      veg: true,
      description: 'Delicious paneer biryani.',
    ),
    FoodItem(
      id: '5',
      name: 'Chicken Biryani',
      category: 'Biryani',
      price: 160,
      image: 'https://images.unsplash.com/photo-1563379091339-03246963d96c?w=500',
      veg: false,
      description: 'Aromatic chicken biryani.',
    ),
    FoodItem(
      id: '6',
      name: 'Fried Rice',
      category: 'Rice',
      price: 90,
      image: 'https://images.unsplash.com/photo-1603133872878-684f208fb84b?w=500',
      veg: true,
      description: 'Vegetable fried rice.',
    ),
    FoodItem(
      id: '7',
      name: 'French Fries',
      category: 'Snacks',
      price: 80,
      image: 'https://images.unsplash.com/photo-1573080496219-bb080dd4f877?w=500',
      veg: true,
      description: 'Crispy golden fries.',
    ),
    FoodItem(
      id: '8',
      name: 'Cold Coffee',
      category: 'Drinks',
      price: 70,
      image: 'https://images.unsplash.com/photo-1461023058943-07fcbe16d735?w=500',
      veg: true,
      description: 'Chilled cold coffee.',
    ),
  ];

  @override
  void initState() {
    super.initState();
    loadData();
  }

  @override
  void dispose() {
    bannerTimer?.cancel();
    bannerController.dispose();
    super.dispose();
  }

  Future<void> loadData() async {
    final prefs = await SharedPreferences.getInstance();

    try {
      final savedFoods = prefs.getString('gobel_foods');
      final savedOrders = prefs.getString('gobel_orders');
      final savedCart = prefs.getString('gobel_cart');

      foods = savedFoods == null
          ? defaultFoods
          : (jsonDecode(savedFoods) as List)
              .map((e) => FoodItem.fromJson(e))
              .toList();

      if (savedOrders != null) {
        orders = (jsonDecode(savedOrders) as List)
            .map((e) => OrderItem.fromJson(e))
            .toList();
      }

      if (savedCart != null) {
        cart = Map<String, int>.from(jsonDecode(savedCart));
      }

      hotelName =
          prefs.getString('gobel_hotel') ?? 'GoBel Food Hotel';
    } catch (_) {
      foods = defaultFoods;
      orders = [];
      cart = {};
    }

    if (mounted) {
      setState(() {
        loading = false;
      });
      startBannerTimer();
    }
  }

  void startBannerTimer() {
    bannerTimer?.cancel();
    bannerTimer = Timer.periodic(
      const Duration(seconds: 4),
      (_) {
        if (!mounted || !bannerController.hasClients) return;
        bannerIndex = (bannerIndex + 1) % banners.length;
        bannerController.animateToPage(
          bannerIndex,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      },
    );
  }

  Future<void> saveData() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      'gobel_foods',
      jsonEncode(foods.map((e) => e.toJson()).toList()),
    );

    await prefs.setString(
      'gobel_orders',
      jsonEncode(orders.map((e) => e.toJson()).toList()),
    );

    await prefs.setString('gobel_cart', jsonEncode(cart));
    await prefs.setString('gobel_hotel', hotelName);
  }

  void addFood(FoodItem food) {
    setState(() => foods.add(food));
    saveData();
  }

  void updateFood(FoodItem food) {
    final index = foods.indexWhere((f) => f.id == food.id);
    if (index == -1) return;
    setState(() => foods[index] = food);
    saveData();
  }

  void deleteFood(FoodItem food) {
    setState(() {
      foods.removeWhere((f) => f.id == food.id);
      cart.remove(food.id);
    });
    saveData();
  }

  void addCart(FoodItem food) {
    if (!food.available) return;
    setState(() {
      cart[food.id] = (cart[food.id] ?? 0) + 1;
    });
    saveData();
  }

  void removeCart(FoodItem food) {
    setState(() {
      final qty = cart[food.id] ?? 0;
      if (qty <= 1) {
        cart.remove(food.id);
      } else {
        cart[food.id] = qty - 1;
      }
    });
    saveData();
  }

  int quantity(FoodItem food) => cart[food.id] ?? 0;

  double get subtotal {
    double value = 0;
    for (final entry in cart.entries) {
      final index = foods.indexWhere((f) => f.id == entry.key);
      if (index != -1) {
        value += foods[index].price * entry.value;
      }
    }
    return value;
  }

  double get deliveryCharge => cart.isEmpty ? 0 : 20;

  double get discount => couponApplied && subtotal >= 100
      ? subtotal * 0.10
      : 0;

  bool couponApplied = false;

  double get grandTotal =>
      subtotal + deliveryCharge - discount;

  int get cartCount =>
      cart.values.fold(0, (sum, value) => sum + value);

  void applyCoupon() {
    if (subtotal >= 100) {
      setState(() => couponApplied = true);
      showMessage('WELCOME10 Coupon Applied!');
    } else {
      showMessage('₹100 minimum order ಬೇಕು');
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void placeOrder() {
    if (cart.isEmpty) return;

    final details = cart.entries.map((entry) {
      final food = foods.firstWhere((f) => f.id == entry.key);
      return '${food.name} x ${entry.value}';
    }).join(', ');

    setState(() {
      orders.insert(
        0,
        OrderItem(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          items: details,
          total: grandTotal,
        ),
      );
      cart.clear();
      couponApplied = false;
      selectedIndex = 0;
    });

    saveData();
    showMessage('Demo Order Successfully Placed!');
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const MaterialApp(
        home: Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    final pages = [
      homePage(),
      foodPage(),
      cartPage(),
      ownerPage(),
    ];

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'GoBel',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.green,
        ),
        useMaterial3: true,
      ),
      home: PopScope(
        canPop: false,
        onPopInvoked: (didPop) {
          if (selectedIndex != 0) {
            setState(() => selectedIndex = 0);
          } else {
            showMessage('ನೀವು GoBel Home Pageನಲ್ಲಿ ಇದ್ದೀರಿ');
          }
        },
        child: Scaffold(
          body: IndexedStack(
            index: selectedIndex,
            children: pages,
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: selectedIndex,
            onDestinationSelected: (index) {
              setState(() => selectedIndex = index);
            },
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home),
                label: 'Home',
              ),
              NavigationDestination(
                icon: Icon(Icons.restaurant),
                label: 'Food',
              ),
              NavigationDestination(
                icon: Icon(Icons.shopping_cart),
                label: 'Cart',
              ),
              NavigationDestination(
                icon: Icon(Icons.store),
                label: 'Owner',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget bannerSlider() {
    return Column(
      children: [
        SizedBox(
          height: 170,
          child: PageView.builder(
            controller: bannerController,
            itemCount: banners.length,
            onPageChanged: (index) {
              setState(() => bannerIndex = index);
            },
            itemBuilder: (context, index) {
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: Colors.green.shade100,
                ),
                clipBehavior: Clip.antiAlias,
                child: Image.asset(
                  banners[index],
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) {
                    return Container(
                      color: Colors.green.shade100,
                      alignment: Alignment.center,
                      child: const Text(
                        'Welcome to GoBel',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            banners.length,
            (index) => Container(
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: bannerIndex == index ? 18 : 7,
              height: 7,
              decoration: BoxDecoration(
                color: bannerIndex == index
                    ? Colors.green
                    : Colors.grey.shade400,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget homePage() {
    final services = [
      ['Food Delivery', Icons.restaurant, Colors.orange],
      ['Grocery', Icons.local_grocery_store, Colors.green],
      ['Auto & Cab', Icons.local_taxi, Colors.blue],
      ['Parcel', Icons.local_shipping, Colors.purple],
      ['Local Shopping', Icons.shopping_bag, Colors.pink],
      ['Jobs', Icons.work, Colors.teal],
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'GoBel',
          style: TextStyle(
            color: Colors.green,
            fontSize: 27,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () => setState(() => selectedIndex = 2),
            icon: Badge(
              label: Text('$cartCount'),
              isLabelVisible: cartCount > 0,
              child: const Icon(Icons.shopping_cart),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          bannerSlider(),
          const SizedBox(height: 20),
          const Text(
            'ನಮಸ್ಕಾರ! GoBel ಗೆ ಸ್ವಾಗತ',
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          const Text('ನಿಮ್ಮ ಊರಿನ ಎಲ್ಲಾ ಸೇವೆಗಳು ಒಂದೇ App ನಲ್ಲಿ'),
          const SizedBox(height: 20),
          const Text(
            'Our Services',
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: services.length,
            gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 1.4,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemBuilder: (context, index) {
              final service = services[index];
              final color = service[2] as Color;

              return InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () {
                  if (index == 0) {
                    setState(() => selectedIndex = 1);
                  } else {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ServicePage(
                          title: service[0] as String,
                          icon: service[1] as IconData,
                          color: color,
                        ),
                      ),
                    );
                  }
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        service[1] as IconData,
                        size: 36,
                        color: color,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        service[0] as String,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 20),
          const Text(
            'Popular Food',
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),
          ...foods.take(4).map(foodTile),
        ],
      ),
    );
  }

  Widget foodPage() {
    return FoodBrowsePage(
      foods: foods,
      addCart: addCart,
      quantity: quantity,
      openDetails: openFoodDetails,
    );
  }

  void openFoodDetails(FoodItem food) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FoodDetailsPage(
          food: food,
          quantity: quantity(food),
          onAdd: () {
            addCart(food);
          },
          onRemove: () {
            removeCart(food);
          },
        ),
      ),
    );
  }

  Widget foodTile(FoodItem food) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ListTile(
        onTap: () => openFoodDetails(food),
        leading: foodImage(food.image, 65, 65),
        title: Text(
          food.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          '₹${food.price.toStringAsFixed(0)} • ${food.category}',
        ),
        trailing: IconButton(
          onPressed: food.available ? () => addCart(food) : null,
          icon: const Icon(
            Icons.add_circle,
            color: Colors.green,
            size: 30,
          ),
        ),
      ),
    );
  }

  Widget cartPage() {
    final cartFoods = foods
        .where((food) => cart.containsKey(food.id))
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('My Cart')),
      body: cartFoods.isEmpty
          ? const Center(
              child: Text(
                'Your Cart is Empty',
                style: TextStyle(fontSize: 20),
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(10),
                    children: [
                      ...cartFoods.map((food) {
                        return Card(
                          child: ListTile(
                            leading: foodImage(food.image, 60, 60),
                            title: Text(food.name),
                            subtitle: Text(
                              '₹${food.price.toStringAsFixed(0)}',
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  onPressed: () => removeCart(food),
                                  icon: const Icon(Icons.remove_circle),
                                ),
                                Text('${quantity(food)}'),
                                IconButton(
                                  onPressed: () => addCart(food),
                                  icon: const Icon(
                                    Icons.add_circle,
                                    color: Colors.green,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                      const SizedBox(height: 10),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(15),
                          child: Column(
                            children: [
                              const Text(
                                'Apply Coupon: WELCOME10',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              ElevatedButton(
                                onPressed: applyCoupon,
                                child: const Text('Apply 10% Offer'),
                              ),
                              if (couponApplied)
                                const Text(
                                  'Coupon Applied Successfully',
                                  style: TextStyle(color: Colors.green),
                                ),
                            ],
                          ),
                        ),
                      ),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              priceRow('Subtotal', subtotal),
                              priceRow('Delivery Charge', deliveryCharge),
                              priceRow('Discount', -discount),
                              const Divider(),
                              priceRow('Grand Total', grandTotal, bold: true),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(15),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: placeOrder,
                      child: const Text('PLACE DEMO ORDER'),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget priceRow(String label, double amount, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            '₹${amount.toStringAsFixed(2)}',
            style: TextStyle(
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  Widget ownerPage() {
    return Scaffold(
      appBar: AppBar(title: const Text('Hotel Owner Dashboard')),
      body: ListView(
        padding: const EdgeInsets.all(15),
        children: [
          const Text(
            'Hotel Details',
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),
          TextFormField(
            key: ValueKey(hotelName),
            initialValue: hotelName,
            decoration: const InputDecoration(
              labelText: 'Hotel Name',
              border: OutlineInputBorder(),
            ),
            onChanged: (value) {
              hotelName = value;
              saveData();
            },
          ),
          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: saveData,
            child: const Text('Save Hotel Details'),
          ),
          const Divider(height: 30),
          const Text(
            'Manage Food Items',
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),
          ElevatedButton.icon(
            onPressed: () => showFoodForm(),
            icon: const Icon(Icons.add),
            label: const Text('Add New Food'),
          ),
          ...foods.map((food) {
            return Card(
              child: ListTile(
                leading: foodImage(food.image, 50, 50),
                title: Text(food.name),
                subtitle: Text(
                  '₹${food.price} • ${food.category}',
                ),
                trailing: PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'edit') {
                      showFoodForm(food: food);
                    } else if (value == 'delete') {
                      deleteFood(food);
                    } else {
                      setState(() {
                        food.available = !food.available;
                      });
                      saveData();
                    }
                  },
                  itemBuilder: (_) => [
                    const PopupMenuItem(
                      value: 'edit',
                      child: Text('Edit'),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Text('Delete'),
                    ),
                    PopupMenuItem(
                      value: 'stock',
                      child: Text(
                        food.available
                            ? 'Mark Out of Stock'
                            : 'Mark Available',
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
          const Divider(height: 30),
          const Text(
            'Orders',
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),
          ...orders.map(
            (order) => Card(
              child: ListTile(
                title: Text('Order #${order.id}'),
                subtitle: Text(
                  '${order.items}\n₹${order.total} • ${order.status}',
                ),
                isThreeLine: true,
                trailing: PopupMenuButton<String>(
                  onSelected: (value) {
                    setState(() => order.status = value);
                    saveData();
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(
                      value: 'Preparing',
                      child: Text('Preparing'),
                    ),
                    PopupMenuItem(
                      value: 'Ready for Pickup',
                      child: Text('Ready for Pickup'),
                    ),
                    PopupMenuItem(
                      value: 'Delivered',
                      child: Text('Delivered'),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const Divider(height: 30),
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => DeliveryPage(orders: orders),
                ),
              );
            },
            child: const Text('Delivery Partner Dashboard'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AdminPage(
                    orders: orders,
                    foods: foods,
                  ),
                ),
              );
            },
            child: const Text('Admin Dashboard'),
          ),
        ],
      ),
    );
  }

  void showFoodForm({FoodItem? food}) {
    final name = TextEditingController(text: food?.name ?? '');
    final price = TextEditingController(
      text: food?.price.toString() ?? '',
    );
    final image = TextEditingController(text: food?.image ?? '');
    final description = TextEditingController(
      text: food?.description ?? '',
    );

    String category = food?.category ?? 'Breakfast';
    bool veg = food?.veg ?? true;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(food == null ? 'Add Food' : 'Edit Food'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: name,
                      decoration: const InputDecoration(
                        labelText: 'Food Name',
                      ),
                    ),
                    TextField(
                      controller: price,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Price',
                      ),
                    ),
                    DropdownButtonFormField<String>(
                      value: category,
                      decoration: const InputDecoration(
                        labelText: 'Category',
                      ),
                      items: [
                        'Breakfast',
                        'Meals',
                        'Biryani',
                        'Rice',
                        'Snacks',
                        'Drinks',
                        'Desserts',
                      ].map(
                        (value) => DropdownMenuItem(
                          value: value,
                          child: Text(value),
                        ),
                      ).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() => category = value);
                        }
                      },
                    ),
                    TextField(
                      controller: image,
                      decoration: const InputDecoration(
                        labelText: 'Food Image URL',
                      ),
                    ),
                    TextField(
                      controller: description,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                      ),
                    ),
                    SwitchListTile(
                      title: const Text('Vegetarian'),
                      value: veg,
                      onChanged: (value) {
                        setDialogState(() => veg = value);
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final parsedPrice =
                        double.tryParse(price.text.trim());
                    if (name.text.trim().isEmpty ||
                        parsedPrice == null ||
                        parsedPrice < 0) {
                      return;
                    }

                    final item = FoodItem(
                      id: food?.id ??
                          DateTime.now()
                              .microsecondsSinceEpoch
                              .toString(),
                      name: name.text.trim(),
                      category: category,
                      price: parsedPrice,
                      image: image.text.trim(),
                      description: description.text.trim(),
                      veg: veg,
                      available: food?.available ?? true,
                    );

                    if (food == null) {
                      addFood(item);
                    } else {
                      updateFood(item);
                    }

                    Navigator.pop(dialogContext);
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

// FOOD BROWSE PAGE
class FoodBrowsePage extends StatefulWidget {
  final List<FoodItem> foods;
  final Function(FoodItem) addCart;
  final int Function(FoodItem) quantity;
  final Function(FoodItem) openDetails;

  const FoodBrowsePage({
    super.key,
    required this.foods,
    required this.addCart,
    required this.quantity,
    required this.openDetails,
  });

  @override
  State<FoodBrowsePage> createState() => _FoodBrowsePageState();
}

class _FoodBrowsePageState extends State<FoodBrowsePage> {
  String search = '';
  String category = 'All';
  String type = 'All';

  final categories = [
    'All',
    'Breakfast',
    'Meals',
    'Biryani',
    'Rice',
    'Snacks',
    'Drinks',
    'Desserts',
  ];

  @override
  Widget build(BuildContext context) {
    final filtered = widget.foods.where((food) {
      final matchesSearch =
          food.name.toLowerCase().contains(search.toLowerCase());
      final matchesCategory =
          category == 'All' || food.category == category;
      final matchesType = type == 'All' ||
          (type == 'Veg' && food.veg) ||
          (type == 'Non-Veg' && !food.veg);

      return matchesSearch &&
          matchesCategory &&
          matchesType &&
          food.available;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Food Delivery')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              onChanged: (value) => setState(() => search = value),
              decoration: InputDecoration(
                hintText: 'Search Food...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
          ),
          SizedBox(
            height: 45,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: categories.map((value) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text(value),
                    selected: category == value,
                    onSelected: (_) {
                      setState(() => category = value);
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                const Text('Food Type:'),
                const SizedBox(width: 10),
                DropdownButton<String>(
                  value: type,
                  items: ['All', 'Veg', 'Non-Veg']
                      .map(
                        (v) => DropdownMenuItem(
                          value: v,
                          child: Text(v),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => type = value);
                    }
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? const Center(child: Text('No Food Found'))
                : ListView.builder(
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final food = filtered[index];

                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        child: ListTile(
                          onTap: () => widget.openDetails(food),
                          leading: foodImage(food.image, 65, 65),
                          title: Text(
                            food.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Text(
                            '₹${food.price.toStringAsFixed(0)} • ${food.category}',
                          ),
                          trailing: IconButton(
                            onPressed: () => widget.addCart(food),
                            icon: const Icon(
                              Icons.add_circle,
                              color: Colors.green,
                              size: 30,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

// FOOD DETAILS
class FoodDetailsPage extends StatelessWidget {
  final FoodItem food;
  final int quantity;
  final VoidCallback onAdd;
  final VoidCallback onRemove;

  const FoodDetailsPage({
    super.key,
    required this.food,
    required this.quantity,
    required this.onAdd,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Food Details')),
      body: ListView(
        children: [
          foodImage(food.image, double.infinity, 250),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  food.name,
                  style: const TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '₹${food.price.toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontSize: 22,
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(food.description),
                const SizedBox(height: 20),
                Row(
                  children: [
                    IconButton(
                      onPressed: onRemove,
                      icon: const Icon(Icons.remove_circle),
                    ),
                    Text('$quantity'),
                    IconButton(
                      onPressed: onAdd,
                      icon: const Icon(
                        Icons.add_circle,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// IMAGE WIDGET
Widget foodImage(String url, double width, double height) {
  if (url.isEmpty) {
    return Container(
      width: width,
      height: height,
      color: Colors.green.shade50,
      child: const Icon(Icons.fastfood, size: 35),
    );
  }

  return ClipRRect(
    borderRadius: BorderRadius.circular(10),
    child: Image.network(
      url,
      width: width,
      height: height,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) {
        return Container(
          width: width,
          height: height,
          color: Colors.green.shade50,
          child: const Icon(Icons.fastfood, size: 35),
        );
      },
    ),
  );
}

// DELIVERY DASHBOARD
class DeliveryPage extends StatelessWidget {
  final List<OrderItem> orders;

  const DeliveryPage({
    super.key,
    required this.orders,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Delivery Partner')),
      body: ListView(
        padding: const EdgeInsets.all(15),
        children: [
          const ListTile(
            leading: Icon(
              Icons.delivery_dining,
              color: Colors.green,
              size: 40,
            ),
            title: Text('Delivery Dashboard'),
            subtitle: Text('Demo Delivery Partner'),
          ),
          ...orders.map(
            (order) => Card(
              child: ListTile(
                title: Text('Order #${order.id}'),
                subtitle: Text(
                  '${order.items}\n₹${order.total} • ${order.status}',
                ),
                isThreeLine: true,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ADMIN DASHBOARD
class AdminPage extends StatelessWidget {
  final List<OrderItem> orders;
  final List<FoodItem> foods;

  const AdminPage({
    super.key,
    required this.orders,
    required this.foods,
  });

  @override
  Widget build(BuildContext context) {
    final sales = orders.fold<double>(
      0,
      (sum, order) => sum + order.total,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Admin Dashboard')),
      body: ListView(
        padding: const EdgeInsets.all(15),
        children: [
          adminCard('Food Items', '${foods.length}', Icons.restaurant),
          adminCard('Total Orders', '${orders.length}', Icons.shopping_bag),
          adminCard('Demo Sales', '₹$sales', Icons.currency_rupee),
          const SizedBox(height: 20),
          ...orders.map(
            (order) => ListTile(
              title: Text('Order #${order.id}'),
              subtitle: Text(order.status),
              trailing: Text('₹${order.total}'),
            ),
          ),
        ],
      ),
    );
  }

  Widget adminCard(String title, String value, IconData icon) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: Colors.green, size: 32),
        title: Text(title),
        trailing: Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
      ),
    );
  }
}

// OTHER SERVICES
class ServicePage extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;

  const ServicePage({
    super.key,
    required this.title,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 90, color: color),
            const SizedBox(height: 20),
            Text(
              title,
              style: const TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            const Text('Coming Soon'),
            const SizedBox(height: 20),
            const Text('GoBel Demo Service'),
          ],
        ),
      ),
    );
  }
}
