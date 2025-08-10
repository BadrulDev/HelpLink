import 'package:flutter/material.dart';

import '../../controller/shelterpage_controller.dart';
import '../../model/shelterpage_model.dart';
import '../bottomnavbar.dart';
import 'donate.dart';

class ShelterPage extends StatefulWidget {
  final int selectedIconIndex;

  const ShelterPage({super.key, required this.selectedIconIndex});

  @override
  ShelterPageState createState() => ShelterPageState();
}

class ShelterPageState extends State<ShelterPage> {
  late int _selectedIconIndex;
  late Future<List<Map<String, dynamic>>> futureShelters;
  late Future<List<Map<String, dynamic>>> futureDonation;
  final ShelterpageController controller =
      ShelterpageController(ShelterpageModel());
  Set<String> counter = Set();

  @override
  void initState() {
    super.initState();
    _selectedIconIndex = widget.selectedIconIndex;
    futureShelters = controller.getShelterFromAWS();
    futureDonation = controller.getItemCategoryFromAWS();
  }

  void updateShelters() {
    setState(() {
      controller.setSelectedStatus(selectedStatus);
      controller.setSelectedOption(selectedOption);
      futureShelters = controller.getShelterFromAWS();
    });
  }

  void updateDonation() {
    counter.clear();
    setState(() {
      controller.setSelectedCategory(selectedCategory);
      futureDonation = controller.getShelterDonationFromAWS();
    });
  }

