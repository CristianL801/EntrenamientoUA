import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'registro.dart';
import 'package:firebase_auth/firebase_auth.dart';

const kFondo    = Color(0xFF0D0D0D);
const kSuperfic = Color(0xFF121212);
const kBorde    = Color(0xFF1E1E1E);
const kTexto    = Color(0xFFFFFFFF);
const kOpaco    = Color(0xFF555555);
const kAzul     = Color(0xFF4A8FE7); 
const kAmbar    = Color(0xFFE07A2A); 

class FormScreen extends StatefulWidget {
  final bool esGym;
  const FormScreen({super.key, required this.esGym});

  @override
  State<FormScreen> createState() => _FormScreenState();
}

class _FormScreenState extends State<FormScreen> {
  final edt = TextEditingController();
  String radio = "Moderada";
  Map<String, bool> checks = {"Pierna": false, "Espalda": false, "Bíceps": false, "Pecho": false, "Hombro": false, "Tríceps": false, "Antebrazo": false, "gastronemios": false, "abdominales": false, "glúteos": false};

  @override
  Widget build(BuildContext context) {
    final Color colorDeporte = widget.esGym ? kAzul : kAmbar;

    return Scaffold(
      backgroundColor: kFondo, 
      appBar: AppBar(
        backgroundColor: kFondo,
        elevation: 0,
        iconTheme: const IconThemeData(color: kTexto),
        title: Text(
          "Registro ${widget.esGym ? 'Gym' : 'Básquet'}", 
          style: const TextStyle(color: kTexto, fontWeight: FontWeight.w700, fontSize: 16, letterSpacing: 1.2)
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(0.5),
          child: Divider(height: 0.5, color: kBorde),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(children: [
          if (!widget.esGym) ...[
            TextFormField(
              controller: edt,
              style: const TextStyle(color: kTexto),
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: "Minutos de juego",
                labelStyle: const TextStyle(color: kOpaco, fontSize: 14),
                enabledBorder: const OutlineInputBorder(
                  borderSide: BorderSide(color: kBorde, width: 0.8),
                  borderRadius: BorderRadius.all(Radius.circular(12)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: colorDeporte, width: 1.2),
                  borderRadius: const BorderRadius.all(Radius.circular(12)),
                ),
              ),
            ),
            const SizedBox(height: 24),
            ...["Alta", "Moderada", "Baja"].map((t) => RadioListTile<String>(
                title: Text(t, style: const TextStyle(color: kTexto, fontSize: 15)),
                value: t,
                groupValue: radio,
                activeColor: kAmbar, 
                onChanged: (v) => setState(() => radio = v!))),
          ] else
            ...checks.keys.map((k) => CheckboxListTile(
                title: Text(k, style: const TextStyle(color: kTexto, fontSize: 15)),
                value: checks[k],
                activeColor: kAzul, 
                onChanged: (v) => setState(() => checks[k] = v!))),
          const Spacer(),
          
          ElevatedButton(
            onPressed: _save, 
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 48),
              backgroundColor: colorDeporte,
              foregroundColor: kTexto,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
            child: const Text("GUARDAR REGISTRO"),
          ),
        ]),
      ),
    );
  }

  void _save() async {
    final user = FirebaseAuth.instance.currentUser;
    final String uid = user?.uid ?? "invitado";

    String det = widget.esGym
        ? "Músculos: ${checks.entries.where((e) => e.value).map((e) => e.key).join(', ')}"
        : "${edt.text} min ($radio)";

    final nuevo = Registro(
      widget.esGym ? "Gym" : "Básquet",
      det,
      "${DateTime.now().hour}:${DateTime.now().minute.toString().padLeft(2, '0')}"
    );

    Map<String, dynamic> datosParaGuardar = nuevo.toMap();
    datosParaGuardar['userId'] = uid; 

    await FirebaseFirestore.instance.collection('entrenamientos').add(datosParaGuardar);

    if (mounted) Navigator.pop(context);
  }
}