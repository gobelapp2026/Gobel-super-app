import 'dart:async';
import 'package:flutter/material.dart';

void main() {
  runApp(const GoBelApp());
}

// FOOD MODEL

class FoodItem {
  final String name;
  final double price;
  final String imageUrl;
  final String category;

  FoodItem({
    required this.name,
    required this.price,
    this.imageUrl = '',
    this.category = 'Other',
  });
}

// MAIN APP

class GoBelApp extends StatefulWidget {
  const GoBelApp({super.key});

  @override
  State<GoBelApp> createState() => _GoBelAppState();
}

class _GoBelAppState extends State<GoBelApp> {
  final List<FoodItem> foods = [
    FoodItem(name: 'Masala Dosa', price: 60, category: 'Breakfast'),
    FoodItem(name: 'Idli Vada', price: 40, category: 'Breakfast'),
    FoodItem(name: 'Veg Meals', price: 100, category: 'Meals'),
    FoodItem(name: 'Paneer Biryani', price: 130, category: 'Biryani'),
    FoodItem(name: 'Chicken Biryani', price: 160, category: 'Biryani'),
    FoodItem(name: 'Fried Rice', price: 90, category: 'Rice'),
  ];

  final Map<FoodItem, int> cart = {};

  void addToCart(FoodItem food) {
    setState(() {
      cart[food] = (cart[food] ?? 0) + 1;
    });
  }

  void removeFromCart(FoodItem food) {
    setState(() {
      if (!cart.containsKey(food)) return;

      if (cart[food]! > 1) {
        cart[food] = cart[food]! - 1;
      } else {
        cart.remove(food);
      }
    });
  }

  double get total {
    double amount = 0;
    cart.forEach((food, quantity) {
      amount += food.price * quantity;
    });
    return amount;
  }

  int get cartCount {
    return cart.values.fold(0, (a, b) => a + b);
  }

  void openCart(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CartPage(
          cart: cart,
          total: total,
          onAdd: addToCart,
          onRemove: removeFromCart,
        ),
      ),
    );
  }

  void openFoodPage(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FoodPage(
          foods: foods,
          onAdd: addToCart,
          onCartTap: () => openCart(context),
          getCartCount: () => cartCount,
        ),
      ),
    );
  }

  void openOwnerPage(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => OwnerPage(
          onSave: (food) {
            setState(() {
              foods.add(food);
            });
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'GoBel',
      theme: ThemeData(
        primarySwatch: Colors.green,
        scaffoldBackgroundColor: Colors.white,
      ),
      home: HomePage(
        cartCount: cartCount,
        onFoodTap: () => openFoodPage(context),
        onCartTap: () => openCart(context),
        onOwnerTap: () => openOwnerPage(context),
      ),
    );
  }
}

// HOME PAGE

class HomePage extends StatefulWidget {
  final int cartCount;
  final VoidCallback onFoodTap;
  final VoidCallback onCartTap;
  final VoidCallback onOwnerTap;

