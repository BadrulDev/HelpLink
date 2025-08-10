import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'shelter_itemusage.dart';
import 'shelter_edititempopup.dart';
import 'shelter_flagdonationpopup.dart';
import '../../view/shelterAdmin/shelter_additemview.dart';
import '../../controller/loginstate.dart';
import '../../controller/stockmain_controller.dart';
import '../../model/stockmain_model.dart';
import '../shelter_bottomnavbar.dart';

class ShelterStockManagement extends StatefulWidget {
  final int selectedIconIndex;

  const ShelterStockManagement({super.key, required this.selectedIconIndex});

  @override
  ShelterStockManagementState createState() => ShelterStockManagementState();
}

class ShelterStockManagementState extends State<ShelterStockManagement> {
  final StockmainController controller = StockmainController(StockmainModel());

  late int _selectedIconIndex;
  String searchQuery = ''; // Store search query
  late final List<Map<String, dynamic>> items;

  @override
  void initState() {
    super.initState();
    _selectedIconIndex = widget.selectedIconIndex;
  }

  @override
  Widget build(BuildContext context) {
    final loginState = Provider.of<LoginState>(context);
    controller.setShelterId(loginState.loggedShelterid);
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Manage Stock',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            fontFamily: 'Inter',
          ),
        ),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    onChanged: (value) {
                      setState(() {
                        searchQuery = value; // Update search query dynamically
                      });
                    },
                    decoration: InputDecoration(
                      hintText: 'Search for items',
                      hintStyle: const TextStyle(fontFamily: 'Inter'),
                      suffixIcon: Padding(
                        padding: const EdgeInsets.all(10.0),
                        child: Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFF000080),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: const Padding(
                            padding: EdgeInsets.all(8.0),
                            child: Icon(Icons.search, color: Colors.white),
                          ),
                        ),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: const BorderSide(color: Colors.grey),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: const BorderSide(color: Colors.grey),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 10,
                        horizontal: 16,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => const AddItemPopup(),
                ).then((value) {
                  Future.delayed(const Duration(milliseconds: 500), () {
                    setState(() {
                    });

                  });
                });
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0B036C), // Custom color
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                minimumSize: const Size(double.infinity,
                    50), // Make button longer (width: full, height: 50)
                padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              child: const Text(
                'Add New Item',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.normal,
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Items',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: FutureBuilder<List<Map<String, dynamic>>>(
                future: controller.getShelterItemFromAWS(loginState),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Text(
                      'Loading...',
                      style: TextStyle(fontSize: 14),
                    );
                  } else if (snapshot.hasError) {
                    return Text(
                      'Error: ${snapshot.error}',
                      style: const TextStyle(fontSize: 14, color: Colors.red),
                    );
                  } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Text(
                      'No items',
                      style: TextStyle(fontSize: 14),
                    );
                  } else {
                    final items = snapshot.data!;
                    return GridView.builder(
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2, // Number of items per row
                        crossAxisSpacing: 10, // Spacing between items horizontally
                        mainAxisSpacing: 10, // Spacing between items vertically
                        mainAxisExtent: 300, // Set the height of each grid tile
                      ),
                      itemCount: items
                          .where((item) =>
                          item['item_name'].toLowerCase().contains(searchQuery.toLowerCase()))
                          .toList()
                          .length,
                      itemBuilder: (context, index) {
                        final filteredItems = items
                            .where((item) =>
                            item['item_name'].toLowerCase().contains(searchQuery.toLowerCase()))
                            .toList();
                        final item = filteredItems[index];
                        return GestureDetector(
                          onTap: () {
                            showDialog(
                              context: context,
                              builder: (context) => DonationDialog(
                                initOption: '${item['isFlagged']}',
                                itemId: '${item['itemid']}',
                              ),
                            ).then((value) {
                              Future.delayed(const Duration(milliseconds: 1500), () {
                                setState(() {});
                              });
                            });
                          },
                          child: Card(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Stack(
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(10),
                                        child: Image.memory(
                                          item['item_image'],
                                          height: 130, // Image height
                                          width: double.infinity, // Full width
                                          fit: BoxFit.cover, // Cover the container
                                        ),
                                      ),
                                      if (item['currentquantity'] < item['quantityneeded'])
                                        Positioned(
                                          top: 8,
                                          right: 8,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Colors.red,
                                              borderRadius: BorderRadius.circular(5),
                                            ),
                                            child: const Text(
                                              'Low Stock',
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    item['item_name'],
                                    style: const TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 4),
                                  Text('Current Quantity: ${item['currentquantity'].toString()}'),
                                  Text('Needed Quantity: ${item['quantityneeded'].toString()}'),
                                  Text('Price: RM${item['item_price'].toString()}0'),
                                  const Spacer(),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Flexible(
                                        child: ElevatedButton(
                                          onPressed: () {
                                            showDialog(
                                              context: context,
                                              builder: (context) => EditItemPopup(
                                                itemName: item['item_name'],
                                                currQty: item['currentquantity'],
                                                neededQty: item['quantityneeded'],
                                                price: item['item_price'],
                                                itemId: item['itemid'],
                                              ),
                                            ).then((value) {
                                              Future.delayed(const Duration(milliseconds: 500), () {
                                                setState(() {});
                                              });
                                            });
                                          },
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: const Color(0xFF0B036C),
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(10),
                                            ),
                                            minimumSize: const Size(77, 40),
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 8, vertical: 4),
                                            textStyle: const TextStyle(fontSize: 12),
                                          ),
                                          child: const Text(
                                            'Edit Item',
                                            style: TextStyle(color: Colors.white),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 3),
                                      Flexible(
                                        child: ElevatedButton(
                                          onPressed: () {
                                            showDialog(
                                              context: context,
                                              builder: (context) => ItemUsagePopup(
                                                itemId: item['itemid'],
                                                currentQty: item['currentquantity'],
                                              ),
                                            ).then((value) {
                                              Future.delayed(const Duration(milliseconds: 500), () {
                                                setState(() {});
                                              });
                                            });
                                          },
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: const Color(0xFF0B036C),
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(10),
                                            ),
                                            minimumSize: const Size(77, 40),
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 8, vertical: 4),
                                            textStyle: const TextStyle(fontSize: 12),
                                          ),
                                          child: const Text(
                                            'Use Item',
                                            style: TextStyle(color: Colors.white),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    );


                  }
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: ShelterCustomBottomNavigationBar(
        selectedIconIndex: _selectedIconIndex,
        onIconSelected: (index) {
          setState(() {
            _selectedIconIndex = index;
          });
        },
      ),
    );
  }
}