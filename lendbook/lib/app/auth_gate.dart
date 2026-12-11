import 'package:flutter/material.dart';
import 'package:lendbook/core/repositories/auth_repository.dart';
import 'package:lendbook/features/auth/login_screen.dart';
import 'package:lendbook/features/home/main_shell.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthGate extends StatefulWidget{
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate>{
  final _auth = AuthRepository();
  late final Stream<User?> _authState = _auth.authStateChange;

  @override
  Widget build(BuildContext context){
    return StreamBuilder<User?>(
      stream: _authState, 
      builder: (context, snapshot){
        if(snapshot.connectionState == ConnectionState.waiting){
          return Scaffold(
            body: const Center(child: CircularProgressIndicator()),
          );
        }
        if(snapshot.hasError){
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Не вдалося перевірити стан входу: ${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          );
        }
        if(snapshot.hasData){
          return const MainShell();
        }
        return const LoginScreen();
      },
    );
  }
}