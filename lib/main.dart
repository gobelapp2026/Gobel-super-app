import 'package:flutter/material.dart';

void main() {
  runApp(const GoBelApp());
}

class FoodItem {
  String name;
  String category;
  double price;
  String image;

  FoodItem({
    required this.name,
    required this.category,
    required this.price,
    required this.image,
  });
}

class GoBelApp extends StatefulWidget {
  const GoBelApp({super.key});

  @override
  State<GoBelApp> createState() => _GoBelAppState();
}

class _GoBelAppState extends State<GoBelApp> {
  int selectedIndex = 0;

  String hotelName = '';

  final List<FoodItem> foods = [
    FoodItem(
      name: 'Masala Dosa',
      category: 'Breakfast',
      price: 50,
      image:
          'https://images.unsplash.com/photo-1668236543090-82eba5ee5976?w=500',
    ),
    FoodItem(
      name: 'Idli Vada',
      category: 'Breakfast',
      price: 40,
      image:
          'https://images.unsplash.com/photo-1589301760014-d929f3979dbc?w=500',
    ),
    FoodItem(
      name: 'Veg Meals',
      category: 'Lunch',
      price: 100,
      image:
          'https://images.unsplash.com/photo-1546833999-b9f581a1996d?w=500',
    ),
    FoodItem(
      name: 'Chicken Biryani',
      category: 'Lunch',
      price: 150,
      image:
          'https://images.unsplash.com/photo-1563379091339-03246963d96c?w=500',
    ),
    FoodItem(
      name: 'Paneer Pizza',
      category: 'Snacks',
      price: 120,
      image:
          'https://images.unsplash.com/photo-1513104890138-7c749659a591?w=500',
    ),
  ];

  final Map<FoodItem, int> cart = {};

  void addToCart(FoodItem item) {
    setState(() {
      cart[item] = (cart[item] ?? 0) + 1;
    });
  }

  void removeFromCart(FoodItem item) {
    setState(() {
      if (cart.containsKey(item)) {
        if (cart[item]! > 1) {
          cart[item] = cart[item]! - 1;
        } else {
          cart.remove(item);
        }
      }
    });
  }

  void addFood(FoodItem item) {
    setState(() {
      foods.add(item);
    });
  }

  void updateFood(int index, FoodItem updatedFood) {
    setState(() {
      final oldFood = foods[index];
      final oldQuantity = cart.remove(oldFood);

      foods[index] = updatedFood;

      if (oldQuantity != null) {
        cart[updatedFood] = oldQuantity;
      }
    });
  }

  void deleteFood(int index) {
    setState(() {
      final removedFood = foods.removeAt(index);
      cart.remove(removedFood);
    });
  }

  int get cartCount {
    return cart.values.fold(0, (sum, quantity) => sum + quantity);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomePage(
        cartCount: cartCount,
        onFoodTap: () => setState(() => selectedIndex = 1),
        onCartTap: () => setState(() => selectedIndex = 2),
      ),
      FoodPage(
        foods: foods,
        hotelName: hotelName,
        onAddToCart: addToCart,
      ),
      CartPage(
        cart: cart,
        onAdd: addToCart,
        onRemove: removeFromCart,
      ),
      OwnerPage(
        foods: foods,
        onSave: addFood,
        onUpdate: updateFood,
        onDelete: deleteFood,
        onHotelSave: (name) {
          setState(() {
            hotelName = name;
          });
        },
      ),
    ];

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'GoBel',
      theme: ThemeData(
        colorSchemeSeed: Colors.deepOrange,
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
            setState(() {
              selectedIndex = index;
            });
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.restaurant),
              label: 'Food',
            ),
            NavigationDestination(
              icon: Icon(Icons.shopping_cart_outlined),
              label: 'Cart',
            ),
            NavigationDestination(
              icon: Icon(Icons.storefront),
              label: 'Owner',
            ),
          ],
        ),
      ),
    );
  }
}

// HOME PAGE

class HomePage extends StatefulWidget {
  final int cartCount;
  final VoidCallback onFoodTap;
  final VoidCallback onCartTap;

