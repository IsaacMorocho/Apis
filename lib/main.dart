import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

void main() {
  runApp(MyApp());
}

// Palette: #ECF4E8, #CBF3BB, #ABE7B2, #93BFC7
const Color kBg = Color(0xFFECF4E8);
const Color kLight = Color(0xFFCBF3BB);
const Color kMid = Color(0xFFABE7B2);
const Color kAccent = Color(0xFF93BFC7);

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'API App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: kAccent,
        scaffoldBackgroundColor: kBg,
        appBarTheme: AppBarTheme(
            backgroundColor: kAccent, foregroundColor: Colors.black),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
              backgroundColor: kMid, foregroundColor: Colors.black),
        ),
      ),
      home: MainNavigation(),
    );
  }
}

// ===================== NAVEGACIÓN CON TABS =====================
class MainNavigation extends StatefulWidget {
  @override
  _MainNavigationState createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    PokemonSearchPage(bg: kBg, light: kLight, mid: kMid, accent: kAccent),
    DogPage(bg: kBg, light: kLight, mid: kMid, accent: kAccent),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: Colors.black,
        unselectedItemColor: Colors.black54,
        backgroundColor: kAccent,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.catching_pokemon),
            label: 'Pokémon',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.pets),
            label: 'Perros',
          ),
        ],
      ),
    );
  }
}

// ===================== PÁGINA DE PERROS (Dog CEO API) =====================
class DogPage extends StatefulWidget {
  final Color bg;
  final Color light;
  final Color mid;
  final Color accent;

  DogPage(
      {required this.bg,
      required this.light,
      required this.mid,
      required this.accent});

  @override
  _DogPageState createState() => _DogPageState();
}

class _DogPageState extends State<DogPage> {
  bool _isLoading = false;
  String? _error;
  String? _dogImageUrl;

  @override
  void initState() {
    super.initState();
    fetchRandomDog();
  }

