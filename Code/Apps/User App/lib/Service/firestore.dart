import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class UserDataService {
  //get collection of notes
  final CollectionReference userdata =
      FirebaseFirestore.instance.collection('UsersData');

  //create: add a new node
  Future<void> addUserData(String description, String hair, String gender) {
    return userdata
        .doc(FirebaseAuth.instance.currentUser?.email)
        .set({'Description': description, 'Hair': hair, 'Sex': gender});
  }

  //
  Future<bool> doesUserDataExist() async {
    try {
      // Get the document snapshot
      final snapshot = await userdata
          .doc(FirebaseAuth.instance.currentUser?.email)
          .get(); //?????one doubt here it will also consider roomData

      // Check if the document exists
      if (snapshot.exists) {
        // Document exists
        return true;
      } else {
        // Document does not exist
        return false;
      }
    } catch (e) {
      // Error occurred while checking document existence
      print('Error checking document existence: $e');
      return false;
    }
  }

  Future<void> addRoomData(
      String _configurationName,
      String _widthController,
      String _lengthController,
      String _selectedCeil,
      String _selectedFloor,
      String _selectedEast,
      String _selectedWest,
      String _selectedNorth,
      String _selectedSouth,
      bool _rayTracing,
      bool _absorption,
      String _numberofReflection,
      int _temperature,
      int _humidity,
      String _rayNumberController) {
    return userdata
        .doc(FirebaseAuth.instance.currentUser?.email)
        .collection("RoomConfiguration")
        .doc(_configurationName)
        .set({
      'RoomWidth': _widthController,
      'RoomLength': _lengthController,
      'SelectedCeil': _selectedCeil,
      'SelectedFloor': _selectedFloor,
      'SelectedEast': _selectedEast,
      'SelectedWest': _selectedWest,
      'SelectedNorth': _selectedNorth,
      'SelectedSouth': _selectedSouth,
      'RayTracing': _rayTracing,
      'Absorption': _absorption,
      'NumberOfReflections': _numberofReflection,
      'Temperature': _temperature,
      'Humidity': _humidity,
      'RayNumber': _rayNumberController
    });
  }

  //read: get notes from db
  Stream<DocumentSnapshot<Map<String, dynamic>>> getNotesStream(
      String _configurationName) {
    final dataStream = userdata
        .doc(FirebaseAuth.instance.currentUser?.email)
        .collection("RoomConfiguration")
        .doc(_configurationName)
        .snapshots();
    print("\nHello");
    return dataStream;
  }
}
