import 'package:flutter/material.dart';
import 'homePage_NGO.dart';
import 'morePage_NGO.dart';
import 'searchPage_NGO.dart';
import 'eventCreationForm.dart';
import 'manageEventPage.dart';

class BottomNavBarNGO extends StatelessWidget {
  final int selectedIndex;

  BottomNavBarNGO({required this.selectedIndex});

  void _navigateToScreen(BuildContext context, int index) {
    if (index == selectedIndex) return; // Prevents reloading the same page

    Widget screen;
    switch (index) {
      case 0:
        screen = DashboardPage();
        break;
      case 1:
        screen = EventCreationFormScreen();
        break;
      case 2:
        screen = SearchPageNGO();
        break;
      case 3:
        screen = ManageEventsPage();
        break;
      case 4:
        screen = MorePageNGO();
        break;
      default:
        return; // Add navigation for other pages if needed
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => screen),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      height: 70,
      decoration: BoxDecoration(
        color: Color(0xFFFDF6E4),
        borderRadius: BorderRadius.circular(35),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(35),
        child: Container(
          decoration: BoxDecoration(
            color: Color(0xFFF1E5CA),
            borderRadius: BorderRadius.circular(35),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildNavItem(Icons.home_filled, 0, context),
              _buildNavItem(Icons.add_to_photos, 1, context),
              _buildNavItem(Icons.search, 2, context),
              _buildNavItem(Icons.calendar_month, 3, context),
              _buildNavItem(Icons.more_horiz, 4, context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, int index, BuildContext context) {
    return InkWell(
      onTap: () => _navigateToScreen(context, index),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: selectedIndex == index ? Color(0xFF578E7E) : Colors.black, size: 28),
          if (selectedIndex == index)
            SizedBox(height: 4),
          if (selectedIndex == index)
            Container(height: 2, width: 20, color: Color(0xFF578E7E)),

        ],
      ),
    );
  }
}