  Future<void> fetchRandomDog() async {
    setState(() {
      _isLoading = true;
      _error = null;
      _dogImageUrl = null;
    });

    final url = Uri.parse('https://dog.ceo/api/breeds/image/random');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'success' && data['message'] != null) {
          setState(() {
            _dogImageUrl = data['message'];
            _isLoading = false;
          });
        } else {
          setState(() {
            _error = 'No se encontró imagen.';
            _isLoading = false;
          });
        }
      } else {
        setState(() {
          _error = 'Error al obtener datos (status ${response.statusCode}).';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Error de red: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Perros Aleatorios',
            style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            if (_isLoading)
              Expanded(child: Center(child: CircularProgressIndicator())),
            if (_error != null)
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(_error!,
                          style: TextStyle(
                              color: Colors.red, fontWeight: FontWeight.bold)),
                      SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: fetchRandomDog,
                        child: Text('Reintentar'),
                      ),
                    ],
                  ),
                ),
              ),
            if (_dogImageUrl != null && !_isLoading)
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      Card(
                        color: widget.mid,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                        elevation: 4,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.network(
                            _dogImageUrl!,
                            width: double.infinity,
                            height: 320,
                            fit: BoxFit.cover,
                            loadingBuilder: (context, child, progress) {
                              if (progress == null) return child;
                              return Container(
                                width: double.infinity,
                                height: 320,
                                color: widget.light,
                                child:
                                    Center(child: CircularProgressIndicator()),
                              );
                            },
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                width: double.infinity,
                                height: 320,
                                color: widget.light,
                                child: Icon(Icons.image_not_supported,
                                    size: 60, color: widget.accent),
                              );
                            },
                          ),
                        ),
                      ),
                      SizedBox(height: 16),
                      Card(
                        color: widget.light,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Row(
                            children: [
                              Icon(Icons.pets, color: widget.accent, size: 28),
                              SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  '¡Presiona el botón para ver otro perro!',
                                  style: TextStyle(fontSize: 16),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: 24),
                      ElevatedButton.icon(
                        onPressed: _isLoading ? null : fetchRandomDog,
                        icon: Icon(Icons.refresh),
                        label: Text('Ver otro Perro'),
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.symmetric(
                              horizontal: 32, vertical: 14),
                          textStyle: TextStyle(fontSize: 16),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class PokemonSearchPage extends StatefulWidget {
  final Color bg;
  final Color light;
  final Color mid;
  final Color accent;

  PokemonSearchPage(
      {required this.bg,
      required this.light,
      required this.mid,
      required this.accent});

  @override
  _PokemonSearchPageState createState() => _PokemonSearchPageState();
}

class _PokemonSearchPageState extends State<PokemonSearchPage> {
  final TextEditingController _controller = TextEditingController();
  bool _isLoading = false;
  String? _error;
  Map<String, dynamic>? _pokemon;

  Future<void> fetchPokemonByName(String name) async {
    if (name.trim().isEmpty) return;
    setState(() {
      _isLoading = true;
      _error = null;
      _pokemon = null;
    });

    final url = Uri.parse(
        'https://pokeapi.co/api/v2/pokemon/${name.toLowerCase().trim()}');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _pokemon = data;
          _isLoading = false;
        });
      } else if (response.statusCode == 404) {
        setState(() {
          _error = 'Pokémon no encontrado: $name';
          _isLoading = false;
        });
      } else {
        setState(() {
          _error = 'Error al obtener datos (status ${response.statusCode}).';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Error de red: $e';
        _isLoading = false;
      });
    }
  }

  Widget _buildTypes(List types) {
    return Wrap(
      spacing: 8,
      children: types.map<Widget>((t) {
        final typeName = (t['type']['name'] as String).toUpperCase();
        return Chip(
          backgroundColor: widget.light,
          label: Text(typeName, style: TextStyle(fontWeight: FontWeight.bold)),
        );
      }).toList(),
    );
  }

  Widget _buildAbilities(List abilities) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: abilities.map<Widget>((a) {
        return Text('- ${a['ability']['name']}',
            style: TextStyle(fontSize: 14));
      }).toList(),
    );
  }

  Widget _buildStats(List stats) {
    return Column(
      children: stats.map<Widget>((s) {
        final name = s['stat']['name'];
        final value = s['base_stat'] as int;
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4.0),
          child: Row(
            children: [
              SizedBox(width: 100, child: Text(name)),
              Expanded(
                child: LinearProgressIndicator(
                  value: (value / 150).clamp(0.0, 1.0),
                  color: widget.accent,
                  backgroundColor: widget.light,
                ),
              ),
              SizedBox(width: 8),
              Text('$value'),
            ],
          ),
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Buscar Pokémon',
            style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: InputDecoration(
                      hintText: 'Ejemplo: ditto',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.0)),
                    ),
                    onSubmitted: (v) => fetchPokemonByName(v),
                  ),
                ),
                SizedBox(width: 12),
                ElevatedButton(
                  onPressed: _isLoading
                      ? null
                      : () => fetchPokemonByName(_controller.text),
                  child: Text('Buscar'),
                ),
              ],
            ),
            SizedBox(height: 12),
            if (_isLoading) Center(child: CircularProgressIndicator()),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Text(_error!,
                    style: TextStyle(
                        color: Colors.red, fontWeight: FontWeight.bold)),
              ),
            if (_pokemon != null)
              Expanded(
                child: SingleChildScrollView(
                  child: Card(
                    color: widget.mid,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _pokemon!['sprites'] != null &&
                                      _pokemon!['sprites']['other'] != null
                                  ? Image.network(
                                      _pokemon!['sprites']['other']
                                                  ['official-artwork']
                                              ['front_default'] ??
                                          _pokemon!['sprites']['front_default'],
                                      width: 140,
                                      height: 140,
                                    )
                                  : Container(
                                      width: 140,
                                      height: 140,
                                      color: Colors.white),
                              SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${_pokemon!['name'].toString().toUpperCase()}  #${_pokemon!['id']}',
                                      style: TextStyle(
                                          fontSize: 22,
                                          fontWeight: FontWeight.bold),
                                    ),
                                    SizedBox(height: 8),
                                    _buildTypes(_pokemon!['types']),
                                    SizedBox(height: 12),
                                    Text(
                                        'Altura: ${_pokemon!['height']}  •  Peso: ${_pokemon!['weight']}'),
                                  ],
                                ),
                              )
                            ],
                          ),
                          SizedBox(height: 12),
                          Text('Habilidades',
                              style: TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold)),
                          _buildAbilities(_pokemon!['abilities']),
                          SizedBox(height: 12),
                          Text('Estadísticas',
                              style: TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold)),
                          _buildStats(_pokemon!['stats']),
                          SizedBox(height: 12),
                          Text('Movimientos',
                              style: TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold)),
                          Wrap(
                            spacing: 8,
                            children: (_pokemon!['moves'] as List)
                                .take(10)
                                .map<Widget>((m) => Chip(
                                    backgroundColor: widget.light,
                                    label: Text(m['move']['name'])))
                                .toList(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            if (_pokemon == null && !_isLoading && _error == null)
              Expanded(
                child: Center(
                  child: Text(
                      'Busca un Pokémon por nombre, por ejemplo "ditto".',
                      style: TextStyle(fontSize: 16)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
