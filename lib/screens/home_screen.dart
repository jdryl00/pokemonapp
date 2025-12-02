import 'package:flutter/material.dart';
import '../models/pokemon.dart';
import '../services/pokemon_service.dart';
import '../utils/type_utils.dart';
import '../utils/dark_mode.dart';
import 'pokemon_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<String> _pokemonNames = [
    'pikachu',
    'charmander',
    'bulbasaur',
    'ivysaur',
    'venusaur',
    'squirtle',
    'wartortle',
    'blastoise',
    'chikorita',
    'bayleef',
    'meganium',
    'cyndaquil',
    'quilava',
    'typhlosion',
    'totodile',
    'croconaw',
    'feraligatr',
    'treecko',
    'grovyle',
    'sceptile',
    'torchic',
    'combusken',
    'blaziken',
    'mudkip',
    'marshtomp',
    'swampert',
    'raichu',
    'charmeleon',
  ];

  final PokemonService _service = PokemonService();

  final TextEditingController _searchController = TextEditingController();
  List<Pokemon> _allPokemons = [];
  List<Pokemon> _filteredPokemons = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadPokemons();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    final q = _searchController.text.trim().toLowerCase();
    setState(() {
      if (q.isEmpty) {
        _filteredPokemons = List.from(_allPokemons);
      } else {
        _filteredPokemons = _allPokemons.where((p) {
          final nameMatch = p.name.toLowerCase().contains(q);
          final typeMatch = p.types.any((t) => t.toLowerCase().contains(q));
          return nameMatch || typeMatch;
        }).toList();
      }
    });
  }

  Future<void> _loadPokemons() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final futures = _pokemonNames.map((n) => _service.fetchPokemon(n)).toList();
      final list = await Future.wait(futures);
      setState(() {
        _allPokemons = list;
        _filteredPokemons = List.from(_allPokemons);
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pokémon'),
        actions: [
          // Dark mode toggle
          ValueListenableBuilder(
            valueListenable: DarkModeController.instance.mode,
            builder: (context, ThemeMode mode, _) {
              final isDark = mode == ThemeMode.dark;
              return IconButton(
                tooltip: isDark ? 'Switch to light' : 'Switch to dark',
                icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
                onPressed: () => DarkModeController.instance.toggle(),
              );
            },
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search by name or type (e.g. "fire")',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white24,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
              ),
            ),
          ),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Error: $_error'),
                      const SizedBox(height: 12),
                      ElevatedButton(onPressed: _loadPokemons, child: const Text('Retry')),
                    ],
                  ),
                )
              : _buildListView(),
    );
  }

  Widget _buildListView() {
    final listView = ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: _filteredPokemons.length,
      itemBuilder: (context, index) {
        final p = _filteredPokemons[index];
        return Card(
          margin: const EdgeInsets.symmetric(vertical: 6),
          child: ListTile(
            leading: p.spriteUrl.isNotEmpty
                ? Hero(
                    tag: 'pokemon-${p.name}',
                    child: Image.network(
                      p.spriteUrl,
                      width: 56,
                      height: 56,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stack) => const Icon(Icons.broken_image),
                    ),
                  )
                : const SizedBox(width: 56, height: 56),
            title: Text(p.name.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Wrap(
              spacing: 8,
              children: p.types
                  .map((t) => Chip(
                        backgroundColor: typeColor(t),
                        label: Text(
                          t.toUpperCase(),
                          style: TextStyle(color: readableTextColor(typeColor(t)), fontWeight: FontWeight.w600),
                        ),
                      ))
                  .toList(),
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => PokemonDetailScreen(pokemon: p)),
              );
            },
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          ),
        );
      },
    );

    return RefreshIndicator(onRefresh: () => _loadPokemons(), child: listView);
  }
}

