import 'package:flutter/material.dart';
import 'admin_homepage.dart';
import 'admin_newsmainmenu.dart';
import 'admin_profile.dart';
import 'admin_shelter.dart';

class AdminCustomBottomNavigationBar extends StatefulWidget {
  final int selectedIconIndex;
  final Function(int) onIconSelected;

  const AdminCustomBottomNavigationBar({
    super.key,
    required this.selectedIconIndex,
    required this.onIconSelected,
  });

  @override
  AdminCustomBottomNavigationBarState createState() => AdminCustomBottomNavigationBarState();
}

class AdminCustomBottomNavigationBarState
    extends State<AdminCustomBottomNavigationBar> {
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
                  widget.onIconSelected(0);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const HomepageAdmin()),
                  );
                },
                icon: Icon(
                  Icons.home,
                  color: widget.selectedIconIndex == 0
                      ? Colors.indigo[900]
                      : Colors.black, // Blue if selected
                ),
                iconSize: 35.0,
              ),
              IconButton(
                onPressed: () {
                  widget.onIconSelected(1);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const AdminNewsMenu(
                        selectedIconIndex: 1,
                      ),
                    ),
                  );
                },
                icon: Icon(
                  Icons.article,
                  color: widget.selectedIconIndex == 1
                      ? Colors.indigo[900]
                      : Colors.black, // Blue if selected
                ),
                iconSize: 35.0,
              ),
              IconButton(
                onPressed: () {
                  widget.onIconSelected(2);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const AdminShelter(
                        selectedIconIndex: 2,
                      ),
                    ),
                  );
                },
                icon: Icon(
                  Icons.home_work,
                  color: widget.selectedIconIndex == 2
                      ? Colors.indigo[900]
                      : Colors.black, // Blue if selected
                ),
                iconSize: 35.0,
              ),
              IconButton(
                onPressed: () {
                  widget.onIconSelected(3);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const UserProfileAdmin(
                        selectedIconIndex: 3,
                      ),
                    ),
                  );
                },
                icon: Icon(
                  Icons.person,
                  color: widget.selectedIconIndex == 3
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
