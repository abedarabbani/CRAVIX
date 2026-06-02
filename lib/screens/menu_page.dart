import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'bkash_payment_page.dart';
import 'cart_page.dart';
import 'help_page.dart';
import 'login_page.dart';
import 'profile_page.dart';
import 'review_page.dart';

class MenuPage extends StatelessWidget {
  const MenuPage({super.key});

  // CART ADD (FIXED + UID + QUANTITY LOGIC)
  Future<void> addToCart(
    BuildContext context,
    String name,
    String price,
    String image,
  ) async {

    final uid = FirebaseAuth.instance.currentUser!.uid;

    final cartRef = FirebaseFirestore.instance.collection("cart");

    try {

      //  CHECK SAME USER + SAME ITEM
      var existing = await cartRef
          .where("uid", isEqualTo: uid)
          .where("name", isEqualTo: name)
          .get();

      if (existing.docs.isNotEmpty) {

        //  UPDATE QUANTITY
        var doc = existing.docs.first;

        int currentQty = doc["quantity"] ?? 1;

        await cartRef.doc(doc.id).update({
          "quantity": currentQty + 1,
        });

      } else {

        //  NEW ITEM
        await cartRef.add({
          "uid": uid,
          "name": name,
          "price": price,
          "image": image,
          "quantity": 1,
          "createdAt": DateTime.now(),
        });
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.orange,
          content: Text("$name added to cart"),
        ),
      );

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  Widget foodCard(
    BuildContext context,
    String image,
    String name,
    String price,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: const Color(0xff1e1e1e),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [

            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: SizedBox(
                height: 110,
                width: 110,
                child: Image.asset(image, fit: BoxFit.cover),
              ),
            ),

            const SizedBox(width: 15),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Text(
                    name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    "৳ $price",
                    style: const TextStyle(
                      color: Colors.orange,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 15),

                  Row(
                    children: [

                      Expanded(
                        child: SizedBox(
                          height: 42,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xff2b2b2b),
                            ),

                            onPressed: () {
                              addToCart(context, name, price, image);
                            },

                            child: const Text(
                              "Cart",
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(width: 10),

                      Expanded(
                        child: SizedBox(
                          height: 42,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.orange,
                            ),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => BkashPaymentPage(
                                    itemName: name,
                                    amount: price,
                                  ),
                                ),
                              );
                            },
                            child: const Text(
                              "Order",
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ),
                      ),
                    ],
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff121212),

      drawer: Drawer(
        backgroundColor: const Color(0xff1a1a1a),
        child: ListView(
          children: [

            Container(
              height: 170,
              color: Colors.orange,
              child: const Center(
                child: Text(
                  "CRAVIX MENU",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            ListTile(
              leading: const Icon(Icons.person, color: Colors.orange),
              title: const Text("Profile",
                  style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ProfilePage()),
                );
              },
            ),

            ListTile(
              leading: const Icon(Icons.shopping_cart, color: Colors.orange),
              title: const Text("My Cart",
                  style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CartPage()),
                );
              },
            ),

            ListTile(
              leading: const Icon(Icons.rate_review, color: Colors.orange),
              title: const Text("Add Review",
                  style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ReviewPage()),
                );
              },
            ),

            ListTile(
              leading: const Icon(Icons.help, color: Colors.orange),
              title: const Text("Help",
                  style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const HelpPage()),
                );
              },
            ),
          ],
        ),
      ),

      appBar: AppBar(
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          "CRAVIX MENU",
          style: TextStyle(color: Colors.white),
        ),

        actions: [
          TextButton.icon(
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const LoginPage()),
              );
            },
            icon: const Icon(Icons.logout, color: Colors.red),
            label: const Text("Logout",
                style: TextStyle(color: Colors.red)),
          )
        ],
      ),

      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [

          foodCard(context, "assets/burger.jpg", "Cheese Burger", "250"),
          foodCard(context, "assets/pizza.jpg", "Hot Pizza", "550"),
          foodCard(context, "assets/drinks.jpg", "Cold Drinks", "120"),
          foodCard(context, "assets/french_fries.jpg", "French Fries", "180"),
        ],
      ),
    );
  }
}