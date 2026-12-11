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

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filteredFoods = widget.foods.where((food) {
      return food.name
          .toLowerCase()
          .contains(searchText.toLowerCase());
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
