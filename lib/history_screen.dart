import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'registro.dart';


const kFondo    = Color(0xFF0D0D0D);
const kSuperfic = Color(0xFF121212);
const kBorde    = Color(0xFF1E1E1E);
const kTexto    = Color(0xFFFFFFFF);
const kOpaco    = Color(0xFF555555);
const kNaranja  = Color(0xFFE05C2A);
const kAzul     = Color(0xFF4A8FE7);
const kAmbar    = Color(0xFFE07A2A);

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final String uid = user?.uid ?? "invitado";

    return Scaffold(
      backgroundColor: kFondo, 
      appBar: AppBar(
        backgroundColor: kFondo,
        elevation: 0,
        automaticallyImplyLeading: false, 
        titleSpacing: 20,
        title: const Text(
          "MI ACTIVIDAD", 
          style: TextStyle(color: kTexto, fontWeight: FontWeight.w700, fontSize: 16, letterSpacing: 1.5)
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(0.5),
          child: Divider(height: 0.5, color: kBorde),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('entrenamientos')
            .where('userId', isEqualTo: uid)
            .orderBy('timestamp', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text("Error de conexión al historial", style: TextStyle(color: Colors.redAccent)));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(kNaranja)));
          }

          var docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return const Center(
              child: Text(
                "Aún no tienes entrenamientos registrados.", 
                style: TextStyle(color: kOpaco, fontSize: 14)
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            itemCount: docs.length,
            itemBuilder: (c, i) {
              var reg = Registro.fromFirestore(docs[i].data() as Map<String, dynamic>);
              
              
              final Color colorItem = reg.tipo == "Gym" ? kAzul : kAmbar;

              return Container(
                margin: const EdgeInsets.symmetric(vertical: 6),
                decoration: BoxDecoration(
                  color: kSuperfic,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: kBorde, width: 0.8), 
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  leading: Container(
                    width: 40, height: 40,
                    decoration: BoxDecoration(
                      color: colorItem.withOpacity(0.12), 
                      borderRadius: BorderRadius.circular(10)
                    ),
                    child: Icon(
                      reg.tipo == "Gym" ? Icons.fitness_center_rounded : Icons.sports_basketball_rounded, 
                      color: colorItem, 
                      size: 20
                    ),
                  ),
                  title: Text(
                    reg.tipo, 
                    style: const TextStyle(color: kTexto, fontWeight: FontWeight.bold, fontSize: 15)
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(reg.detalle, style: const TextStyle(color: Color(0xFF888888), fontSize: 13)),
                  ),
                  trailing: Text(
                    reg.hora, 
                    style: const TextStyle(color: kOpaco, fontSize: 12, fontWeight: FontWeight.w500)
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}