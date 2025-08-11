import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fluttertoast/fluttertoast.dart';

class AddTodo extends StatefulWidget {
  const AddTodo({super.key});

  @override
  State<AddTodo> createState() => _AddTodoState();
}

class _AddTodoState extends State<AddTodo> {
  TextEditingController titleController = TextEditingController();
  TextEditingController descriptionController = TextEditingController();

  addTaskToDatabase() async {
    try {
      final FirebaseAuth auth = FirebaseAuth.instance;
      final user = auth.currentUser ;
      if (user != null) {
        final uid = user.uid;
        var time = DateTime.now();

        await FirebaseFirestore.instance
            .collection('tasks')
            .doc(uid)
            .collection('userTasks')
            .doc(time.toString())
            .set({
          'title': titleController.text,
          'description': descriptionController.text,
          'time': time.toString(),
        });
        Fluttertoast.showToast(msg: 'Task Added Successfully');
      } else {
        Fluttertoast.showToast(msg: 'User  not logged in');
      }
    } catch (e) {
      Fluttertoast.showToast(msg: 'Error adding task: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.grey[700],
        title: const Text('Add ToDo'),
        centerTitle: true,
      ),
      body: Container(
        padding: const EdgeInsets.all(10.0),
        child: Column(
          children: [
            const SizedBox(height: 40.0),
            const Text(
              'Add Tasks',
              style: TextStyle(
                fontSize: 20.0,
              ),
            ),
            const SizedBox(height: 50.0),
            TextField(
              controller: titleController,
              decoration: InputDecoration(
                labelText: 'Title',
                labelStyle: TextStyle(color: Colors.grey.shade700),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10.0),
                ),
              ),
            ),
            const SizedBox(height: 15.0),
            TextField(
              controller: descriptionController,
              decoration: InputDecoration(
                labelText: 'Description',
                labelStyle: TextStyle(color: Colors.grey.shade700),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10.0),
                ),
              ),
            ),
            const SizedBox(height: 35.0),
            Container(
              width: double.infinity,
              height: 50.0,
              child: ElevatedButton(
                onPressed: () {
                  addTaskToDatabase();
                  Navigator.pop(context);
                },
                child: const Text('Add Todo'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple.shade300,
                  textStyle: const TextStyle(
                    fontSize: 20.0,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}