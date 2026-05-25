import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'main_activity.dart'; 

const kFondo    = Color(0xFF0D0D0D);
const kSuperfic = Color(0xFF121212);
const kBorde    = Color(0xFF1E1E1E);
const kTexto    = Color(0xFFFFFFFF);
const kOpaco    = Color(0xFF555555);
const kNaranja  = Color(0xFFE05C2A);

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _esLogin = true; 

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kFondo, 
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Container(
            padding: const EdgeInsets.all(24.0),
            decoration: BoxDecoration(
              color: kSuperfic,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: kBorde, width: 0.8),
            ),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 10),
                  Icon(
                    _esLogin ? Icons.lock_person_rounded : Icons.person_add_rounded,
                    size: 54,
                    color: kNaranja,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _esLogin ? "INICIAR SESIÓN" : "CREAR CUENTA",
                    style: const TextStyle(
                      color: kTexto, 
                      fontSize: 18, 
                      fontWeight: FontWeight.w700, 
                      letterSpacing: 1.5
                    ),
                  ),
                  const SizedBox(height: 32),

                  TextFormField(
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    style: const TextStyle(color: kTexto), 
                    decoration: const InputDecoration(
                      labelText: "Usuario (Correo)",
                      labelStyle: TextStyle(color: kOpaco, fontSize: 14),
                      prefixIcon: Icon(Icons.email_rounded, color: kOpaco, size: 20),
                      enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: kBorde, width: 0.8),
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: kNaranja, width: 1.2),
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                      ),
                      errorBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.redAccent, width: 0.8),
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                      ),
                      focusedErrorBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.redAccent, width: 1.2),
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) return "Por favor ingresa un correo";
                      if (!value.contains('@')) return "Debe contener un @";
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _passwordCtrl,
                    obscureText: true,
                    style: const TextStyle(color: kTexto),
                    decoration: const InputDecoration(
                      labelText: "Contraseña",
                      labelStyle: TextStyle(color: kOpaco, fontSize: 14),
                      prefixIcon: Icon(Icons.lock_rounded, color: kOpaco, size: 20),
                      enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: kBorde, width: 0.8),
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: kNaranja, width: 1.2),
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                      ),
                      errorBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.redAccent, width: 0.8),
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                      ),
                      focusedErrorBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.redAccent, width: 1.2),
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) return "Por favor ingresa tu contraseña";
                      if (value.length < 6) return "Debe tener al menos 6 caracteres";
                      return null;
                    },
                  ),
                  const SizedBox(height: 28),

                  ElevatedButton(
                    onPressed: _procesarFormulario,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 48),
                      backgroundColor: kNaranja,
                      foregroundColor: kTexto,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, letterSpacing: 0.5),
                    ),
                    child: Text(_esLogin ? "ENTRAR" : "REGISTRARME"),
                  ),
                  const SizedBox(height: 12),

                  TextButton(
                    onPressed: () => setState(() => _esLogin = !_esLogin),
                    style: TextButton.styleFrom(foregroundColor: kNaranja),
                    child: Text(
                      _esLogin 
                        ? "¿No tienes cuenta? Regístrate aquí" 
                        : "¿Ya tienes cuenta? Inicia sesión",
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                    ),
                  ),
                  
                  const SizedBox(height: 8),
                  const Divider(height: 1, color: kBorde),
                  const SizedBox(height: 16),

                  TextButton(
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (context) => const MainActivity()),
                      );
                    },
                    style: TextButton.styleFrom(foregroundColor: const Color(0xFF888888)),
                    child: const Text(
                      "Continuar sin cuenta (Modo Invitado)",
                      style: TextStyle(fontSize: 13, decoration: TextDecoration.underline),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _procesarFormulario() async {
    if (_formKey.currentState!.validate()) {
      try {
        if (_esLogin) {
          await FirebaseAuth.instance.signInWithEmailAndPassword(
            email: _emailCtrl.text.trim(),
            password: _passwordCtrl.text.trim(),
          );
        } else {
          await FirebaseAuth.instance.createUserWithEmailAndPassword(
            email: _emailCtrl.text.trim(),
            password: _passwordCtrl.text.trim(),
          );
        }

        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const MainActivity()),
          );
        }
      } on FirebaseAuthException catch (e) {
        String mensaje = "Ocurrió un error";
        if (e.code == 'user-not-found' || e.code == 'invalid-credential') {
          mensaje = "Usuario o contraseña incorrectos.";
        } else if (e.code == 'email-already-in-use') {
          mensaje = "Este usuario ya está registrado.";
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(mensaje), backgroundColor: Colors.redAccent),
        );
      }
    }
  }
}