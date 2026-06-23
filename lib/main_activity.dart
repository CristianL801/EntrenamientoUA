import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; 
import 'package:provider/provider.dart';
import 'routine_provider.dart';
import 'routine_screen.dart';
import 'auth_screen.dart';
import 'form_screen.dart';
import 'history_screen.dart';
 
const kFondo    = Color(0xFF0D0D0D);
const kSuperfic = Color(0xFF121212);
const kBorde    = Color(0xFF1E1E1E);
const kTexto    = Color(0xFFFFFFFF);
const kOpaco    = Color(0xFF555555);
const kNaranja  = Color(0xFFE05C2A); 
const kAzul     = Color(0xFF4A8FE7); 
const kAmbar    = Color(0xFFE07A2A); 
 

class MainActivity extends StatefulWidget {
  const MainActivity({super.key});
 
  @override
  State<MainActivity> createState() => _MainActivityState();
}
 
class _MainActivityState extends State<MainActivity> {
  int _paginaActual = 0;
 
  final List<Widget> _pantallas = [
    const _PantallaInicio(),
    const HistoryScreen(),
    const Center(child: Text('Metas próximamente', style: TextStyle(color: kOpaco))),
  ];
 
  void _cerrarSesion() async {
    await FirebaseAuth.instance.signOut();
    if (mounted) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const AuthScreen()));
    }
  }
 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kFondo,
      appBar: AppBar(
        backgroundColor: kFondo,
        elevation: 0,
        titleSpacing: 20,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text('ENTRENAMIENTO PERSONALIZADO',
                style: TextStyle(color: kTexto, fontSize: 16, fontWeight: FontWeight.w700, letterSpacing: 1.5)),
            Text('Universidad autónoma',
                style: TextStyle(color: kOpaco, fontSize: 11)),
          ],
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(0.5),
          child: Divider(height: 0.5, color: kBorde),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: GestureDetector(
              onTap: _cerrarSesion,
              child: Container(
                width: 36, height: 36,
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1A1A),
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFF2A2A2A), width: 0.5),
                ),
                child: const Icon(Icons.logout_rounded, color: Color(0xFF888888), size: 18),
              ),
            ),
          ),
        ],
      ),
      body: _pantallas[_paginaActual],
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Divider(height: 0.5, color: kBorde),
          NavigationBar(
            backgroundColor: const Color(0xFF111111),
            selectedIndex: _paginaActual,
            onDestinationSelected: (i) => setState(() => _paginaActual = i),
            height: 64,
            indicatorColor: Colors.transparent,
            destinations: const [
              NavigationDestination(icon: Icon(Icons.add_circle_outline_rounded), selectedIcon: Icon(Icons.add_circle_rounded), label: 'Registrar'),
              NavigationDestination(icon: Icon(Icons.history_rounded), selectedIcon: Icon(Icons.history_rounded), label: 'Historial'),              
            ],
          ),
        ],
      ),
    );
  }
}
 

class _PantallaInicio extends StatelessWidget {
  const _PantallaInicio();
 
  String get _nombre => FirebaseAuth.instance.currentUser?.displayName?.split(' ').first ?? 'Atleta';
 
