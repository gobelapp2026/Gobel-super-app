import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const GoBelApp());
}

// FOOD MODEL
class FoodItem {
  String name;
  String category;
  double price;
  String image;
  String description;
  bool available;

  FoodItem({
    required this.name,
    required this.category,
    required this.price,
    required this.image,
    this.description = '',
    this.available = true,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'category': category,
        'price': price,
        'image': image,
        'description': description,
        'available': available,
      };

  factory FoodItem.fromJson(Map<String, dynamic> json) {
    return FoodItem(
      name: json['name'] ?? '',
      category: json['category'] ?? 'All',
      price: (json['price'] as num).toDouble(),
      image: json['image'] ?? '',
      description: json['description'] ?? '',
      available: json['available'] ?? true,
    );
  }
}

// ORDER MODEL
class OrderItem {
  String id;
  String customer;
  String items;
  double total;
  String status;

  OrderItem({
    required this.id,
    required this.customer,
    required this.items,
    required this.total,
    this.status = 'Order Placed',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'customer': customer,
        'items': items,
        'total': total,
        'status': status,
      };

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      id: json['id'],
      customer: json['customer'],
      items: json['items'],
      total: (json['total'] as num).toDouble(),
      status: json['status'],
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

  final List<FoodItem> defaultFoods = [
    FoodItem(
      name: 'Masala Dosa',
      category: 'Breakfast',
      price: 60,
      image: 'https://images.unsplash.com/photo-1589301760014-d929f3979dbc?w=500',
    ),
    FoodItem(
      name: 'Idli Vada',
      category: 'Breakfast',
      price: 40,
      image: 'https://images.unsplash.com/photo-1589301760014-d929f3979dbc?w=500',
    ),
    FoodItem(
      name: 'Veg Meals',
      category: 'Meals',
      price: 100,
      image: 'https://images.unsplash.com/photo-1546833999-b9f581a1996d?w=500',
    ),
    FoodItem(
      name: 'Paneer Biryani',
      category: 'Biryani',
      price: 130,
      image: 'https://images.unsplash.com/photo-1563379091339-03246963d96c?w=500',
    ),
    FoodItem(
      name: 'Chicken Biryani',
      category: 'Biryani',
      price: 160,
      image: 'https://images.unsplash.com/photo-1563379091339-03246963d96c?w=500',
    ),
    FoodItem(
      name: 'Fried Rice',
      category: 'Rice',
      price: 90,
      image: 'https://images.unsplash.com/photo-1603133872878-684f208fb84b?w=500',
    ),
  ];

  @override
  void initState() {
    super.initState();
    loadData();
  }

  // LOAD LOCAL DATA
  Future<void> loadData() async {
    final prefs = await SharedPreferences.getInstance();

    final foodData = prefs.getString('gobel_foods');
    final orderData = prefs.getString('gobel_orders');
    final cartData = prefs.getString('gobel_cart');

    if (foodData != null) {
      foods = (jsonDecode(foodData) as List)
          .map((e) => FoodItem.fromJson(e))
          .toList();
    } else {
      foods = defaultFoods;
    }

    if (orderData != null) {
      orders = (jsonDecode(orderData) as List)
          .map((e) => OrderItem.fromJson(e))
          .toList();
    }

    if (cartData != null) {
      cart = Map<String, int>.from(jsonDecode(cartData));
    }

    hotelName = prefs.getString('gobel_hotel') ?? 'GoBel Food Hotel';

    setState(() {
      loading = false;
    });
  }

  // SAVE DATA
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
    setState(() {
      foods.add(food);
    });
    saveData();
  }

  void updateFood(int index, FoodItem food) {
    setState(() {
      foods[index] = food;
    });
    saveData();
  }

  void deleteFood(int index) {
    final name = foods[index].name;

    setState(() {
      foods.removeAt(index);
      cart.remove(name);
    });

    saveData();
  }

  void addCart(FoodItem food) {
    setState(() {
      cart[food.name] = (cart[food.name] ?? 0) + 1;
    });
    saveData();
  }

