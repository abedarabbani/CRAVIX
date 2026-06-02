import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ReviewPage extends StatefulWidget {
  const ReviewPage({super.key});

  @override
  State<ReviewPage> createState() => _ReviewPageState();
}

class _ReviewPageState extends State<ReviewPage> {

  final reviewController = TextEditingController();

  CollectionReference reviewRef =
      FirebaseFirestore.instance.collection("reviews");

  Future<String> getUserName() async {

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return "User";

    var doc = await FirebaseFirestore.instance
        .collection("users")
        .doc(user.uid)
        .get();

    return doc.exists ? doc["name"] ?? "User" : "User";
  }

  Future<void> addReview() async {

    if (reviewController.text.isEmpty) return;

    final user = FirebaseAuth.instance.currentUser;

    String name = await getUserName();

    await reviewRef.add({
      "name": name,
      "review": reviewController.text,
      "uid": user?.uid,
      "createdAt": DateTime.now(),
    });

    reviewController.clear();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Review Added")),
    );
  }

  Widget reviewCard(String name, String review) {

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),

      decoration: BoxDecoration(
        color: Colors.white10,
        borderRadius: BorderRadius.circular(18),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [

          Text(
            name,
            style: const TextStyle(
              color: Colors.orange,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            review,
            style: const TextStyle(color: Colors.white),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff121212),

      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text("Customer Reviews"),
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: reviewRef.orderBy("createdAt", descending: true).snapshots(),

        builder: (context, snapshot) {

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          var docs = snapshot.data!.docs;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),

            child: Column(
              children: [

                TextField(
                  controller: reviewController,
                  maxLines: 5,

                  style: const TextStyle(color: Colors.white),

                  decoration: InputDecoration(
                    hintText: "Write your review...",
                    hintStyle: const TextStyle(color: Colors.white70),
                    filled: true,
                    fillColor: Colors.white10,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  height: 50,

                  child: ElevatedButton(
                    onPressed: addReview,
                    child: const Text("Submit Review"),
                  ),
                ),

                const SizedBox(height: 30),

                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: docs.length,

                  itemBuilder: (context, index) {
                    var data = docs[index];

                    return reviewCard(
                      data["name"] ?? "User",
                      data["review"] ?? "",
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}