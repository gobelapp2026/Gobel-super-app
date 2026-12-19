import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const GoBelApp());
}

class Food {
  final String id;
  final String hotelId;
  String name;
  String category;
  double price;
  String image;
  String description;
  bool veg;

  Food({
    required this.id,
    required this.hotelId,
    required this.name,
    required this.category,
    required this.price,
    required this.image,
    this.description = '',
    this.veg = true,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'hotelId': hotelId,
        'name': name,
        'category': category,
        'price': price,
        'image': image,
        'description': description,
        'veg': veg,
      };

  factory Food.fromJson(Map<String, dynamic> j) => Food(
        id: j['id'],
        hotelId: j['hotelId'] ?? 'h1',
        name: j['name'],
        category: j['category'],
        price: (j['price'] as num).toDouble(),
        image: j['image'],
        description: j['description'] ?? '',
        veg: j['veg'] ?? true,
      );
}

class Hotel {
  final String id;
  String name;
  String image;
  String location;
  double rating;
  int deliveryTime;
  String offer;

  Hotel({
    required this.id,
    required this.name,
    required this.image,
    required this.location,
    required this.rating,
    required this.deliveryTime,
    required this.offer,
  });
}

class GoBelApp extends StatefulWidget {
  const GoBelApp({super.key});

  @override
  State<GoBelApp> createState() => _GoBelAppState();
}

class _GoBelAppState extends State<GoBelApp> {
  int tab = 0;
  bool loading = true;
  String search = '';
  String selectedCategory = 'All';
  String location = 'Select your location';

  final PageController bannerController = PageController();
  Timer? timer;
  int bannerIndex = 0;

  final List<String> banners = [
    'assets/banners/GoBel_Food_Delivery_Orange.png',
    'assets/banners/GoBel_Grocery_Green.png',
    'assets/banners/GoBel_Auto_Cab_Blue.png',
    'assets/banners/GoBel_Local_Shopping_Purple.png',
  ];

  final List<Hotel> hotels = [
    Hotel(
      id: 'h1',
      name: 'GoBel Family Restaurant',
      image:
          'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?w=700',
      location: 'Gokak',
      rating: 4.5,
      deliveryTime: 25,
      offer: '20% OFF',
    ),
    Hotel(
      id: 'h2',
      name: 'Spice Garden',
      image:
          'https://images.unsplash.com/photo-1552566626-52f8b828add9?w=700',
      location: 'Gokak',
      rating: 4.3,
      deliveryTime: 30,
      offer: 'Free Delivery',
    ),
    Hotel(
      id: 'h3',
      name: 'Royal Biryani House',
      image:
          'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?w=700',
      location: 'Gokak',
      rating: 4.6,
      deliveryTime: 35,
      offer: '10% OFF',
    ),
    Hotel(
      id: 'h4',
      name: 'South Indian Cafe',
      image:
          'https://images.unsplash.com/photo-1559339352-11d035aa65de?w=700',
      location: 'Gokak',
      rating: 4.2,
      deliveryTime: 20,
      offer: 'Special Offer',
    ),
  ];

  List<Food> foods = [];
  Map<String, int> cart = {};
  List<Map<String, dynamic>> orders = [];

