import 'package:flutter/material.dart';
import 'package:todo_app/screens/authform.dart'; 

class AuthScreen extends StatelessWidget {
  const AuthScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.grey[700],
        title: const Text('Authentication'),
        centerTitle: true,
      ),
      body: const AuthForm(), 
    );
  }
}