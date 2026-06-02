import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'bkash_payment_page.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {

  final String uid = FirebaseAuth.instance.currentUser!.uid;

  CollectionReference cartRef =
      FirebaseFirestore.instance.collection("cart");

  //  ONLY CURRENT USER CART
  Stream<QuerySnapshot> getCartItems() {
    return cartRef.where("uid", isEqualTo: uid).snapshots();
  }

  // TOTAL CALCULATION
  int calculateTotal(List<QueryDocumentSnapshot> docs) {
    int total = 0;

    for (var d in docs) {
      int price = int.tryParse(d["price"].toString()) ?? 0;
      int qty = d["quantity"] ?? 1;

      total += price * qty;
    }

    return total;
  }

  //  INCREASE QUANTITY
  Future<void> increaseQty(String docId, int qty) async {
    await cartRef.doc(docId).update({
      "quantity": qty + 1,
    });
  }

  //  DECREASE QUANTITY
  Future<void> decreaseQty(String docId, int qty) async {
    if (qty <= 1) return;

    await cartRef.doc(docId).update({
      "quantity": qty - 1,
    });
  }

  //  DELETE ITEM
  Future<void> deleteItem(String docId) async {
    await cartRef.doc(docId).delete();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Item removed"),
        backgroundColor: Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff121212),

      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text(
          "My Cart",
          style: TextStyle(color: Colors.white),
        ),
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: getCartItems(),

        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.orange),
            );
          }

          var docs = snapshot.data!.docs;

          int total = calculateTotal(docs);

          if (docs.isEmpty) {
            return const Center(
              child: Text(
                "Cart is empty",
                style: TextStyle(color: Colors.white),
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),

            child: Column(
              children: [

                //  TOTAL BOX
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: const Color(0xff1e1e1e),
                    borderRadius: BorderRadius.circular(15),
                  ),

                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Total",
                        style: TextStyle(color: Colors.white70),
                      ),

                      Text(
                        "৳$total",
                        style: const TextStyle(
                          color: Colors.orange,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                //  CART ITEMS
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: docs.length,

                  itemBuilder: (context, index) {
                    var data = docs[index];

                    int qty = data["quantity"] ?? 1;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 15),
                      padding: const EdgeInsets.all(12),

                      decoration: BoxDecoration(
                        color: const Color(0xff1e1e1e),
                        borderRadius: BorderRadius.circular(15),
                      ),

                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,

                        children: [

                          // NAME + PRICE
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                data["name"],
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              const SizedBox(height: 5),

                              Text(
                                "৳${data["price"]}",
                                style: const TextStyle(
                                  color: Colors.orange,
                                ),
                              ),
                            ],
                          ),

                          //  QUANTITY CONTROLS
                          Row(
                            children: [

                              IconButton(
                                icon: const Icon(Icons.remove,
                                    color: Colors.white),
                                onPressed: () {
                                  decreaseQty(data.id, qty);
                                },
                              ),

                              Text(
                                "$qty",
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                ),
                              ),

                              IconButton(
                                icon: const Icon(Icons.add,
                                    color: Colors.white),
                                onPressed: () {
                                  increaseQty(data.id, qty);
                                },
                              ),

                              IconButton(
                                icon: const Icon(Icons.delete,
                                    color: Colors.red),
                                onPressed: () {
                                  deleteItem(data.id);
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),

                const SizedBox(height: 25),

                //  CHECKOUT BUTTON
                SizedBox(
                  width: double.infinity,
                  height: 55,

                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                    ),

                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => BkashPaymentPage(
                            itemName: "Cart Order",
                            amount: total.toString(),
                          ),
                        ),
                      );
                    },

                    child: const Text(
                      "Checkout",
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.white,
                      ),
                    ),
                  ),
                )
              ],
            ),
          );
        },
      ),
    );
  }
}