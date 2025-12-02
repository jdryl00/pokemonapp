import 'package:flutter/material.dart';
import '../models/pokemon.dart';
import '../services/pokemon_service.dart';
import '../utils/type_utils.dart';
import '../utils/dark_mode.dart';
import 'pokemon_detail_screen.dart';

enum SortOption { defaultSort, randomized, aToZ, zToA }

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
  SortOption _sortOption = SortOption.defaultSort;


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
      _applySorting();
    });
  }

  void _applySorting() {
    switch (_sortOption) {
      case SortOption.defaultSort:
        _filteredPokemons.sort((a, b) => _pokemonNames.indexOf(a.name.toLowerCase()).compareTo(_pokemonNames.indexOf(b.name.toLowerCase())));
        break;
      case SortOption.randomized:
        _filteredPokemons.shuffle();
        break;
      case SortOption.aToZ:
        _filteredPokemons.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
        break;
      case SortOption.zToA:
        _filteredPokemons.sort((a, b) => b.name.toLowerCase().compareTo(a.name.toLowerCase()));
        break;
    }
  }

  void _setSortOption(SortOption option) {
    setState(() {
      _sortOption = option;
      _applySorting();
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
        _applySorting();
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
        title: const Text('Pokémon App Wiki'),
        actions: [
          // Sort dropdown
          PopupMenuButton<SortOption>(
            onSelected: _setSortOption,
            itemBuilder: (BuildContext context) => <PopupMenuEntry<SortOption>>[
              const PopupMenuItem<SortOption>(
                value: SortOption.defaultSort,
                child: Text('Default'),
              ),
              const PopupMenuItem<SortOption>(
                value: SortOption.randomized,
                child: Text('Randomized'),
              ),
              const PopupMenuItem<SortOption>(
                value: SortOption.aToZ,
                child: Text('A-Z'),
              ),
              const PopupMenuItem<SortOption>(
                value: SortOption.zToA,
                child: Text('Z-A'),
              ),
            ],
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8),
              child: Center(
                child: Icon(Icons.sort),
              ),
            ),
          ),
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
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;
    final isDesktop = screenWidth > 1200;
    
    // Determine grid layout based on screen size
    int crossAxisCount;
    if (isDesktop) {
      crossAxisCount = 4;
    } else if (isTablet) {
      crossAxisCount = 2;
    } else {
      crossAxisCount = 1;
    }

    final widget = crossAxisCount == 1
        ? _buildListViewList()
        : GridView.builder(
            padding: const EdgeInsets.all(8),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              childAspectRatio: isDesktop ? 1.2 : 1.0,
            ),
            itemCount: _filteredPokemons.length,
            itemBuilder: (context, index) {
              final p = _filteredPokemons[index];
              return _buildPokemonCard(p);
            },
          );

    return RefreshIndicator(onRefresh: () => _loadPokemons(), child: widget);
  }

  Widget _buildListViewList() {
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

    return listView;
  }

  Widget _buildPokemonCard(Pokemon p) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth > 1200;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => PokemonDetailScreen(pokemon: p)),
        );
      },
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: EdgeInsets.all(isDesktop ? 12 : 8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (p.spriteUrl.isNotEmpty)
                Hero(
                  tag: 'pokemon-${p.name}',
                  child: Image.network(
                    p.spriteUrl,
                    width: isDesktop ? 100 : 80,
                    height: isDesktop ? 100 : 80,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stack) => const Icon(Icons.broken_image),
                  ),
                ),
              const SizedBox(height: 8),
              Text(
                p.name.toUpperCase(),
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: isDesktop ? 14 : 12,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 6),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 4,
                runSpacing: 4,
                children: p.types
                    .map((t) => Chip(
                          backgroundColor: typeColor(t),
                          padding: EdgeInsets.zero,
                          label: Text(
                            t.toUpperCase(),
                            style: TextStyle(
                              color: readableTextColor(typeColor(t)),
                              fontWeight: FontWeight.w600,
                              fontSize: isDesktop ? 10 : 9,
                            ),
                          ),
                        ))
                    .toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

