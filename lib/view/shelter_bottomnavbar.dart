import 'package:flutter/material.dart';

import 'shelterAdmin/shelter_profile.dart';
import 'shelterAdmin/shelter_mainmenu.dart';
import 'shelterAdmin/shelter_newsmain.dart';
import '../view/shelterAdmin/shelter_homepage.dart';

class ShelterCustomBottomNavigationBar extends StatelessWidget {
  final int selectedIconIndex;
  final Function(int) onIconSelected;

  const ShelterCustomBottomNavigationBar({
    super.key,
    required this.selectedIconIndex,
    required this.onIconSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          const EdgeInsets.only(bottom: 30.0), // Add padding to lift it higher
      child: ClipRRect(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(30.0),
          topRight: Radius.circular(30.0),
          bottomLeft: Radius.circular(30.0),
          bottomRight: Radius.circular(30.0),
        ),
        child: BottomAppBar(
          shape: const CircularNotchedRectangle(),
          notchMargin: 8.0,
          color: const Color.fromARGB(255, 255, 255, 255),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              IconButton(
                onPressed: () {
                  onIconSelected(0);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const HomepageShelter()),
                  );
                },
                icon: Icon(
                  Icons.home,
                  color: selectedIconIndex == 0
                      ? Colors.indigo[900]
                      : Colors.black, // Blue if selected
                ),
                iconSize: 35.0,
              ),
              IconButton(
                onPressed: () {
                  onIconSelected(1);
                  Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ShelterNewsMain(
                          selectedIconIndex: 1,
                        ),
                      ));
                },
                icon: Icon(
                  Icons.article,
                  color: selectedIconIndex == 1
                      ? Colors.indigo[900]
                      : Colors.black, // Blue if selected
                ),
                iconSize: 35.0,
              ),
              IconButton(
                onPressed: () {
                  onIconSelected(2);
                  Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ShelterManagementScreen(
                          selectedIconIndex: 2,
                        ),
                      ));
                },
                icon: Icon(
                  Icons.home_work,
                  color: selectedIconIndex == 2
                      ? Colors.indigo[900]
                      : Colors.black, // Blue if selected
                ),
                iconSize: 35.0,
              ),
              IconButton(
                onPressed: () {
                  onIconSelected(3);
                  Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const UserProfileShelter(
                          selectedIconIndex: 3,
                        ),
                      ));
                },
                icon: Icon(
                  Icons.person,
                  color: selectedIconIndex == 3
                      ? Colors.indigo[900]
                      : Colors.black, // Blue if selected
                ),
                iconSize: 35.0,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
