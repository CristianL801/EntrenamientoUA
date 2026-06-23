import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'routine_provider.dart';

class RoutineScreen extends StatelessWidget {
  const RoutineScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const kFondo    = Color(0xFF0D0D0D);
    const kSuperfic = Color(0xFF121212);
    const kBorde    = Color(0xFF1E1E1E);
    const kTexto    = Color(0xFFFFFFFF);
    const kOpaco    = Color(0xFF555555);
    const kAzul     = Color(0xFF4A8FE7);

    final List<String> fallbackImages = [
      'https://images.unsplash.com/photo-1571019614242-c5c5dee9f50b?q=80&w=500&auto=format&fit=crop',
      'https://images.unsplash.com/photo-1581009146145-b5ef050c2e1e?q=80&w=500&auto=format&fit=crop',
      'https://images.unsplash.com/photo-1534438327276-14e5300c3a48?q=80&w=500&auto=format&fit=crop',
      'https://images.unsplash.com/photo-1566241142559-40e1dab266c6?q=80&w=500&auto=format&fit=crop',
      'https://images.unsplash.com/photo-1605296867304-46d5465a13f1?q=80&w=500&auto=format&fit=crop'
    ];

    return Scaffold(
      backgroundColor: kFondo,
      appBar: AppBar(
        backgroundColor: kFondo,
        elevation: 0,
        iconTheme: const IconThemeData(color: kTexto),
        title: Consumer<RoutineProvider>(
          builder: (context, provider, child) => Text(
            provider.currentTitle,
            style: const TextStyle(color: kTexto, fontWeight: FontWeight.w700, fontSize: 16, letterSpacing: 1.2),
          ),
        ),
      ),
      body: Consumer<RoutineProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) return const Center(child: CircularProgressIndicator(color: kAzul));
          if (provider.error.isNotEmpty) return Center(child: Text(provider.error, style: const TextStyle(color: Colors.redAccent)));
          if (provider.routine.isEmpty) return const Center(child: Text('No se encontraron ejercicios', style: TextStyle(color: kOpaco)));

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: provider.routine.length,
            itemBuilder: (context, index) {
              final ex = provider.routine[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: kSuperfic,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: kBorde, width: 0.8),
                ),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        width: 130, 
                        child: Image.network(
                          ex.imageUrl,
                          fit: BoxFit.cover,
                          headers: const {'Referer': 'https://exercisedb.dev/'},
                          errorBuilder: (context, error, stackTrace) => Image.network(
                            fallbackImages[index % fallbackImages.length],
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(ex.name, style: const TextStyle(color: kTexto, fontSize: 16, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  _ChipInfo(icon: Icons.repeat, text: '${ex.sets} Series'),
                                  const SizedBox(width: 8),
                                  _ChipInfo(icon: Icons.fitness_center, text: '${ex.reps} Reps'),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Text(ex.description, style: const TextStyle(color: kOpaco, fontSize: 12, height: 1.4), maxLines: 3, overflow: TextOverflow.ellipsis),
                            ],
                          ),
                        ),
                      )
                    ],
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

class _ChipInfo extends StatelessWidget {
  final IconData icon;
  final String text;
  const _ChipInfo({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: const Color(0xFF4A8FE7).withOpacity(0.15), borderRadius: BorderRadius.circular(6)),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF4A8FE7), size: 14),
          const SizedBox(width: 4),
          Text(text, style: const TextStyle(color: Color(0xFF4A8FE7), fontSize: 12, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}