  void removeCart(FoodItem food) {
    setState(() {
      if (cart.containsKey(food.name)) {
        cart[food.name] = cart[food.name]! - 1;

        if (cart[food.name]! <= 0) {
          cart.remove(food.name);
        }
      }
    });
    saveData();
  }

  double get total {
    double amount = 0;

    for (var entry in cart.entries) {
      final index = foods.indexWhere((f) => f.name == entry.key);

      if (index != -1) {
        amount += foods[index].price * entry.value;
      }
    }

    return amount;
  }

  int get cartCount =>
      cart.values.fold(0, (sum, quantity) => sum + quantity);

  void placeOrder() {
    if (cart.isEmpty) return;

    final details = cart.entries
        .map((e) => '${e.key} x ${e.value}')
        .join(', ');

    setState(() {
      orders.insert(
        0,
        OrderItem(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          customer: 'Demo Customer',
          items: details,
          total: total,
        ),
      );

      cart.clear();
    });

    saveData();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Demo Order Placed Successfully!')),
    );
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
      home: Scaffold(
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
              icon: Icon(Icons.home),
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
    );
  }

  // HOME PAGE
  Widget homePage() {
    final services = [
      ['Food Delivery', Icons.restaurant, Colors.orange],
      ['Grocery', Icons.local_grocery_store, Colors.green],
      ['Auto & Cab', Icons.local_taxi, Colors.blue],
      ['Parcel', Icons.local_shipping, Colors.purple],
      ['Shopping', Icons.shopping_bag, Colors.pink],
      ['Jobs', Icons.work, Colors.teal],
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'GoBel',
          style: TextStyle(
            fontSize: 27,
            fontWeight: FontWeight.bold,
            color: Colors.green,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_cart),
            onPressed: () {
              setState(() => selectedIndex = 2);
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(15),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              color: Colors.green,
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ನಮಸ್ಕಾರ!',
                  style: TextStyle(
                    fontSize: 25,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'ನಿಮ್ಮ ಊರಿನ ಎಲ್ಲಾ ಸೇವೆಗಳು ಒಂದೇ App ನಲ್ಲಿ',
                  style: TextStyle(color: Colors.white),
                ),
                SizedBox(height: 15),
                Text(
                  'Welcome to GoBel',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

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
              childAspectRatio: 1.35,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemBuilder: (context, index) {
              final service = services[index];

              return InkWell(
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
                        ),
                      ),
                    );
                  }
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: (service[2] as Color).withOpacity(0.12),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        service[1] as IconData,
                        size: 35,
                        color: service[2] as Color,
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

          const SizedBox(height: 25),

          const Text(
            'Popular Food',
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),

          ...foods.take(4).map((food) => foodTile(food)),
        ],
      ),
    );
  }

  // FOOD PAGE
  Widget foodPage() {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Food Delivery'),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(15),
            color: Colors.green.shade50,
            child: Column(
              children: [
                Text(
                  hotelName,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Text('Delicious Food at Your Doorstep'),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search Food...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              onChanged: (value) {
                setState(() {});
              },
            ),
          ),

          Expanded(
            child: ListView.builder(
              itemCount: foods.length,
              itemBuilder: (context, index) {
                return foodTile(foods[index]);
              },
            ),
          ),
        ],
      ),
    );
  }

  // FOOD TILE
  Widget foodTile(FoodItem food) {
    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 6,
      ),
      child: ListTile(
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.network(
            food.image,
            width: 65,
            height: 65,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) =>
                const Icon(Icons.fastfood, size: 40),
          ),
        ),
        title: Text(
          food.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          '${food.category} • ₹${food.price.toStringAsFixed(0)}',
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

  // CART PAGE
  Widget cartPage() {
    return Scaffold(
      appBar: AppBar(title: const Text('My Cart')),
      body: cart.isEmpty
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
                    children: cart.entries.map((entry) {
                      final index = foods.indexWhere(
                        (f) => f.name == entry.key,
                      );

                      if (index == -1) {
                        return const SizedBox();
                      }

                      final food = foods[index];

                      return Card(
                        child: ListTile(
                          title: Text(food.name),
                          subtitle: Text(
                            '₹${food.price} x ${entry.value}',
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                onPressed: () => removeCart(food),
                                icon: const Icon(Icons.remove_circle),
                              ),
                              Text('${entry.value}'),
                              IconButton(
                                onPressed: () => addCart(food),
                                icon: const Icon(Icons.add_circle),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),

                Container(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Text(
                        'Total: ₹${total.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 15),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: placeOrder,
                          child: const Text('PLACE ORDER'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  // OWNER PAGE
  Widget ownerPage() {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hotel Owner Dashboard'),
      ),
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

          ...foods.asMap().entries.map((entry) {
            final index = entry.key;
            final food = entry.value;

            return Card(
              child: ListTile(
                title: Text(food.name),
                subtitle: Text(
                  '₹${food.price} • ${food.category}',
                ),
                trailing: PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'edit') {
                      showFoodForm(index: index);
                    } else {
                      deleteFood(index);
                    }
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(
                      value: 'edit',
                      child: Text('Edit'),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      child: Text('Delete'),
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
                    setState(() {
                      order.status = value;
                    });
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

  // ADD / EDIT FOOD FORM
  void showFoodForm({int? index}) {
    final editing = index != null;
    final oldFood = editing ? foods[index] : null;

    final nameController =
        TextEditingController(text: oldFood?.name ?? '');

    final priceController =
        TextEditingController(
          text: oldFood?.price.toString() ?? '',
        );

    final imageController =
        TextEditingController(text: oldFood?.image ?? '');

    final descriptionController =
        TextEditingController(
          text: oldFood?.description ?? '',
        );

    String category = oldFood?.category ?? 'Breakfast';

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(editing ? 'Edit Food' : 'Add Food'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'Food Name',
                      ),
                    ),

                    TextField(
                      controller: priceController,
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
                        setDialogState(() {
                          category = value!;
                        });
                      },
                    ),

                    TextField(
                      controller: imageController,
                      decoration: const InputDecoration(
                        labelText: 'Image URL',
                      ),
                    ),

                    TextField(
                      controller: descriptionController,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                      ),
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
                    final name = nameController.text.trim();
                    final price = double.tryParse(
                      priceController.text.trim(),
                    );

                    if (name.isEmpty || price == null || price < 0) {
                      return;
                    }

                    final food = FoodItem(
                      name: name,
                      price: price,
                      category: category,
                      image: imageController.text.trim(),
                      description:
                          descriptionController.text.trim(),
                      available: oldFood?.available ?? true,
                    );

                    if (editing) {
                      updateFood(index, food);
                    } else {
                      addFood(food);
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

// DELIVERY PARTNER DEMO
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
          const Card(
            child: ListTile(
              leading: Icon(
                Icons.delivery_dining,
                color: Colors.green,
                size: 35,
              ),
              title: Text('Delivery Dashboard'),
              subtitle: Text('Demo Delivery Partner'),
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Available Orders',
            style: TextStyle(
              fontSize: 20,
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
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ADMIN DEMO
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
          dashboardCard(
            'Total Food Items',
            '${foods.length}',
            Icons.restaurant,
          ),
          dashboardCard(
            'Total Orders',
            '${orders.length}',
            Icons.shopping_bag,
          ),
          dashboardCard(
            'Demo Sales',
            '₹${sales.toStringAsFixed(2)}',
            Icons.currency_rupee,
          ),
          const SizedBox(height: 20),
          const Text(
            'All Orders',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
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

  Widget dashboardCard(
    String title,
    String value,
    IconData icon,
  ) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: Colors.green, size: 32),
        title: Text(title),
        trailing: Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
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

  const ServicePage({
    super.key,
    required this.title,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 90,
              color: Colors.green,
            ),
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
            const Text(
              'GoBel Demo Service',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
