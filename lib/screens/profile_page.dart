import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {

  bool isEditing = false;

  final nameController = TextEditingController();
  final locationController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();

  bool isLoading = true;

  String profileImage =
      "assets/profile.jpg";

  @override
  void initState() {
    super.initState();
    loadUserData();
  }

  //  LOAD USER DATA
  Future<void> loadUserData() async {

    try {

      User? user =
      FirebaseAuth.instance.currentUser;

      if (user == null) return;

      String uid = user.uid;

      // EMAIL DIRECT FROM FIREBASE AUTH
      emailController.text =
          user.email ?? "";

      DocumentSnapshot data =
      await FirebaseFirestore.instance
          .collection("users")
          .doc(uid)
          .get();

      if (data.exists) {

        nameController.text =
            data["name"] ?? "";

        locationController.text =
            data["location"] ?? "";

        phoneController.text =
            data["phone"] ?? "";

        // IF PHOTO SAVED
        if (data["photo"] != null &&
            data["photo"] != "") {

          profileImage = data["photo"];
        }
      }

    } catch (e) {

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error: $e"),
        ),
      );
    }

    setState(() {
      isLoading = false;
    });
  }

  //  UPDATE PROFILE
  Future<void> updateProfile() async {

    try {

      String uid =
          FirebaseAuth.instance.currentUser!.uid;

      await FirebaseFirestore.instance
          .collection("users")
          .doc(uid)
          .update({

        "name":
        nameController.text.trim(),

        "location":
        locationController.text.trim(),

        "phone":
        phoneController.text.trim(),

        "photo":
        profileImage,

      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Profile Updated Successfully",
          ),
        ),
      );

    } catch (e) {

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error: $e"),
        ),
      );
    }
  }

  Widget profileBox(
      String title,
      TextEditingController controller,
      ) {

    return Container(
      margin: const EdgeInsets.only(bottom: 18),

      child: TextField(
        controller: controller,

        //  EMAIL ALWAYS READ ONLY
        enabled:
        title == "Email"
            ? false
            : isEditing,

        style: const TextStyle(
          color: Colors.white,
        ),

        decoration: InputDecoration(

          labelText: title,

          labelStyle: const TextStyle(
            color: Colors.white70,
          ),

          filled: true,
          fillColor: Colors.white10,

          border: OutlineInputBorder(
            borderRadius:
            BorderRadius.circular(15),
          ),

          focusedBorder: OutlineInputBorder(
            borderRadius:
            BorderRadius.circular(15),

            borderSide: const BorderSide(
              color: Colors.orange,
              width: 2,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor:
      const Color(0xff121212),

      appBar: AppBar(
        backgroundColor: Colors.black,

        title: const Text(
          "Profile",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: isLoading

          ? const Center(
        child:
        CircularProgressIndicator(
          color: Colors.orange,
        ),
      )

          : SingleChildScrollView(
        padding:
        const EdgeInsets.all(20),

        child: Column(
          children: [

            // PROFILE IMAGE
            CircleAvatar(
              radius: 60,
              backgroundImage:
              AssetImage(profileImage),
            ),

            const SizedBox(height: 15),

            // PHOTO BUTTON
            TextButton.icon(

              onPressed: () {

                ScaffoldMessenger.of(context)
                    .showSnackBar(

                  const SnackBar(
                    content: Text(
                      "This feature is coming soon!",
                    ),
                  ),
                );
              },

              icon: const Icon(
                Icons.camera_alt,
                color: Colors.orange,
              ),

              label: const Text(
                "Change Photo",
                style: TextStyle(
                  color: Colors.orange,
                ),
              ),
            ),

            const SizedBox(height: 30),

            profileBox(
                "Full Name",
                nameController),

            profileBox(
                "Location",
                locationController),

            profileBox(
                "Phone Number",
                phoneController),

            profileBox(
                "Email",
                emailController),

            const SizedBox(height: 10),

            SizedBox(
              width: double.infinity,
              height: 55,

              child: ElevatedButton.icon(

                style:
                ElevatedButton.styleFrom(
                  backgroundColor:
                  Colors.orange,

                  shape:
                  RoundedRectangleBorder(
                    borderRadius:
                    BorderRadius.circular(
                        15),
                  ),
                ),

                onPressed: () async {

                  if (isEditing) {

                    await updateProfile();
                  }

                  setState(() {

                    isEditing =
                    !isEditing;
                  });
                },

                icon: Icon(
                  isEditing
                      ? Icons.save
                      : Icons.edit,
                ),

                label: Text(
                  isEditing
                      ? "Update Profile"
                      : "Edit Profile",
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}