  final List<Food> defaultFoods = [
    Food(
      id: 'f1',
      hotelId: 'h1',
      name: 'Masala Dosa',
      category: 'Dosa',
      price: 60,
      image:
          'https://images.unsplash.com/photo-1589301760014-d929f3979dbc?w=600',
      description: 'Crispy dosa served with chutney and sambar.',
    ),
    Food(
      id: 'f2',
      hotelId: 'h4',
      name: 'Idli Vada',
      category: 'Breakfast',
      price: 40,
      image:
          'https://images.unsplash.com/photo-1589301760014-d929f3979dbc?w=600',
      description: 'Soft idli and crispy vada.',
    ),
    Food(
      id: 'f3',
      hotelId: 'h1',
      name: 'Veg Meals',
      category: 'Meals',
      price: 100,
      image:
          'https://images.unsplash.com/photo-1546833999-b9f581a1996d?w=600',
      description: 'Traditional South Indian meals.',
    ),
    Food(
      id: 'f4',
      hotelId: 'h3',
      name: 'Chicken Biryani',
      category: 'Biryani',
      price: 160,
      image:
          'https://images.unsplash.com/photo-1563379091339-03246963d96c?w=600',
      description: 'Aromatic chicken biryani.',
      veg: false,
    ),
    Food(
      id: 'f5',
      hotelId: 'h3',
      name: 'Paneer Biryani',
      category: 'Biryani',
      price: 130,
      image:
          'https://images.unsplash.com/photo-1563379091339-03246963d96c?w=600',
      description: 'Delicious paneer biryani.',
    ),
    Food(
      id: 'f6',
      hotelId: 'h2',
      name: 'Veg Fried Rice',
      category: 'Rice',
      price: 90,
      image:
          'https://images.unsplash.com/photo-1603133872878-684f208fb84b?w=600',
      description: 'Fresh vegetable fried rice.',
    ),
    Food(
      id: 'f7',
      hotelId: 'h2',
      name: 'French Fries',
      category: 'Snacks',
      price: 80,
      image:
          'https://images.unsplash.com/photo-1573080496219-bb080dd4f877?w=600',
      description: 'Crispy golden fries.',
    ),
    Food(
      id: 'f8',
      hotelId: 'h4',
      name: 'Cold Coffee',
      category: 'Drinks',
      price: 70,
      image:
          'https://images.unsplash.com/photo-1461023058943-07fcbe16d735?w=600',
      description: 'Chilled cold coffee.',
    ),
    Food(
      id: 'f9',
      hotelId: 'h1',
      name: 'Veg Burger',
      category: 'Burger',
      price: 100,
      image:
          'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=600',
      description: 'Fresh vegetable burger.',
    ),
    Food(
      id: 'f10',
      hotelId: 'h2',
      name: 'Margherita Pizza',
      category: 'Pizza',
      price: 150,
      image:
          'https://images.unsplash.com/photo-1579751626657-72bc17010498?w=600',
      description: 'Cheesy vegetarian pizza.',
    ),
  ];

  final List<Map<String, dynamic>> categories = [
    {'name': 'All', 'icon': Icons.apps},
    {'name': 'Dosa', 'icon': Icons.breakfast_dining},
    {'name': 'Biryani', 'icon': Icons.rice_bowl},
    {'name': 'Meals', 'icon': Icons.lunch_dining},
    {'name': 'Burger', 'icon': Icons.lunch_dining},
    {'name': 'Pizza', 'icon': Icons.local_pizza},
    {'name': 'Snacks', 'icon': Icons.fastfood},
    {'name': 'Drinks', 'icon': Icons.local_cafe},
  ];

  @override
  void initState() {
    super.initState();
    loadData();
  }

  @override
  void dispose() {
    timer?.cancel();
    bannerController.dispose();
    super.dispose();
  }

  Future<void> loadData() async {
    final prefs = await SharedPreferences.getInstance();

    try {
      final savedFoods = prefs.getString('gobel_foods');
      final savedCart = prefs.getString('gobel_cart');
      final savedOrders = prefs.getString('gobel_orders');

      foods = savedFoods == null
          ? defaultFoods
          : (jsonDecode(savedFoods) as List)
              .map((e) => Food.fromJson(e))
              .toList();

      if (savedCart != null) {
        cart = Map<String, int>.from(jsonDecode(savedCart));
      }

      if (savedOrders != null) {
        orders = List<Map<String, dynamic>>.from(
          jsonDecode(savedOrders),
        );
      }

      location = prefs.getString('gobel_location') ?? location;
    } catch (_) {
      foods = defaultFoods;
      cart = {};
      orders = [];
    }

    if (mounted) {
      setState(() => loading = false);
      startTimer();
    }
  }

  Future<void> saveData() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      'gobel_foods',
      jsonEncode(foods.map((e) => e.toJson()).toList()),
    );