  const HomePage({
    super.key,
    required this.cartCount,
    required this.onFoodTap,
    required this.onCartTap,
    required this.onOwnerTap,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final PageController pageController = PageController();
  int currentPage = 0;
  Timer? timer;

  final List<String> banners = [
    'assets/banners/GoBel_Food_Delivery_Orange.png',
    'assets/banners/GoBel_Grocery_Green.png',
    'assets/banners/GoBel_Auto_Cab_Blue.png',
    'assets/banners/GoBel_Local_Shopping_Purple.png',
  ];

  @override
  void initState() {
    super.initState();

    timer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (pageController.hasClients) {
        currentPage = (currentPage + 1) % banners.length;

        pageController.animateToPage(
          currentPage,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        title: const Text(
          'GoBel',
          style: TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: widget.onCartTap,
            icon: const Icon(Icons.shopping_cart),
          ),
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 15),
              child: Text('${widget.cartCount}'),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.all(15),
              child: Text(
                'Welcome to GoBel!',
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: TextField(
                readOnly: true,
                onTap: widget.onFoodTap,
                decoration: InputDecoration(
                  hintText: 'Search food, grocery and more...',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              height: 180,
              child: PageView.builder(
                controller: pageController,
                itemCount: banners.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(15),
                      child: Image.asset(
                        banners[index],
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: Colors.green.shade100,
                            child: const Center(
                              child: Text('GoBel Services'),
                            ),
                          );
                        },
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 25),

            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 15),
              child: Text(
                'Our Services',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 15),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: GridView.count(
                crossAxisCount: 3,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                children: [
                  ServiceCard(
                    title: 'Food Delivery',
                    icon: Icons.restaurant,
                    color: Colors.orange,
                    onTap: widget.onFoodTap,
                  ),
                  ServiceCard(
                    title: 'Grocery',
                    icon: Icons.shopping_basket,
                    color: Colors.green,
                    onTap: () => showComingSoon(context, 'Grocery'),
                  ),
                  ServiceCard(
                    title: 'Auto & Cab',
                    icon: Icons.local_taxi,
                    color: Colors.blue,
                    onTap: () => showComingSoon(context, 'Auto & Cab'),
                  ),
                  ServiceCard(
                    title: 'Parcel',
                    icon: Icons.local_shipping,
                    color: Colors.purple,
                    onTap: () => showComingSoon(context, 'Parcel'),
                  ),
                  ServiceCard(
                    title: 'Local Shopping',
                    icon: Icons.shopping_bag,
                    color: Colors.pink,
                    onTap: () => showComingSoon(context, 'Local Shopping'),
                  ),
                  ServiceCard(
                    title: 'Jobs',
                    icon: Icons.work,
                    color: Colors.teal,
                    onTap: () => showComingSoon(context, 'Jobs'),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            Padding(
              padding: const EdgeInsets.all(15),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: widget.onOwnerTap,
                  icon: const Icon(Icons.store),
                  label: const Text('Hotel Owner - Add Food'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.all(15),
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

// SERVICE CARD

class ServiceCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const ServiceCard({
    super.key,
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        decoration: BoxDecoration(
          color: color.withOpacity(0.10),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 35, color: color),
            const SizedBox(height: 10),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// COMING SOON

void showComingSoon(BuildContext context, String service) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text('$service service coming soon!'),
    ),
  );
}

// FOOD PAGE

class FoodPage extends StatefulWidget {
  final List<FoodItem> foods;
  final Function(FoodItem) onAdd;
  final VoidCallback onCartTap;
  final int Function() getCartCount;

  const FoodPage({
    super.key,
    required this.foods,
    required this.onAdd,
    required this.onCartTap,
    required this.getCartCount,
  });

  @override
  State<FoodPage> createState() => _FoodPageState();
}

class _FoodPageState extends State<FoodPage> {
  final TextEditingController searchController = TextEditingController();

  String searchText = '';
  String selectedCategory = 'All';

  final List<String> categories = [
    'All',
    'Breakfast',
    'Meals',
    'Biryani',
    'Rice',
    'Other',
  ];

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filteredFoods = widget.foods.where((food) {
      final matchesSearch =
          food.name.toLowerCase().contains(searchText.toLowerCase());

      final matchesCategory = selectedCategory == 'All' ||
          food.category == selectedCategory;

      return matchesSearch && matchesCategory;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Food Delivery'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: widget.onCartTap,
            icon: const Icon(Icons.shopping_cart),
          ),
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 15),
              child: Text('${widget.getCartCount()}'),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: searchController,
              onChanged: (value) {
                setState(() {
                  searchText = value;
                });
              },
              decoration: InputDecoration(
                hintText: 'Search food...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  onPressed: () {
                    searchController.clear();
                    setState(() {
                      searchText = '';
                    });
                  },
                  icon: const Icon(Icons.clear),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
          ),

          SizedBox(
            height: 50,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final category = categories[index];

                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  child: ChoiceChip(
                    label: Text(category),
                    selected: selectedCategory == category,
                    onSelected: (_) {
                      setState(() {
                        selectedCategory = category;
                      });
                    },
                  ),
                );
              },
            ),
          ),

          Expanded(
            child: filteredFoods.isEmpty
                ? const Center(
                    child: Text(
                      'No Food Found',
                      style: TextStyle(fontSize: 20),
                    ),
                  )
                : ListView.builder(
                    itemCount: filteredFoods.length,
                    itemBuilder: (context, index) {
                      final food = filteredFoods[index];

                      return Card(
                        margin: const EdgeInsets.all(10),
                        child: ListTile(
                          leading: food.imageUrl.isNotEmpty
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.network(
                                    food.imageUrl,
                                    width: 60,
                                    height: 60,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      return const Icon(
                                        Icons.fastfood,
                                        size: 40,
                                      );
                                    },
                                  ),
                                )
                              : const Icon(
                                  Icons.fastfood,
                                  size: 40,
                                  color: Colors.green,
                                ),
                          title: Text(
                            food.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Text(
                            '₹${food.price.toStringAsFixed(0)}',
                          ),
                          trailing: ElevatedButton(
                            onPressed: () {
                              widget.onAdd(food);
                              setState(() {});

                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('${food.name} added to cart'),
                                  duration: const Duration(seconds: 1),
                                ),
                              );
                            },
                            child: const Text('ADD'),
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

// OWNER PAGE

class OwnerPage extends StatefulWidget {
  final Function(FoodItem) onSave;

  const OwnerPage({
    super.key,
    required this.onSave,
  });

  @override
  State<OwnerPage> createState() => _OwnerPageState();
}

class _OwnerPageState extends State<OwnerPage> {
  final nameController = TextEditingController();
  final priceController = TextEditingController();
  final imageController = TextEditingController();

  String selectedCategory = 'Other';

  final List<String> categories = [
    'Breakfast',
    'Meals',
    'Biryani',
    'Rice',
    'Other',
  ];

  void saveFood() {
    final name = nameController.text.trim();
    final price = double.tryParse(priceController.text.trim());

    if (name.isEmpty || price == null || price <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter valid food name and price'),
        ),
      );
      return;
    }

    widget.onSave(
      FoodItem(
        name: name,
        price: price,
        imageUrl: imageController.text.trim(),
        category: selectedCategory,
      ),
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Food added successfully!'),
      ),
    );

    Navigator.pop(context);
  }

  @override
  void dispose() {
    nameController.dispose();
    priceController.dispose();
    imageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hotel Owner'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Add New Food',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 25),

            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Food Name',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: priceController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ), ),
              decoration: const InputDecoration(
                labelText: 'Food Price',
                prefixText: '₹ ',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: imageController,
              decoration: const InputDecoration(
                labelText: 'Food Image URL (Optional)',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              'Select Category',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            DropdownButtonFormField<String>(
              value: selectedCategory,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
              ),
              items: categories.map((category) {
                return DropdownMenuItem<String>(
                  value: category,
                  child: Text(category),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    selectedCategory = value;
                  });
                }
              },
            ),

            const SizedBox(height: 25),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: saveFood,
                icon: const Icon(Icons.save),
                label: const Text('SAVE FOOD'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(15),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// CART PAGE

class CartPage extends StatefulWidget {
  final Map<FoodItem, int> cart;
  final double total;
  final Function(FoodItem) onAdd;
  final Function(FoodItem) onRemove;

  const CartPage({
    super.key,
    required this.cart,
    required this.total,
    required this.onAdd,
    required this.onRemove,
  });

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  @override
  Widget build(BuildContext context) {
    final items = widget.cart.entries.toList();

    double currentTotal = 0;

    for (final entry in items) {
      currentTotal += entry.key.price * entry.value;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Cart'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: items.isEmpty
          ? const Center(
              child: Text(
                'Your cart is empty!',
                style: TextStyle(fontSize: 20),
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final food = items[index].key;
                      final quantity = items[index].value;

                      return Card(
                        margin: const EdgeInsets.all(10),
                        child: ListTile(
                          title: Text(
                            food.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Text(
                            '₹${food.price.toStringAsFixed(0)} x $quantity',
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                onPressed: () {
                                  widget.onRemove(food);
                                  setState(() {});
                                },
                                icon: const Icon(
                                  Icons.remove_circle,
                                  color: Colors.red,
                                ),
                              ),
                              Text('$quantity'),
                              IconButton(
                                onPressed: () {
                                  widget.onAdd(food);
                                  setState(() {});
                                },
                                icon: const Icon(
                                  Icons.add_circle,
                                  color: Colors.green,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total Amount',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '₹${currentTotal.toStringAsFixed(0)}',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 15),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Order booking is coming soon!',
                                ),
                              ),
                            );
                          },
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
}
   