  String get _saludo {
    final hora = DateTime.now().hour;
    if (hora < 12) return 'Buenos días';
    if (hora < 18) return 'Buenas tardes';
    return 'Buenas noches';
  }
 
  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final String uid = user?.uid ?? "invitado";

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('entrenamientos')
          .where('userId', isEqualTo: uid)
          .snapshots(),
      builder: (context, snapshot) {
        int totalSesiones = 0;
        double totalHoras = 0.0;

        if (snapshot.hasData) {
          var docs = snapshot.data!.docs;
          totalSesiones = docs.length;

          for (var doc in docs) {
            final data = doc.data() as Map<String, dynamic>;
            final detalle = data['detalle']?.toString() ?? '';

            if (detalle.contains('min')) {
              final partes = detalle.split(' ');
              final minutos = double.tryParse(partes[0]) ?? 0.0;
              totalHoras += minutos / 60.0;
            } else {
              totalHoras += 1.5; 
            }
          }
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 28, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
 
              Text('$_saludo,', style: const TextStyle(color: kTexto, fontSize: 26, fontWeight: FontWeight.w700)),
              Text('$_nombre.', style: const TextStyle(color: kNaranja, fontSize: 26, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              const Text('¿Qué entrenaste hoy?', style: TextStyle(color: Color(0xFF888888), fontSize: 15)),
              const SizedBox(height: 24),
 
              // --- SECCIÓN INTERACTIVA: ¿QUÉ TOCA ENTRENAR HOY? ---
              const Text('¿QUÉ TOCA ENTRENAR HOY?', style: TextStyle(color: kOpaco, fontSize: 11, letterSpacing: 1.5)),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(child: _BotonRutina(titulo: 'Pecho', id: 'pecho', color: kAzul)),
                  const SizedBox(width: 10),
                  Expanded(child: _BotonRutina(titulo: 'Espalda', id: 'espalda', color: kNaranja)),
                  const SizedBox(width: 10),
                  Expanded(child: _BotonRutina(titulo: 'Piernas', id: 'piernas', color: Colors.purpleAccent)),
                ],
              ),
              const SizedBox(height: 32),

              const Text('REGISTRAR SESIÓN', style: TextStyle(color: kOpaco, fontSize: 11, letterSpacing: 1.5)),
              const SizedBox(height: 14),
              _TarjetaDeporte(
                titulo: 'Gimnasio',
                subtitulo: 'Fuerza · Hipertrofia ',
                icono: Icons.fitness_center_rounded,
                color: kAzul,
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FormScreen(esGym: true))),
              ),
              const SizedBox(height: 12),
              _TarjetaDeporte(
                titulo: 'Básquetbol',
                subtitulo: 'Técnica · Táctica · Físico',
                icono: Icons.sports_basketball_rounded,
                color: kAmbar,
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FormScreen(esGym: false))),
              ),
              const SizedBox(height: 32),
 
              const Text('TU SEMANA', style: TextStyle(color: kOpaco, fontSize: 11, letterSpacing: 1.5)),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(child: _StatCard(label: 'Sesiones', valor: '$totalSesiones', unidad: '/ tot')),
                  const SizedBox(width: 10),
                  Expanded(child: _StatCard(label: 'Tiempo total', valor: totalHoras.toStringAsFixed(1), unidad: 'hrs')),
                ],
              ),
              const SizedBox(height: 12),
 
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(color: kSuperfic, borderRadius: BorderRadius.circular(16), border: Border.all(color: kBorde, width: 0.5)),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('RACHA ACTUAL', style: TextStyle(color: kOpaco, fontSize: 11, letterSpacing: 1.5)),
                          const SizedBox(height: 6),
                          Text.rich(TextSpan(children: [
                            TextSpan(text: '$totalSesiones ', style: const TextStyle(color: kNaranja, fontSize: 32, fontWeight: FontWeight.w700)),
                            const TextSpan(text: 'días', style: TextStyle(color: Color(0xFF888888), fontSize: 15)),
                          ])),
                          const Text('Sigue así, no pares 💪', style: TextStyle(color: kOpaco, fontSize: 12)),
                        ],
                      ),
                    ),
                    Row(
                      children: List.generate(7, (index) {
                        bool entreno = index < totalSesiones;
                        return Padding(
                          padding: const EdgeInsets.only(left: 5),
                          child: Container(
                            width: 24, height: 24,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: entreno ? kNaranja.withOpacity(0.18) : Colors.transparent,
                              border: Border.all(color: entreno ? kNaranja : kBorde, width: 0.5),
                            ),
                            child: entreno ? const Icon(Icons.check_rounded, size: 13, color: kNaranja) : null,
                          ),
                        );
                      }),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
 
class _TarjetaDeporte extends StatelessWidget {
  final String titulo, subtitulo;
  final IconData icono;
  final Color color;
  final VoidCallback onTap;
 
  const _TarjetaDeporte({required this.titulo, required this.subtitulo, required this.icono, required this.color, required this.onTap});
 
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: kSuperfic,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: kBorde, width: 0.8),
        ),
        child: IntrinsicHeight(
          child: Row(
            children: [
              Container(width: 4, color: color), 
              const SizedBox(width: 14),
              Container(
                width: 46, height: 46,
                margin: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(14)),
                child: Icon(icono, color: color, size: 22),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(titulo, style: const TextStyle(color: kTexto, fontSize: 16, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 2),
                    Text(subtitulo, style: const TextStyle(color: Color(0xFF888888), fontSize: 12)),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: kOpaco.withOpacity(0.6), size: 20),
              const SizedBox(width: 16),
            ],
          ),
        ),
      ),
    );
  }
}
 
class _StatCard extends StatelessWidget {
  final String label, valor, unidad;
 
  const _StatCard({required this.label, required this.valor, required this.unidad});
 
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: kSuperfic, borderRadius: BorderRadius.circular(14), border: Border.all(color: kBorde, width: 0.5)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label.toUpperCase(), style: const TextStyle(color: kOpaco, fontSize: 10, letterSpacing: 1.2)),
          const SizedBox(height: 8),
          Text.rich(TextSpan(children: [
            TextSpan(text: valor, style: const TextStyle(color: kTexto, fontSize: 22, fontWeight: FontWeight.w700)),
            TextSpan(text: ' $unidad', style: const TextStyle(color: kOpaco, fontSize: 12)),
          ])),
        ],
      ),
    );
  }
}

class _BotonRutina extends StatelessWidget {
  final String titulo, id;
  final Color color;

  const _BotonRutina({required this.titulo, required this.id, required this.color});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Provider.of<RoutineProvider>(context, listen: false).loadRoutine(id);
        Navigator.push(context, MaterialPageRoute(builder: (_) => const RoutineScreen()));
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.5), width: 1),
        ),
        alignment: Alignment.center,
        child: Text(titulo, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 13)),
      ),
    );
  }
}