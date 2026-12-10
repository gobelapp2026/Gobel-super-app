import 'package:flutter/material.dart';

void main() {
  runApp(const GoBelApp());
}

class GoBelApp extends StatelessWidget {
  const GoBelApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'GoBel',
      theme: ThemeData(
        primarySwatch: Colors.green,
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final List<Map<String, dynamic>> foods = [
    {'name': 'Masala Dosa', 'price': 60, 'hotel': 'Udupi Hotel'},
    {'name': 'Idli Vada', 'price': 40, 'hotel': 'Udupi Hotel'},
    {'name': 'Veg Meals', 'price': 100, 'hotel': 'Annapurna Hotel'},
    {'name': 'Paneer Biryani', 'price': 150, 'hotel': 'Food Palace'},
    {'name': 'Chicken Biryani', 'price': 180, 'hotel': 'Food Palace'},
    {'name': 'Fried Rice', 'price': 120, 'hotel': 'Chinese Corner'},
  ];

  final List<Map<String, dynamic>> cart = [];

  void addToCart(Map<String, dynamic> food) {
    setState(() {
      cart.add(food);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${food['name']} Cart ಗೆ ಸೇರಿಸಲಾಗಿದೆ')),
    );
  }

  void openFoodPage() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FoodPage(
          foods: foods,
          onAdd: addToCart,
        ),
      ),
    );
  }

  void openCartPage() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CartPage(cart: cart),
      ),
    ).then((_) => setState(() {}));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        title: const Text(
          'GoBel',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: openCartPage,
            icon: Badge(
              label: Text('${cart.length}'),
              child: const Icon(Icons.shopping_cart),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(25),
              color: Colors.green.shade50,
              child: const Column(
                children: [
                  Text(
                    'ನಮಸ್ಕಾರ! GoBel ಗೆ ಸ್ವಾಗತ',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text('ನಿಮ್ಮ ಊರಿನ ಎಲ್ಲಾ ಸೇವೆಗಳು ಒಂದೇ App ನಲ್ಲಿ'),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.all(16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'ನಮ್ಮ ಸೇವೆಗಳು',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              childAspectRatio: 1.3,
              children: [
                serviceCard(
                  Icons.restaurant,
                  'Food Delivery',
                  openFoodPage,
                ),
                serviceCard(
                  Icons.shopping_basket,
                  'Grocery',
                  () => showMessage('Grocery ಸೇವೆ ಶೀಘ್ರದಲ್ಲೇ ಬರಲಿದೆ'),
                ),
                serviceCard(
                  Icons.local_taxi,
                  'Cab Booking',
                  () => showMessage('Cab Booking ಶೀಘ್ರದಲ್ಲೇ ಬರಲಿದೆ'),
                ),
                serviceCard(
                  Icons.local_shipping,
                  'Parcel Delivery',
                  () => showMessage('Parcel ಸೇವೆ ಶೀಘ್ರದಲ್ಲೇ ಬರಲಿದೆ'),
                ),
                serviceCard(
                  Icons.store,
                  'Local Shopping',
                  () => showMessage('Shopping ಸೇವೆ ಶೀಘ್ರದಲ್ಲೇ ಬರಲಿದೆ'),
                ),
                serviceCard(
                  Icons.work,
                  'Find Jobs',
                  () => showMessage('Jobs ಸೇವೆ ಶೀಘ್ರದಲ್ಲೇ ಬರಲಿದೆ'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget serviceCard(
    IconData icon,
    String title,
    VoidCallback onTap,
  ) {
    return Card(
      margin: const EdgeInsets.all(10),
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 38, color: Colors.green),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}

class FoodPage extends StatelessWidget {
  final List<Map<String, dynamic>> foods;
  final Function(Map<String, dynamic>) onAdd;

  const FoodPage({
    super.key,
    required this.foods,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Food Delivery'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: ListView.builder(
        itemCount: foods.length,
        itemBuilder: (context, index) {
          final food = foods[index];

          return Card(
            margin: const EdgeInsets.all(10),
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: Colors.green,
                child: Icon(Icons.restaurant, color: Colors.white),
              ),
              title: Text(food['name']),
              subtitle: Text('${food['hotel']} • ₹${food['price']}'),
              trailing: ElevatedButton(
                onPressed: () => onAdd(food),
                child: const Text('ADD'),
              ),
            ),
          );
        },
      ),
    );
  }
}

class CartPage extends StatelessWidget {
  final List<Map<String, dynamic>> cart;

  const CartPage({super.key, required this.cart});

  @override
  Widget build(BuildContext context) {
    int total = cart.fold(
      0,
      (sum, item) => sum + (item['price'] as int),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Cart'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Expanded(
            child: cart.isEmpty
                ? const Center(child: Text('ನಿಮ್ಮ Cart ಖಾಲಿಯಾಗಿದೆ'))
                : ListView.builder(
                    itemCount: cart.length,
                    itemBuilder: (context, index) {
                      final item = cart[index];
                      return ListTile(
                        title: Text(item['name']),
                        subtitle: Text(item['hotel']),
                        trailing: Text('₹${item['price']}'),
                      );
                    },
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Text(
                  'Total Amount: ₹$total',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: cart.isEmpty
                        ? null
                        : () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'ಇದು Demo ಮಾತ್ರ. ನಿಜವಾದ Order ವ್ಯವಸ್ಥೆ ಇನ್ನೂ ಸಿದ್ಧವಾಗಿಲ್ಲ.',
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