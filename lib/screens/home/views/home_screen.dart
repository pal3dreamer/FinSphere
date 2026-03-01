import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold( 
      bottomNavigationBar: BottomNavigationBar(
      backgroundColor: Color(0xFFDCAF02),
      showSelectedLabels: true,
      items: const [ 
      BottomNavigationBarItem(
      icon: Icon(CupertinoIcons.home),
      label: 'Home'
      ),
      BottomNavigationBarItem(icon: Icon(CupertinoIcons.graph_square_fill),
      label: 'Stats'
      ),
      BottomNavigationBarItem(icon: Icon(CupertinoIcons.alarm),
      label: 'Alarms')
    ],
    ),
    );
   
  }
}

// understand what a stateless widget is in flutter