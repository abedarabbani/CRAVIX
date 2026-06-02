import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class BkashPaymentPage extends StatefulWidget {

  final String itemName;
  final String amount;

  const BkashPaymentPage({
    super.key,
    required this.itemName,
    required this.amount,
  });

  @override
  State<BkashPaymentPage> createState() =>
      _BkashPaymentPageState();
}

class _BkashPaymentPageState
    extends State<BkashPaymentPage> {

  final numberController = TextEditingController();
  final pinController = TextEditingController();

  bool isLoading = false;

  // PAYMENT FUNCTION
  Future<void> confirmPayment() async {

    if (numberController.text.isEmpty ||
        pinController.text.isEmpty) {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Fill all fields"),
        ),
      );
      return;
    }

    setState(() => isLoading = true);

    try {

      final user = FirebaseAuth.instance.currentUser;

      if (user == null) return;

      //  SAVE ORDER
      await FirebaseFirestore.instance
          .collection("orders")
          .add({

        "uid": user.uid,
        "itemName": widget.itemName,
        "amount": widget.amount,
        "bkashNumber": numberController.text,
        "createdAt": DateTime.now(),
        "status": "Completed",
      });

      //  CLEAR USER CART
      var cartDocs = await FirebaseFirestore.instance
          .collection("cart")
          .where("uid", isEqualTo: user.uid)
          .get();

      for (var doc in cartDocs.docs) {
        await doc.reference.delete();
      }

      //  SUCCESS DIALOG
      showDialog(
        context: context,

        builder: (_) => AlertDialog(

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),

          title: const Row(
            children: [

              Icon(
                Icons.check_circle,
                color: Colors.green,
              ),

              SizedBox(width: 10),

              Text("Payment Successful"),
            ],
          ),

          content: Text(
            "৳${widget.amount} payment completed successfully.",
          ),

          actions: [

            TextButton(
              onPressed: () {

                Navigator.pop(context);
                Navigator.pop(context);
              },

              child: const Text("Done"),
            )
          ],
        ),
      );

    } catch (e) {

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );

    }

    setState(() => isLoading = false);
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: const Color(0xffe2136e),

      body: SafeArea(
        child: SingleChildScrollView(

          child: Column(
            children: [

              // TOP BAR
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 18,
                ),

                child: Row(
                  children: [

                    IconButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },

                      icon: const Icon(
                        Icons.arrow_back_ios,
                        color: Colors.white,
                      ),
                    ),

                    const SizedBox(width: 10),

                    const Text(
                      "bKash",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // MAIN CARD
              Container(
                margin: const EdgeInsets.all(18),
                padding: const EdgeInsets.all(22),

                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(28),
                ),

                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,

                  children: [

                    Row(
                      mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,

                      children: [

                        const Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,

                          children: [

                            Text(
                              "Send Money",
                              style: TextStyle(
                                color: Colors.black54,
                                fontSize: 15,
                              ),
                            ),

                            SizedBox(height: 5),

                            Text(
                              "bKash Payment",
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight:
                                FontWeight.bold,
                              ),
                            ),
                          ],
                        ),

                        Container(
                          height: 60,
                          width: 60,

                          decoration: BoxDecoration(
                            color: const Color(0xffe2136e),
                            borderRadius:
                            BorderRadius.circular(18),
                          ),

                          child: const Center(
                            child: Text(
                              "b",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 38,
                                fontWeight:
                                FontWeight.bold,
                              ),
                            ),
                          ),
                        )
                      ],
                    ),

                    const SizedBox(height: 35),

                    // ITEM BOX
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),

                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius:
                        BorderRadius.circular(18),
                      ),

                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,

                        children: [

                          const Text(
                            "Selected Item",
                            style: TextStyle(
                              color: Colors.black54,
                              fontSize: 14,
                            ),
                          ),

                          const SizedBox(height: 8),

                          Text(
                            widget.itemName,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight:
                              FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 20),

                          const Text(
                            "Payment Amount",
                            style: TextStyle(
                              color: Colors.black54,
                              fontSize: 14,
                            ),
                          ),

                          const SizedBox(height: 8),

                          Text(
                            "৳${widget.amount}",
                            style: const TextStyle(
                              color: Color(0xffe2136e),
                              fontSize: 34,
                              fontWeight:
                              FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 30),

                    // NUMBER FIELD
                    TextField(
                      controller: numberController,
                      keyboardType: TextInputType.phone,

                      decoration: InputDecoration(
                        hintText: "Enter bKash Number",

                        prefixIcon: const Icon(
                          Icons.phone_android,
                          color: Color(0xffe2136e),
                        ),

                        filled: true,
                        fillColor: Colors.grey.shade100,

                        border: OutlineInputBorder(
                          borderRadius:
                          BorderRadius.circular(18),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // PIN FIELD
                    TextField(
                      controller: pinController,
                      obscureText: true,

                      decoration: InputDecoration(
                        hintText: "Enter PIN",

                        prefixIcon: const Icon(
                          Icons.lock,
                          color: Color(0xffe2136e),
                        ),

                        filled: true,
                        fillColor: Colors.grey.shade100,

                        border: OutlineInputBorder(
                          borderRadius:
                          BorderRadius.circular(18),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),

                    const SizedBox(height: 35),

                    // BUTTON
                    SizedBox(
                      width: double.infinity,
                      height: 58,

                      child: ElevatedButton(

                        style:
                        ElevatedButton.styleFrom(
                          backgroundColor:
                          const Color(0xffe2136e),

                          elevation: 0,

                          shape:
                          RoundedRectangleBorder(
                            borderRadius:
                            BorderRadius.circular(18),
                          ),
                        ),

                        onPressed:
                        isLoading ? null : confirmPayment,

                        child: isLoading
                            ? const CircularProgressIndicator(
                          color: Colors.white,
                        )
                            : const Text(
                          "Confirm Payment",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 19,
                            fontWeight:
                            FontWeight.bold,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    const Center(
                      child: Text(
                        "Your transaction is secure & encrypted",
                        style: TextStyle(
                          color: Colors.black45,
                          fontSize: 13,
                        ),
                      ),
                    )
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}