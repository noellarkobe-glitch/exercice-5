import 'package:flutter/material.dart';

import 'modele/redacteur.dart';
import 'services/databasemanager.dart';

void main() {
  runApp(const MonApplication());
}

class MonApplication extends StatelessWidget {
  const MonApplication({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gestion des Rédacteurs',
      debugShowCheckedModeBanner: false,
      home: const RedacteurInterface(),
    );
  }
}

class RedacteurInterface extends StatefulWidget {
  const RedacteurInterface({super.key});

  @override
  State<RedacteurInterface> createState() => _RedacteurInterfaceState();
}

class _RedacteurInterfaceState extends State<RedacteurInterface> {
  final TextEditingController _nomController = TextEditingController();
  final TextEditingController _prenomController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  final DatabaseManager _databaseManager = DatabaseManager.instance;
  final List<Redacteur> _redacteurs = [];

  int? _editingIndex;

  @override
  void initState() {
    super.initState();
    _loadRedacteurs();
  }

  @override
  void dispose() {
    _nomController.dispose();
    _prenomController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _loadRedacteurs() async {
    final redacteurs = await _databaseManager.getAllRedacteurs();
    setState(() {
      _redacteurs
        ..clear()
        ..addAll(redacteurs);
    });
  }

  Future<void> _submitRedacteur() async {
    final nom = _nomController.text.trim();
    final prenom = _prenomController.text.trim();
    final email = _emailController.text.trim();

    if (nom.isEmpty || prenom.isEmpty || email.isEmpty) {
      return;
    }

    if (_editingIndex == null) {
      final nouveauRedacteur = Redacteur.sansId(
        nom: nom,
        prenom: prenom,
        email: email,
      );

      await _databaseManager.insertRedacteur(nouveauRedacteur);
      await _loadRedacteurs();
    } else {
      final redacteurActuel = _redacteurs[_editingIndex!];
      final redacteurModifie = Redacteur(
        id: redacteurActuel.id,
        nom: nom,
        prenom: prenom,
        email: email,
      );

      await _databaseManager.updateRedacteur(redacteurModifie);
      await _loadRedacteurs();
      _editingIndex = null;
    }

    _nomController.clear();
    _prenomController.clear();
    _emailController.clear();
  }

  Future<void> _startEdit(int index) async {
    final redacteur = _redacteurs[index];

    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        final nomController = TextEditingController(text: redacteur.nom);
        final prenomController = TextEditingController(text: redacteur.prenom);
        final emailController = TextEditingController(text: redacteur.email);

        return AlertDialog(
          title: const Text('Modifier le rédacteur'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nomController,
                decoration: const InputDecoration(labelText: 'Nom'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: prenomController,
                decoration: const InputDecoration(labelText: 'Prénom'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: emailController,
                decoration: const InputDecoration(labelText: 'Email'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () async {
                final nom = nomController.text.trim();
                final prenom = prenomController.text.trim();
                final email = emailController.text.trim();

                if (nom.isEmpty || prenom.isEmpty || email.isEmpty) {
                  return;
                }

                final redacteurModifie = Redacteur(
                  id: redacteur.id,
                  nom: nom,
                  prenom: prenom,
                  email: email,
                );

                await _databaseManager.updateRedacteur(redacteurModifie);
                await _loadRedacteurs();
                if (!context.mounted) return;
                Navigator.pop(context, true);
              },
              child: const Text('Enregistrer'),
            ),
          ],
        );
      },
    );

    if (result == true) {
      await _loadRedacteurs();
    }
  }

  Future<void> _deleteRedacteur(int index) async {
    final redacteur = _redacteurs[index];
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Supprimer le rédacteur ?'),
          content: Text(
            'Voulez-vous vraiment supprimer ${redacteur.prenom} ${redacteur.nom} ?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Non'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Oui'),
            ),
          ],
        );
      },
    );

    if (confirm == true && redacteur.id != null) {
      await _databaseManager.deleteRedacteur(redacteur.id!);
      await _loadRedacteurs();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestion des rédacteurs'),
        centerTitle: true,
        foregroundColor: Colors.white,
        backgroundColor: Colors.pink,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _nomController,
              decoration: const InputDecoration(labelText: 'Nom'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _prenomController,
              decoration: const InputDecoration(labelText: 'Prénom'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: _submitRedacteur,
              icon: Icon(_editingIndex == null ? Icons.add : Icons.save),
              label: Text(_editingIndex == null ? 'Ajouter' : 'Enregistrer'),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                itemCount: _redacteurs.length,
                itemBuilder: (context, index) {
                  final redacteur = _redacteurs[index];
                  return Card(
                    child: ListTile(
                      title: Text('${redacteur.prenom} ${redacteur.nom}'),
                      subtitle: Text(redacteur.email),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit),
                            onPressed: () => _startEdit(index),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete),
                            onPressed: () => _deleteRedacteur(index),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PartieTitre extends StatelessWidget {
  const PartieTitre({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            'MAGAZINE INFOS',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Votre magazine numérique au quotidien',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w400,
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }
}

class PartieTexte extends StatelessWidget {
  const PartieTexte({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: const Text(
        'Magazine Infos est un magazine numérique qui vous propose '
        'des articles variés, des rubriques spécialisées et des actualités '
        'pour rester informé chaque jour.',
        style: TextStyle(fontSize: 15, height: 1.4, color: Colors.black87),
        textAlign: TextAlign.justify,
      ),
    );
  }
}

class PartieIcone extends StatelessWidget {
  const PartieIcone({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Column(
            children: [
              Icon(Icons.phone, color: Colors.pink),
              SizedBox(height: 6),
              Text(
                'TEL',
                style: TextStyle(
                  color: Colors.pink,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          Column(
            children: [
              Icon(Icons.mail, color: Colors.pink),
              SizedBox(height: 6),
              Text(
                'MAIL',
                style: TextStyle(
                  color: Colors.pink,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          Column(
            children: [
              Icon(Icons.share, color: Colors.pink),
              SizedBox(height: 6),
              Text(
                'PARTAGE',
                style: TextStyle(
                  color: Colors.pink,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class PartieRubrique extends StatelessWidget {
  const PartieRubrique({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(
              'assets/images/image1.png',
              width: 140,
              height: 100,
              fit: BoxFit.cover,
            ),
          ),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(
              'assets/images/image2.png',
              width: 140,
              height: 100,
              fit: BoxFit.cover,
            ),
          ),
        ],
      ),
    );
  }
}