  const HomePage({
    super.key,
    required this.cartCount,
    required this.onFoodTap,
    required this.onCartTap,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final PageController bannerController = PageController();
  int currentBanner = 0;

  final List<String> banners = [
    'assets/banners/GoBel_Food_Delivery_Orange.png',
    'assets/banners/GoBel_Grocery_Green.png',
    'assets/banners/GoBel_Auto_Cab_Blue.png',
    'assets/banners/GoBel_Local_Shopping_Purple.png',
  ];

  @override
  void initState() {
    super.initState();

    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 4));

      if (!mounted) return false;

      currentBanner = (currentBanner + 1) % banners.length;

      if (bannerController.hasClients) {
        bannerController.animateToPage(
          currentBanner,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      }

      if (mounted) setState(() {});

      return mounted;
    });
  }

  void showComingSoon(String service) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$service Coming Soon!')),
    );
  }

  @override
  void dispose() {
    bannerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'GoBel',
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                        color: Colors.deepOrange,
                      ),
                    ),
                    Text('Your Local Super App'),
                  ],
                ),
                Badge(
                  label: Text('${widget.cartCount}'),
                  child: IconButton(
                    onPressed: widget.onCartTap,
                    icon: const Icon(Icons.shopping_cart, size: 30),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Text(
              'Welcome to GoBel!',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 15),
            SizedBox(
              height: 170,
              child: PageView.builder(
                controller: bannerController,
                itemCount: banners.length,
                onPageChanged: (index) {
                  setState(() {
                    currentBanner = index;
                  });
                },
                itemBuilder: (context, index) {
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: Image.asset(
                      banners[index],
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: Colors.deepOrange.shade100,
                          child: const Center(
                            child: Text(
                              'GoBel Services',
                              style: TextStyle(
                                fontSize: 25,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                banners.length,
                (index) => Container(
                  margin: const EdgeInsets.all(3),
                  width: currentBanner == index ? 18 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: currentBanner == index
                        ? Colors.deepOrange
                        : Colors.grey,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 25),
            const Text(
              'Our Services',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 15),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.15,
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
                  onTap: () => showComingSoon('Grocery'),
                ),
                ServiceCard(
                  title: 'Auto / Cab',
                  icon: Icons.local_taxi,
                  color: Colors.blue,
                  onTap: () => showComingSoon('Auto / Cab'),
                ),
                ServiceCard(
                  title: 'Parcel',
                  icon: Icons.local_shipping,
                  color: Colors.purple,
                  onTap: () => showComingSoon('Parcel'),
                ),
                ServiceCard(
                  title: 'Local Shopping',
                  icon: Icons.shopping_bag,
                  color: Colors.pink,
                  onTap: () => showComingSoon('Local Shopping'),
                ),
                ServiceCard(
                  title: 'Jobs',
                  icon: Icons.work,
                  color: Colors.teal,
                  onTap: () => showComingSoon('Jobs'),
                ),
              ],
            ),
            const SizedBox(height: 25),
            const Text(
              'GoBel - One App, Many Services!',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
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
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: color.withValues(alpha: 0.4),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 42, color: color),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// FOOD PAGE

class FoodPage extends StatefulWidget {
  final List<FoodItem> foods;
  final String hotelName;
  final Function(FoodItem) onAddToCart;

  const FoodPage({
    super.key,
    required this.foods,
    required this.hotelName,
    required this.onAddToCart,
  });

  @override
  State<FoodPage> createState() => _FoodPageState();
}

class _FoodPageState extends State<FoodPage> {
  final TextEditingController searchController =
      TextEditingController();

  String selectedCategory = 'All';

  final List<String> categories = [
    'All',
    'Breakfast',
    'Lunch',
    'Snacks',
  ];

  @override
  Widget build(BuildContext context) {
    final filteredFoods = widget.foods.where((food) {
      final matchesSearch = food.name
          .toLowerCase()
          .contains(searchController.text.toLowerCase());

      final matchesCategory = selectedCategory == 'All' ||
          food.category == selectedCategory;

      return matchesSearch && matchesCategory;
    }).toList();

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Food Delivery',
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          if (widget.hotelName.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                widget.hotelName,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.deepOrange,
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: searchController,
              onChanged: (value) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Search food...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          SizedBox(
            height: 45,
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
                    onSelected: (selected) {
                      setState(() {
                        selectedCategory = category;
                      });
                    },
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: filteredFoods.isEmpty
                ? const Center(child: Text('No food found'))
                : ListView.builder(
                    itemCount: filteredFoods.length,
                    itemBuilder: (context, index) {
                      final food = filteredFoods[index];

                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(8),
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.network(
                              food.image,
                              width: 85,
                              height: 85,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return const SizedBox(
                                  width: 85,
                                  height: 85,
                                  child: Icon(Icons.fastfood, size: 35),
                                );
                              },
                            ),
                          ),
                          title: Text(
                            food.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Text(
                            '${food.category} • ₹${food.price.toStringAsFixed(0)}',
                          ),
                          trailing: ElevatedButton(
                            onPressed: () {
                              widget.onAddToCart(food);

                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    '${food.name} added to cart',
                                  ),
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

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }
}

// OWNER PAGE

class OwnerPage extends StatefulWidget {
  final List<FoodItem> foods;
  final Function(FoodItem) onSave;
  final Function(int, FoodItem) onUpdate;
  final Function(int) onDelete;
  final Function(String) onHotelSave;

  const OwnerPage({
    super.key,
    required this.foods,
    required this.onSave,
    required this.onUpdate,
    required this.onDelete,
    required this.onHotelSave,
  });

  @override
  State<OwnerPage> createState() => _OwnerPageState();
}

class _OwnerPageState extends State<OwnerPage> {
  bool isLoggedIn = false;
  bool hotelSaved = false;

  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

  final hotelNameController = TextEditingController();
  final mobileController = TextEditingController();

  final nameController = TextEditingController();
  final priceController = TextEditingController();
  final imageController = TextEditingController();

  String selectedCategory = 'Breakfast';
  int? editingIndex;

  void login() {
    if (usernameController.text.trim() == 'owner' &&
        passwordController.text == '1234') {
      setState(() {
        isLoggedIn = true;
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid Login Details')),
      );
    }
  }

  void saveHotel() {
    if (hotelNameController.text.trim().isEmpty ||
        mobileController.text.trim().length != 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter Hotel Name and valid 10 digit Mobile Number'),
        ),
      );
      return;
    }

    widget.onHotelSave(hotelNameController.text.trim());

    setState(() {
      hotelSaved = true;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Hotel Details Saved!')),
    );
  }

  void saveFood() {
    final name = nameController.text.trim();
    final price = double.tryParse(priceController.text.trim());

    if (name.isEmpty || price == null || price <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter valid food details'),
        ),
      );
      return;
    }

    final food = FoodItem(
      name: name,
      category: selectedCategory,
      price: price,
      image: imageController.text.trim().isEmpty
          ? 'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=500'
          : imageController.text.trim(),
    );

    if (editingIndex == null) {
      widget.onSave(food);
    } else {
      widget.onUpdate(editingIndex!, food);
    }

    setState(() {
      editingIndex = null;
    });

    nameController.clear();
    priceController.clear();
    imageController.clear();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          editingIndex == null
              ? 'Food saved successfully!'
              : 'Food updated successfully!',
        ),
      ),
    );
  }

  void editFood(int index) {
    final food = widget.foods[index];

    setState(() {
      editingIndex = index;
      nameController.text = food.name;
      priceController.text = food.price.toString();
      imageController.text = food.image;
      selectedCategory = food.category;
    });
  }

  void confirmDelete(int index) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Food?'),
          content: Text(
            'Do you want to delete ${widget.foods[index].name}?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('CANCEL'),
            ),
            TextButton(
              onPressed: () {
                widget.onDelete(index);
                Navigator.pop(context);

                ScaffoldMessenger.of(this.context).showSnackBar(
                  const SnackBar(
                    content: Text('Food deleted successfully!'),
                  ),
                );
              },
              child: const Text(
                'DELETE',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!isLoggedIn) {
      return SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const Icon(
                  Icons.storefront,
                  size: 75,
                  color: Colors.deepOrange,
                ),
                const SizedBox(height: 15),
                const Text(
                  'GoBel Owner Login',
                  style: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 25),
                TextField(
                  controller: usernameController,
                  decoration: const InputDecoration(
                    labelText: 'Username',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Password',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: login,
                    child: const Text('LOGIN'),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Hotel Owner Dashboard',
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            if (!hotelSaved) ...[
              const Text(
                'Hotel Details',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: hotelNameController,
                decoration: const InputDecoration(
                  labelText: 'Hotel Name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: mobileController,
                keyboardType: TextInputType.phone,
                maxLength: 10,
                decoration: const InputDecoration(
                  labelText: 'Mobile Number',
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: saveHotel,
                  child: const Text('SAVE HOTEL DETAILS'),
                ),
              ),
            ] else ...[
              Card(
                child: ListTile(
                  leading: const Icon(
                    Icons.store,
                    color: Colors.deepOrange,
                  ),
                  title: Text(hotelNameController.text),
                  subtitle: Text(mobileController.text),
                  trailing: const Icon(
                    Icons.check_circle,
                    color: Colors.green,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                editingIndex == null ? 'Add Food' : 'Edit Food',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 15),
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
                ),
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
                  labelText: 'Food Image URL',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 15),
              DropdownButtonFormField<String>(
                value: selectedCategory,
                decoration: const InputDecoration(
                  labelText: 'Food Category',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'Breakfast',
                    child: Text('Breakfast'),
                  ),
                  DropdownMenuItem(
                    value: 'Lunch',
                    child: Text('Lunch'),
                  ),
                  DropdownMenuItem(
                    value: 'Snacks',
                    child: Text('Snacks'),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      selectedCategory = value;
                    });
                  }
                },
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: saveFood,
                  icon: const Icon(Icons.save),
                  label: Text(
                    editingIndex == null ? 'ADD FOOD' : 'UPDATE FOOD',
                  ),
                ),
              ),
              if (editingIndex != null)
                TextButton(
                  onPressed: () {
                    setState(() {
                      editingIndex = null;
                      nameController.clear();
                      priceController.clear();
                      imageController.clear();
                      selectedCategory = 'Breakfast';
                    });
                  },
                  child: const Text('CANCEL EDIT'),
                ),
              const SizedBox(height: 25),
              const Text(
                'Manage Food Items',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              if (widget.foods.isEmpty)
                const Text('No food items added yet.')
              else
                ...List.generate(widget.foods.length, (index) {
                  final food = widget.foods[index];

                  return Card(
                    child: ListTile(
                      title: Text(food.name),
                      subtitle: Text(
                        '${food.category} • ₹${food.price.toStringAsFixed(0)}',
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(
                              Icons.edit,
                              color: Colors.blue,
                            ),
                            onPressed: () => editFood(index),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.delete,
                              color: Colors.red,
                            ),
                            onPressed: () => confirmDelete(index),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              const SizedBox(height: 15),
              TextButton.icon(
                onPressed: () {
                  setState(() {
                    isLoggedIn = false;
                    hotelSaved = false;
                    editingIndex = null;
                    usernameController.clear();
                    passwordController.clear();
                  });
                },
                icon: const Icon(Icons.logout),
                label: const Text('LOGOUT'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    usernameController.dispose();
    passwordController.dispose();
    hotelNameController.dispose();
    mobileController.dispose();
    nameController.dispose();
    priceController.dispose();
    imageController.dispose();
    super.dispose();
  }
}

// CART PAGE

class CartPage extends StatelessWidget {
  final Map<FoodItem, int> cart;
  final Function(FoodItem) onAdd;
  final Function(FoodItem) onRemove;

  const CartPage({
    super.key,
    required this.cart,
    required this.onAdd,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    double total = 0;

    for (final entry in cart.entries) {
      total += entry.key.price * entry.value;
    }

    return SafeArea(
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'My Cart',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          Expanded(
            child: cart.isEmpty
                ? const Center(
                    child: Text(
                      'Your cart is empty!',
                      style: TextStyle(fontSize: 18),
                    ),
                  )
                : ListView(
                    children: cart.entries.map((entry) {
                      final food = entry.key;
                      final quantity = entry.value;

                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        child: ListTile(
                          title: Text(food.name),
                          subtitle: Text(
                            '₹${food.price.toStringAsFixed(0)}',
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                onPressed: () => onRemove(food),
                                icon: const Icon(Icons.remove_circle_outline),
                              ),
                              Text('$quantity'),
                              IconButton(
                                onPressed: () => onAdd(food),
                                icon: const Icon(Icons.add_circle_outline),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
          ),
          if (cart.isNotEmpty)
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
                        '₹${total.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.deepOrange,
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
                            content: Text('Order feature coming soon!'),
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