    await prefs.setString('gobel_cart', jsonEncode(cart));
    await prefs.setString('gobel_orders', jsonEncode(orders));
    await prefs.setString('gobel_location', location);
  }

  void startTimer() {
    timer?.cancel();

    timer = Timer.periodic(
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

  int qty(Food food) => cart[food.id] ?? 0;

  int get cartCount =>
      cart.values.fold(0, (sum, value) => sum + value);

  double get subtotal {
    double total = 0;

    for (final entry in cart.entries) {
      final index = foods.indexWhere((f) => f.id == entry.key);
      if (index != -1) {
        total += foods[index].price * entry.value;
      }
    }

    return total;
  }

  double get deliveryCharge => cart.isEmpty ? 0 : 20;

  double get total => subtotal + deliveryCharge;

  void addCart(Food food) {
    setState(() {
      cart[food.id] = qty(food) + 1;
    });
    saveData();
  }

  void removeCart(Food food) {
    setState(() {
      if (qty(food) <= 1) {
        cart.remove(food.id);
      } else {
        cart[food.id] = qty(food) - 1;
      }
    });
    saveData();
  }

  void placeOrder() {
    if (cart.isEmpty) return;

    final details = cart.entries.map((entry) {
      final food = foods.firstWhere((f) => f.id == entry.key);
      return '${food.name} x ${entry.value}';
    }).join(', ');

    setState(() {
      orders.insert(0, {
        'id': DateTime.now().millisecondsSinceEpoch.toString(),
        'items': details,
        'total': total,
        'status': 'Order Placed',
        'date': DateTime.now().toString(),
      });

      cart.clear();
      tab = 3;
    });

    saveData();
    message('Demo Order Placed Successfully!');
  }

  void message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  Hotel hotelById(String id) {
    return hotels.firstWhere(
      (h) => h.id == id,
      orElse: () => hotels.first,
    );
  }

  List<Food> get filteredFoods {
    return foods.where((food) {
      final matchesSearch =
          food.name.toLowerCase().contains(search.toLowerCase()) ||
          food.category.toLowerCase().contains(search.toLowerCase());

      final matchesCategory =
          selectedCategory == 'All' ||
          food.category == selectedCategory;

      return matchesSearch && matchesCategory;
    }).toList();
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
      explorePage(),
      cartPage(),
      ordersPage(),
      profilePage(),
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
          if (tab != 0) {
            setState(() => tab = 0);
          } else {
            message('GoBel Home Page');
          }
        },
        child: Scaffold(
          body: IndexedStack(
            index: tab,
            children: pages,
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: tab,
            onDestinationSelected: (value) {
              setState(() => tab = value);
            },
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home),
                label: 'Home',
              ),
              NavigationDestination(
                icon: Icon(Icons.explore_outlined),
                label: 'Explore',
              ),
              NavigationDestination(
                icon: Icon(Icons.shopping_cart_outlined),
                label: 'Cart',
              ),
              NavigationDestination(
                icon: Icon(Icons.receipt_long),
                label: 'Orders',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline),
                label: 'Profile',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget homePage() {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 15, 16, 8),
                child: Row(
                  children: [
                    const Icon(
                      Icons.location_on,
                      color: Colors.green,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: InkWell(
                        onTap: changeLocation,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Delivering to',
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 12,
                              ),
                            ),
                            Text(
                              location,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    CircleAvatar(
                      backgroundColor: Colors.green.shade100,
                      child: const Icon(
                        Icons.person,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(15),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Search food or restaurants...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: const Icon(Icons.tune),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  onChanged: (value) {
                    setState(() => search = value);
                  },
                  onSubmitted: (_) {
                    setState(() => tab = 1);
                  },
                ),
              ),
            ),

            SliverToBoxAdapter(child: bannerSlider()),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 22, 16, 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'What would you like?',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    TextButton(
                      onPressed: () => setState(() => tab = 1),
                      child: const Text('See All'),
                    ),
                  ],
                ),
              ),
            ),

            SliverToBoxAdapter(child: categorySlider()),

            SliverToBoxAdapter(
              child: sectionTitle(
                'Popular Restaurants',
                () => setState(() => tab = 1),
              ),
            ),

            SliverToBoxAdapter(
              child: SizedBox(
                height: 225,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: hotels.length,
                  itemBuilder: (context, index) {
                    return hotelCard(hotels[index], true);
                  },
                ),
              ),
            ),

            SliverToBoxAdapter(
              child: sectionTitle(
                'Popular Food',
                () => setState(() => tab = 1),
              ),
            ),

            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => foodCard(foods[index]),
                  childCount: foods.length > 4 ? 4 : foods.length,
                ),
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.78,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
              ),
            ),

            const SliverToBoxAdapter(
              child: SizedBox(height: 25),
            ),
          ],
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
                margin: const EdgeInsets.symmetric(horizontal: 14),
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  color: Colors.green.shade100,
                ),
                child: Image.asset(
                  banners[index],
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) {
                    return Container(
                      alignment: Alignment.center,
                      color: Colors.green.shade100,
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
            (i) => Container(
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: bannerIndex == i ? 18 : 7,
              height: 7,
              decoration: BoxDecoration(
                color: bannerIndex == i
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

  Widget categorySlider() {
    return SizedBox(
      height: 105,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final category = categories[index];
          final name = category['name'] as String;

          return InkWell(
            onTap: () {
              setState(() {
                selectedCategory = name;
                tab = 1;
              });
            },
            child: Container(
              width: 78,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 31,
                    backgroundColor: Colors.green.shade50,
                    child: Icon(
                      category['icon'] as IconData,
                      color: Colors.green,
                      size: 29,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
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

  Widget sectionTitle(String title, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          TextButton(
            onPressed: onTap,
            child: const Text('See All'),
          ),
        ],
      ),
    );
  }

  Widget hotelCard(Hotel hotel, bool horizontal) {
    return InkWell(
      onTap: () => openHotel(hotel),
      child: Container(
        width: 265,
        margin: const EdgeInsets.only(right: 12, bottom: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 5,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(15),
                  ),
                  child: networkImage(
                    hotel.image,
                    double.infinity,
                    130,
                  ),
                ),
                Positioned(
                  top: 10,
                  left: 10,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.green,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      hotel.offer,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    hotel.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      const Icon(
                        Icons.star,
                        color: Colors.orange,
                        size: 16,
                      ),
                      Text(' ${hotel.rating}'),
                      const Spacer(),
                      Text('${hotel.deliveryTime} min'),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget foodCard(Food food) {
    return InkWell(
      onTap: () => openFood(food),
      child: Card(
        clipBehavior: Clip.antiAlias,
        elevation: 1,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: networkImage(food.image, double.infinity, 140),
                  ),
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Icon(
                      Icons.circle,
                      size: 14,
                      color: food.veg ? Colors.green : Colors.red,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(9),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    food.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '₹${food.price.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                  const SizedBox(height: 4),
                  SizedBox(
                    width: double.infinity,
                    height: 34,
                    child: OutlinedButton(
                      onPressed: () => addCart(food),
                      child: const Text('ADD'),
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

  Widget networkImage(String url, double width, double height) {
    return Image.network(
      url,
      width: width,
      height: height,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) {
        return Container(
          width: width,
          height: height,
          color: Colors.green.shade50,
          child: const Icon(
            Icons.restaurant,
            size: 45,
            color: Colors.green,
          ),
        );
      },
    );
  }

  void openHotel(Hotel hotel) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => HotelPage(
          hotel: hotel,
          foods: foods.where((f) => f.hotelId == hotel.id).toList(),
          addCart: addCart,
          openFood: openFood,
        ),
      ),
    );
  }

  void openFood(Food food) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FoodDetailsPage(
          food: food,
          quantity: qty(food),
          add: () => addCart(food),
          remove: () => removeCart(food),
        ),
      ),
    );
  }

  Widget explorePage() {
    return Scaffold(
      appBar: AppBar(title: const Text('Explore Food')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search food...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                setState(() => search = value);
              },
            ),
          ),
          SizedBox(
            height: 50,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: categories.map((c) {
                final name = c['name'] as String;

                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text(name),
                    selected: selectedCategory == name,
                    onSelected: (_) {
                      setState(() => selectedCategory = name);
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: filteredFoods.isEmpty
                ? const Center(child: Text('No food found'))
                : GridView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: filteredFoods.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.78,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemBuilder: (context, index) {
                      return foodCard(filteredFoods[index]);
                    },
                  ),
          ),
          sectionTitle('Restaurants', () {}),
        ],
      ),
    );
  }

  Widget cartPage() {
    final items = foods.where((f) => cart.containsKey(f.id)).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('My Cart')),
      body: items.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.shopping_cart_outlined,
                    size: 80,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Your Cart is Empty',
                    style: TextStyle(fontSize: 20),
                  ),
                ],
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(10),
                    children: items.map((food) {
                      return Card(
                        child: ListTile(
                          leading: networkImage(food.image, 60, 60),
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
                              Text('${qty(food)}'),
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
                    }).toList(),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 5,
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      priceRow('Subtotal', subtotal),
                      priceRow('Delivery Charge', deliveryCharge),
                      const Divider(),
                      priceRow('Total', total, bold: true),
                      const SizedBox(height: 12),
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

  Widget priceRow(
    String label,
    double amount, {
    bool bold = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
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

  Widget ordersPage() {
    return Scaffold(
      appBar: AppBar(title: const Text('My Orders')),
      body: orders.isEmpty
          ? const Center(child: Text('No Orders Yet'))
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: orders.length,
              itemBuilder: (context, index) {
                final order = orders[index];

                return Card(
                  child: ListTile(
                    leading: const CircleAvatar(
                      child: Icon(Icons.receipt_long),
                    ),
                    title: Text('Order #${order['id']}'),
                    subtitle: Text(
                      '${order['items']}\n${order['status']}',
                    ),
                    isThreeLine: true,
                    trailing: Text(
                      '₹${order['total']}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }

  Widget profilePage() {
    return Scaffold(
      appBar: AppBar(title: const Text('My Profile')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const CircleAvatar(
            radius: 45,
            child: Icon(Icons.person, size: 50),
          ),
          const SizedBox(height: 15),
          const Center(
            child: Text(
              'Welcome to GoBel',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 20),
          ListTile(
            leading: const Icon(Icons.location_on),
            title: const Text('Delivery Location'),
            subtitle: Text(location),
            trailing: const Icon(Icons.edit),
            onTap: changeLocation,
          ),
          ListTile(
            leading: const Icon(Icons.receipt_long),
            title: const Text('My Orders'),
            onTap: () => setState(() => tab = 3),
          ),
          ListTile(
            leading: const Icon(Icons.shopping_cart),
            title: const Text('My Cart'),
            onTap: () => setState(() => tab = 2),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About GoBel'),
            subtitle: const Text('Your Local Super App'),
          ),
        ],
      ),
    );
  }

  void changeLocation() {
    final controller = TextEditingController(text: location);

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delivery Location'),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(
              hintText: 'Enter your location',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() => location = controller.text.trim());
                saveData();
                Navigator.pop(dialogContext);
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }
}

class HotelPage extends StatelessWidget {
  final Hotel hotel;
  final List<Food> foods;
  final Function(Food) addCart;
  final Function(Food) openFood;

  const HotelPage({
    super.key,
    required this.hotel,
    required this.foods,
    required this.addCart,
    required this.openFood,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(hotel.name)),
      body: ListView(
        children: [
          Image.network(
            hotel.image,
            height: 200,
            width: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) =>
                const Icon(Icons.restaurant, size: 100),
          ),
          Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hotel.name,
                  style: const TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '⭐ ${hotel.rating}  •  ${hotel.deliveryTime} min  •  ${hotel.offer}',
                ),
                const Divider(height: 30),
                const Text(
                  'Food Menu',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                ...foods.map(
                  (food) => ListTile(
                    onTap: () => openFood(food),
                    leading: Image.network(
                      food.image,
                      width: 60,
                      height: 60,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                          const Icon(Icons.fastfood),
                    ),
                    title: Text(food.name),
                    subtitle: Text('₹${food.price.toStringAsFixed(0)}'),
                    trailing: ElevatedButton(
                      onPressed: () => addCart(food),
                      child: const Text('ADD'),
                    ),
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

class FoodDetailsPage extends StatefulWidget {
  final Food food;
  final int quantity;
  final VoidCallback add;
  final VoidCallback remove;

  const FoodDetailsPage({
    super.key,
    required this.food,
    required this.quantity,
    required this.add,
    required this.remove,
  });

  @override
  State<FoodDetailsPage> createState() => _FoodDetailsPageState();
}

class _FoodDetailsPageState extends State<FoodDetailsPage> {
  int count = 0;

  @override
  void initState() {
    super.initState();
    count = widget.quantity;
  }

  @override
  Widget build(BuildContext context) {
    final food = widget.food;

    return Scaffold(
      appBar: AppBar(title: const Text('Food Details')),
      body: ListView(
        children: [
          Image.network(
            food.image,
            height: 260,
            width: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) =>
                const Icon(Icons.fastfood, size: 100),
          ),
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
                      onPressed: count > 0
                          ? () {
                              widget.remove();
                              setState(() => count--);
                            }
                          : null,
                      icon: const Icon(Icons.remove_circle),
                    ),
                    Text(
                      '$count',
                      style: const TextStyle(fontSize: 20),
                    ),
                    IconButton(
                      onPressed: () {
                        widget.add();
                        setState(() => count++);
                      },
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
