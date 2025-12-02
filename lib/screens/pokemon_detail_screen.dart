import 'package:flutter/material.dart';
import '../models/pokemon.dart';
import '../utils/type_utils.dart';

class PokemonDetailScreen extends StatelessWidget {
  final Pokemon pokemon;

  const PokemonDetailScreen({super.key, required this.pokemon});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(pokemon.name.toUpperCase(), style: const TextStyle(fontFamily: 'monospace')),
        
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Container(
          decoration: BoxDecoration(
            color: const Color.fromARGB(255, 202, 173, 91),
            border: Border.all(color: Colors.black, width: 3),
            borderRadius: BorderRadius.circular(4),
          ),
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: pokemon.spriteUrl.isNotEmpty
                    ? Hero(
                        tag: 'pokemon-${pokemon.name}',
                        child: Image.network(
                          pokemon.spriteUrl,
                          width: 200,
                          height: 200,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stack) => const Icon(Icons.broken_image, size: 80),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: pokemon.types
                    .map((t) => Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: typeColor(t),
                            border: Border.all(color: Colors.black, width: 2),
                          ),
                          child: Text(
                            t.toUpperCase(),
                            style: TextStyle(color: readableTextColor(typeColor(t)), fontWeight: FontWeight.w700, fontFamily: 'monospace'),
                          ),
                        ))
                    .toList(),
              ),
              const SizedBox(height: 16),
              Text('Stats', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: pokemon.stats.entries
                    .map((e) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(e.key.toUpperCase(), style: const TextStyle(fontFamily: 'monospace')),
                              Text(e.value.toString(), style: const TextStyle(fontFamily: 'monospace')),
                            ],
                          ),
                        ))
                    .toList(),
              ),
              const SizedBox(height: 16),
              Text('Abilities', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: pokemon.abilities
                    .map((a) => Container(
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          decoration: BoxDecoration(
                            color: const Color.fromARGB(255, 192, 158, 158),
                            border: Border.all(color: Colors.black, width: 2),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(8),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(a.name, style: const TextStyle(fontWeight: FontWeight.bold, fontFamily: 'monospace')),
                                const SizedBox(height: 8),
                                Text(
                                  a.shortEffect.isNotEmpty
                                      ? a.shortEffect
                                      : (a.effect.isNotEmpty ? a.effect : 'No description available.'),
                                  style: const TextStyle(fontFamily: 'monospace'),
                                ),
                              ],
                            ),
                          ),
                        ))
                    .toList(),
              )
            ],
          ),
        ),
      ),
    );
  }
}