  bool isShelterSelected = true;
  String selectedOption = '';
  String selectedStatus = '';
  String selectedCategory = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 50),
              const Text(
                'Shelters',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              TextField(
                decoration: InputDecoration(
                  //hintText: 'Search for shelters',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(40),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TextButton(
                    onPressed: () {
                      setState(() {
                        isShelterSelected = true;
                      });
                    },
                    child: Text(
                      'Shelter',
                      style: TextStyle(
                          color: isShelterSelected
                              ? const Color.fromARGB(255, 21, 72, 167)
                              : Colors.black,
                          fontSize: 16,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        isShelterSelected = false;
                        selectedCategory = '';
                        updateDonation();
                      });
                    },
                    child: Text(
                      'Donations',
                      style: TextStyle(
                          color: !isShelterSelected
                              ? const Color.fromARGB(255, 21, 72, 167)
                              : Colors.black,
                          fontSize: 16,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (isShelterSelected) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 110,
                      height: 40,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: DropdownButton<String>(
                        hint: const Text('Options'),
                        value: selectedOption.isEmpty ? null : selectedOption,
                        items: ['Nearby', 'All'].map((String value) {
                          return DropdownMenuItem<String>(
                            value: value,
                            child: Text(value),
                          );
                        }).toList(),
                        onChanged: (newValue) {
                          setState(() {
                            selectedOption = newValue!;
                            updateShelters();
                          });
                        },
                        underline: const SizedBox(),
                      ),
                    ),
                    Container(
                      width: 110,
                      height: 40,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: DropdownButton<String>(
                        hint: const Text('Status'),
                        value: selectedStatus.isEmpty ? null : selectedStatus,
                        items: ['Active', 'Inactive'].map((String value) {
                          return DropdownMenuItem<String>(
                            value: value,
                            child: Text(value),
                          );
                        }).toList(),
                        onChanged: (newValue) {
                          setState(() {
                            selectedStatus = newValue!;
                            updateShelters();
                          });
                        },
                        underline: const SizedBox(),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Text(
                  'Find Shelters for you',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Text(
                    'Find a safe shelter near you. Discover available shelters with space to accommodate you and your loved ones during times of need.',
                    style: TextStyle(color: Colors.grey)),
                const SizedBox(height: 16),
                FutureBuilder<List<Map<String, dynamic>>>(
                  future: futureShelters,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    } else if (snapshot.hasError) {
                      return Center(child: Text('Error: ${snapshot.error}'));
                    } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                      return const Center(child: Text('No shelters found.'));
                    } else {
                      final shelters = snapshot.data!;
                      return GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio: 0.8,
                        ),
                        itemCount: shelters.length,
                        itemBuilder: (context, index) {
                          return _buildShelterTile(shelters[index]);
                        },
                      );
                    }
                  },
                ),
              ] else ...[
                Container(
                  width: 225,
                  height: 40,
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: FutureBuilder<List<dynamic>>(
                    future: controller.getItemCategoryFromAWS(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return DropdownButton<String>(
                          hint: const Text('Loading...'),
                          value: null,
                          items: const [],
                          onChanged: null,
                          underline: const SizedBox(),
                        );
                      } else if (snapshot.hasError) {
                        return Text('Error: ${snapshot.error}');
                      } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                        return const Text('No categories available');
                      } else {
                        return DropdownButton<String>(
                          hint: const Text('Item Category'),
                          value: selectedCategory.isEmpty
                              ? null
                              : selectedCategory,
                          items: snapshot.data!
                              .map<DropdownMenuItem<String>>((dynamic value) {
                            final category = value as Map<String, dynamic>;
                            final categoryName = category['item_name'] as String;
                            return DropdownMenuItem<String>(
                              value: categoryName,
                              child: Text(categoryName),
                            );
                          }).toList(),
                          onChanged: (newValue) {
                            setState(() {
                              selectedCategory = newValue!;
                              updateDonation();
                            });
                          },
                          underline: const SizedBox(),
                        );
                      }
                    },
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Donate to Shelters',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Your contribution can make a difference. Donate items needed by these shelters to support those affected.',
                  style: TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 16),
                FutureBuilder<List<Map<String, dynamic>>>(
                  future: controller.getShelterDonationFromAWS(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    } else if (snapshot.hasError) {
                      return Center(child: Text('Error: ${snapshot.error}'));
                    } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                      return const Center(child: Text('No shelters found.'));
                    } else {
                      final donation = snapshot.data!;
                      final uniqueDonations = donation.where((item) {
                        final shelterid = item['shelterid'];
                        if (!counter.contains(shelterid)) {
                          counter.add(shelterid);
                          return true;
                        }
                        return false;
                      }).toList();
                      return ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: uniqueDonations.length,
                        // Example item count
                        itemBuilder: (context, index) {
                          return _buildDonationTile(uniqueDonations[index]);
                        },
                      );
                    }
                  },
                ),
              ],
            ],
          ),
        ),
      ),
      bottomNavigationBar: CustomBottomNavigationBar(
        selectedIconIndex: _selectedIconIndex,
        onIconSelected: (index) {
          setState(() {
            _selectedIconIndex = index; // Update the selected icon
          });
        },
      ),
    );
  }

  Widget _buildShelterTile(Map<String, dynamic> shelter) {
    return Container(
      height: 40,
      width: 200,
      decoration: BoxDecoration(
        color: const Color.fromARGB(255, 255, 255, 255),
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.5),
            spreadRadius: 2,
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 100,
            decoration: BoxDecoration(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(8)),
              image: DecorationImage(
                image: shelter['shelter_image'] != null &&
                        shelter['shelter_image'].isNotEmpty
                    ? MemoryImage(shelter['shelter_image'])
                    : const AssetImage('assets/SafeSpot2.png') as ImageProvider,
                fit: BoxFit.cover,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  shelter['shelter_name'],
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                Padding(
                  padding:
                      const EdgeInsets.only(top: 8.0), // Padding for both texts
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Available capacity: ${shelter['shelter_capacity']}',
                        style: const TextStyle(fontSize: 10),
                      ),
                      Text(
                        '${double.parse(shelter['distance']).toStringAsFixed(2)} KM away',
                        style:
                            const TextStyle(fontSize: 10, color: Colors.green),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDonationTile(Map<String, dynamic> donation) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.5),
            spreadRadius: 2,
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: donation['shelter_image'] != null &&
                    donation['shelter_image'].isNotEmpty
                ? Image(
                    image: MemoryImage(donation['shelter_image']),
                    height: 100,
                    width: 100,
                    fit: BoxFit.cover,
                  )
                : Image.asset(
                    'assets/SafeSpot2.png', // Default asset image
                    height: 100,
                    width: 100,
                    fit: BoxFit.cover,
                  ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(donation['shelter_name'],
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold)),
                Text(
                    '${double.parse(donation['distance']).toStringAsFixed(2)}KM away',
                    style: const TextStyle(fontSize: 14, color: Colors.green)),
                const Row(
                  children: [
                    Icon(Icons.favorite_border_outlined,
                        size: 16, color: Colors.red),
                    SizedBox(width: 4),
                    Text('needs:', style: TextStyle(fontSize: 14)),
                  ],
                ),
                FutureBuilder<List<Map<String, dynamic>>>(
                  future: controller.getShelterDonationFlaggedItemFromAWS(
                      donation['shelterid']),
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
                        'No items in need',
                        style: TextStyle(fontSize: 14),
                      );
                    } else {
                      final flaggeditem = snapshot.data!.first;
                      final combine = flaggeditem['combinedItem'] as String;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            combine,
                            style: const TextStyle(fontSize: 14),
                          ),
                          Align(
                            alignment: Alignment.bottomRight,
                            child: SizedBox(
                              width: 150,
                              height: 30,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.transparent,
                                  shadowColor: Colors.transparent,
                                  side: BorderSide.none,
                                ),
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => DonatePage(
                                        shelterName: donation['shelter_name'],
                                        distance:'${double.parse(donation['distance']).toStringAsFixed(2)}KM away',
                                        list: snapshot.data!,
                                        shelterid: donation['shelterid'],
                                      ),
                                    ),
                                  );
                                },
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.keyboard_double_arrow_right_sharp,
                                      color: Color.fromARGB(255, 21, 72, 167),
                                      // Same color as the text
                                      size: 18, // Adjust size as needed
                                    ),
                                    SizedBox(width: 4),
                                    // Space between icon and text
                                    Text(
                                      'Donate now',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: Color.fromARGB(255, 21, 72, 167),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
