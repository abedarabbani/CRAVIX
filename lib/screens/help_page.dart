import 'package:flutter/material.dart';

class HelpPage extends StatelessWidget {
  const HelpPage({super.key});

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: const Color(0xff121212),

      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text("Help & Guide", style: TextStyle(color: Color.fromARGB(255, 225, 114, 114)),),
      ),

      body: const Padding(
        padding: EdgeInsets.all(20),

        child: SingleChildScrollView(
          child: Text(
            '''
1. Login or Register to enter the app.

2. Browse delicious food items from the menu page.

3. Click "Add To Cart" to add items.

4. Open "My Cart" from menu drawer.

5. Enter checkout address.

6. Click Confirm Order to place order.

7. Add your reviews from Add Review page.

8. Update your profile anytime.

9. Use Logout button to exit account.

Thank you for using CRAVIX ❤️
''',

            style: TextStyle(
              color: Color.fromARGB(255, 235, 234, 234),
              fontSize: 18,
              height: 1.8,
            ),
          ),
        ),
      ),
    );
  }
}