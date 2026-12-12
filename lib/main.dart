import 'dart:async';
import 'package:flutter/material.dart';

void main() {
  runApp(const GoBelApp());
}

class FoodItem {
  final String name;
  final double price;
  final String imageUrl;

  FoodItem({
    required this.name,
    required this.price,
    this.imageUrl = '',
  });
}

class GoBelApp extends StatefulWidget {
  const GoBelApp({super.key});

  @override
  State<GoBelApp> createState() => _GoBelAppState();
}

class _GoBelAppState extends State<GoBelApp> {
  final List<FoodItem> foods = [
    FoodItem(name: 'Masala Dosa', price: 60),
    FoodItem(name: 'Idli Vada', price: 40),
    FoodItem(name: 'Veg Meals', price: 100),
    FoodItem(name: 'Paneer Biryani', price: 130),
    FoodItem(name: 'Chicken Biryani', price: 160),
    FoodItem(name: 'Fried Rice', price: 90),
  ];

  final Map<FoodItem, int> cart = {};

  void addFood(FoodItem food) {
    setState(() {
      foods.add(food);
    });
  }

  void addToCart(FoodItem food) {
    setState(() {
      cart[food] = (cart[food] ?? 0) + 1;
    });
  }

  void removeFromCart(FoodItem food) {
    setState(() {
      if (cart.containsKey(food)) {
        if (cart[food] == 1) {
          cart.remove(food);
        } else {
          cart[food] = cart[food]! - 1;
        }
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

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'GoBel',
      theme: ThemeData(
        colorSchemeSeed: Colors.green,
        useMaterial3: true,
      ),
      home: HomePage(
        foods: foods,
        cart: cart,
        onAddFood: addFood,
        onAddToCart: addToCart,
        onRemoveFromCart: removeFromCart,
        total: total,
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  final List<FoodItem> foods;
  final Map<FoodItem, int> cart;
  final Function(FoodItem) onAddFood;
  final Function(FoodItem) onAddToCart;
  final Function(FoodItem) onRemoveFromCart;
  final double total;

  const HomePage({
    super.key,
    required this.foods,
    required this.cart,
    required this.onAddFood,
    required this.onAddToCart,
    required this.onRemoveFromCart,
    required this.total,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final PageController controller = PageController();
  int currentBanner = 0;
  Timer? timer;

  final List<String> bannerImages = [
    'assets/banners/GoBel_Food_Delivery_Orange.png',
    'assets/banners/GoBel_Grocery_Green.png',
    'assets/banners/GoBel_Auto_Cab_Blue.png',
    'assets/banners/GoBel_Local_Shopping_Purple.png',
  ];

  @override
  void initState() {
    super.initState();

    timer = Timer.periodic(const Duration(seconds: 3), (t) {
      if (!controller.hasClients) return;

      currentBanner = (currentBanner + 1) % bannerImages.length;

      controller.animateToPage(
        currentBanner,
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final services = [
      ['Food Delivery', Icons.restaurant, Colors.orange],
      ['Grocery', Icons.shopping_basket, Colors.green],
      ['Auto & Cab', Icons.local_taxi, Colors.blue],
      ['Parcel', Icons.local_shipping, Colors.purple],
      ['Local Shopping', Icons.store, Colors.pink],
      ['Jobs', Icons.work, Colors.teal],
    ];

    int cartCount = widget.cart.values.fold(0, (a, b) => a + b);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'GoBel',
          style: TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Badge(
              label: Text('$cartCount'),
              child: const Icon(Icons.shopping_cart),
            ),
            onPressed: () => openCart(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 12),

            SizedBox(
              height: 180,
              child: PageView.builder(
                controller: controller,
                itemCount: bannerImages.length,
                onPageChanged: (index) {
                  setState(() {
                    currentBanner = index;
                  });
                },
                itemBuilder: (context, index) {
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Image.asset(
                      bannerImages[index],
                      width: double.infinity,
                      height: 180,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: Colors.grey.shade300,
                          alignment: Alignment.center,
                          child: const Text(
                            'Banner Image Not Found',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 20),

            const Padding(
              padding: EdgeInsets.all(15),
              child: Text(
                'ನಮಸ್ಕಾರ! GoBel ಗೆ ಸ್ವಾಗತ',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 15),
              child: Text(
                'ನಿಮ್ಮ ಊರಿನ ಎಲ್ಲಾ ಸೇವೆಗಳು ಒಂದೇ App ನಲ್ಲಿ',
              ),
            ),

            const Padding(
              padding: EdgeInsets.all(15),
              child: Text(
                'Our Services',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            GridView.builder(
              padding: const EdgeInsets.all(12),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: services.length,
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.2,
              ),
              itemBuilder: (context, index) {
                final service = services[index];

                return InkWell(
                  onTap: () {
                    if (index == 0) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => FoodPage(
                            foods: widget.foods,
                            onAdd: widget.onAddToCart,
                            onCart: () => openCart(context),
                          ),
                        ),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            '${service[0]} – Coming Soon!',
                          ),
                        ),
                      );
                    }
                  },
                  child: Card(
                    color: (service[2] as Color).withOpacity(0.12),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          service[1] as IconData,
                          size: 42,
                          color: service[2] as Color,
                        ),
                        const SizedBox(height: 10),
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

            Padding(
              padding: const EdgeInsets.all(15),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.store),
                  label: const Text('Hotel Owner – Add Food'),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => OwnerPage(
                          onAddFood: widget.onAddFood,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void openCart(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CartPage(
          cart: widget.cart,
          total: widget.total,
          onAdd: widget.onAddToCart,
          onRemove: widget.onRemoveFromCart,
        ),
      ),
    );
  }
}

// FOOD PAGE WITH SEARCH AND CATEGORIES

class FoodPage extends StatefulWidget {
  final List<FoodItem> foods;
  final Function(FoodItem) onAdd;
  final VoidCallback onCart;

  const FoodPage({
    super.key,
    required this.foods,
    required this.onAdd,
    required this.onCart,
  });

  @override
  State<FoodPage> createState() => _FoodPageState();
}

class _FoodPageState extends State<FoodPage> {
  final TextEditingController searchController =
      TextEditingController();

  String searchText = '';
  String selectedCategory = 'All';

  final List<String> categories = [
    'All',
    'Breakfast',
    'Meals',
    'Biryani',
    'Rice',
  ];

  bool matchesCategory(FoodItem food) {
    final name = food.name.toLowerCase();

    switch (selectedCategory) {
      case 'Breakfast':
        return name.contains('dosa') ||
            name.contains('idli') ||
            name.contains('vada');

      case 'Meals':
        return name.contains('meals');

      case 'Biryani':
        return name.contains('biryani');

      case 'Rice':
        return name.contains('rice');

      default:
        return true;
    }
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filteredFoods = widget.foods.where((food) {
      final matchesSearch = food.name
          .toLowerCase()
          .contains(searchText.toLowerCase());

      return matchesSearch && matchesCategory(food);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Food Delivery'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_cart),
            onPressed: widget.onCart,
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
                hintText: 'Search Food...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    searchController.clear();
                    setState(() {
                      searchText = '';
                    });
                  },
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
              padding: const EdgeInsets.symmetric(horizontal: 10),
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final category = categories[index];
                final selected = selectedCategory == category;

                return Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                  ),
                  child: ChoiceChip(
                    label: Text(category),
                    selected: selected,
                    selectedColor: Colors.green,
                    labelStyle: TextStyle(
                      color: selected ? Colors.white : Colors.black,
                      fontWeight: FontWeight.bold,
                    ),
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

          const SizedBox(height: 8),

          Expanded(
            child: filteredFoods.isEmpty
                ? const Center(
                    child: Text(
                      'Food Not Found!',
                      style: TextStyle(fontSize: 18),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: filteredFoods.length,
                    itemBuilder: (context, index) {
                      final food = filteredFoods[index];

                      return Card(
                        child: ListTile(
                          leading: food.imageUrl.isNotEmpty
                              ? Image.network(
                                  food.imageUrl,
                                  width: 50,
                                  height: 50,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) =>
                                      const Icon(
                                    Icons.restaurant,
                                    size: 35,
                                  ),
                                )
                              : const CircleAvatar(
                                  backgroundColor: Colors.orange,
                                  child: Icon(
                                    Icons.restaurant,
                                    color: Colors.white,
                                  ),
                                ),
                          title: Text(food.name),
                          subtitle: Text(
                            '₹${food.price.toStringAsFixed(0)}',
                          ),
                          trailing: ElevatedButton(
                            onPressed: () {
                              widget.onAdd(food);

                              ScaffoldMessenger.of(context)
                                  .showSnackBar(
                                SnackBar(
                                  content: Text(
                                    '${food.name} added to cart',
                                  ),
                                ),
                              );
                            },
                            child: const Text('Add'),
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

// HOTEL OWNER PAGE

class OwnerPage extends StatefulWidget {
  final Function(FoodItem) onAddFood;

  const OwnerPage({
    super.key,
    required this.onAddFood,
  });

  @override
  State<OwnerPage> createState() => _OwnerPageState();
}

class _OwnerPageState extends State<OwnerPage> {
  final nameController = TextEditingController();
  final priceController = TextEditingController();
  final imageController = TextEditingController();

  @override
  void dispose() {
    nameController.dispose();
    priceController.dispose();
    imageController.dispose();
    super.dispose();
  }

  void saveFood() {
    final name = nameController.text.trim();
    final price = double.tryParse(priceController.text.trim());

    if (name.isEmpty || price == null || price <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('ಸರಿಯಾದ Food Name ಮತ್ತು Price ನೀಡಿ'),
        ),
      );
      return;
    }

    widget.onAddFood(
      FoodItem(
        name: name,
        price: price,
        imageUrl: imageController.text.trim(),
      ),
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Food Successfully Added!'),
      ),
    );

    nameController.clear();
    priceController.clear();
    imageController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hotel Owner'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Icon(
              Icons.restaurant_menu,
              size: 65,
              color: Colors.green,
            ),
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
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Food Price (₹)',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: imageController,
              decoration: const InputDecoration(
                labelText: 'Food Image URL (Optional)',
                hintText: 'https://example.com/food.jpg',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 25),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: saveFood,
                icon: const Icon(Icons.add),
                label: const Text('Add Food'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// CART PAGE

class CartPage extends StatelessWidget {
  final Map<FoodItem, int> cart;
  final
