import 'dart:async';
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
        colorSchemeSeed: Colors.green,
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
  final PageController _pageController = PageController();

  int currentBanner = 0;
  Timer? bannerTimer;

  final List<String> banners = [
    'assets/banners/GoBel_Food_Delivery_Orange.png',
    'assets/banners/GoBel_Grocery_Green.png',
    'assets/banners/GoBel_Auto_Cab_Blue.png',
    'assets/banners/GoBel_Local_Shopping_Purple.png',
  ];

  @override
  void initState() {
    super.initState();

    bannerTimer = Timer.periodic(
      const Duration(seconds: 3),
      (timer) {
        if (!_pageController.hasClients) return;

        currentBanner = (currentBanner + 1) % banners.length;

        _pageController.animateToPage(
          currentBanner,
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeInOut,
        );
      },
    );
  }

  @override
  void dispose() {
    bannerTimer?.cancel();
    _pageController.dispose();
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
            onPressed: () {},
            icon: const Icon(Icons.notifications),
          ),
        ],
      ),

      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // AUTOMATIC BANNER SLIDER
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: SizedBox(
                      height: 190,
                      width: double.infinity,
                      child: PageView.builder(
                        controller: _pageController,
                        itemCount: banners.length,
                        onPageChanged: (index) {
                          setState(() {
                            currentBanner = index;
                          });
                        },
                        itemBuilder: (context, index) {
                          return Image.asset(
                            banners[index],
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                color: Colors.green.shade100,
                                child: const Center(
                                  child: Text(
                                    'GoBel – Your Local Super App',
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // SLIDER DOTS
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      banners.length,
                      (index) {
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          margin: const EdgeInsets.symmetric(
                            horizontal: 4,
                          ),
                          width: currentBanner == index ? 22 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: currentBanner == index
                                ? Colors.green
                                : Colors.grey.shade400,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),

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
                style: TextStyle(fontSize: 15),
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
                          builder: (context) => const FoodPage(),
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
                    elevation: 3,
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
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class FoodPage extends StatelessWidget {
  const FoodPage({super.key});

  final List<String> foods = const [
    'Masala Dosa',
    'Idli Vada',
    'Veg Meals',
    'Paneer Biryani',
    'Chicken Biryani',
    'Fried Rice',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Food Delivery'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: foods.length,
        itemBuilder: (context, index) {
          return Card(
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: Colors.orange,
                child: Icon(
                  Icons.restaurant,
                  color: Colors.white,
                ),
              ),
              title: Text(foods[index]),
              subtitle: const Text('Sample food item'),
              trailing: const Text(
                'Add',
                style: TextStyle(
                  color: Colors.green,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
