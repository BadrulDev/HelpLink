import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controller/database.dart';
import 'login.dart';
import 'publicUser/homepage.dart';
import 'publicUser/newspage.dart';
import 'publicUser/shelterpage.dart';
import 'publicUser/profilepage.dart';
import '../controller/loginstate.dart';

class CustomBottomNavigationBar extends StatelessWidget {
  final int selectedIconIndex;
  final Function(int) onIconSelected;

  const CustomBottomNavigationBar({
    super.key,
    required this.selectedIconIndex,
    required this.onIconSelected,
  });

  @override
  Widget build(BuildContext context) {
    final loginState = Provider.of<LoginState>(context);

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
                  DatabaseService().killAllConnectionsExceptCurrent();
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => const Homepage()),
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
                  if (loginState.isLoggedIn) {
                    onIconSelected(1);
                    DatabaseService().killAllConnectionsExceptCurrent();
                    Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const NewsPage(
                                  selectedIconIndex: 1,
                                )));
                  } else {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const LoginPage()));
                  }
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
                  //if(public user){}
                  if (loginState.isLoggedIn) {
                    onIconSelected(2);
                    DatabaseService().killAllConnectionsExceptCurrent();
                    Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const ShelterPage(
                                  selectedIconIndex: 2,
                                )));
                  } else {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const LoginPage()));
                  }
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
                  if (loginState.isLoggedIn) {
                    DatabaseService().killAllConnectionsExceptCurrent();
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ProfilePage(
                          selectedIconIndex: 3,
                        ),
                      ),
                    );
                  } else {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const LoginPage()));
                  }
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
