import 'package:flutter/material.dart';
import '../models/recolte.dart';
import '../services/recolte_service.dart';

class RecoltesScreen extends StatefulWidget {
  const RecoltesScreen({super.key});

  @override
  State<RecoltesScreen> createState() => _RecoltesScreenState();
}

class _RecoltesScreenState extends State<RecoltesScreen> {
  List<Recolte> _recoltes = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadRecoltes();
  }

  Future<void> _loadRecoltes() async {
    try {
      const token = 'your_token_here'; // TODO: Get from secure storage
      final result = await RecolteService.getRecoltes(token);

      if (result['success']) {
        setState(() {
          _recoltes = result['recoltes'];
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result['message'] ?? 'Erreur lors du chargement')),
        );
      }
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Récoltes'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddRecolteDialog(),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _recoltes.isEmpty
              ? const Center(child: Text('Aucune récolte trouvée'))
              : ListView.builder(
                  itemCount: _recoltes.length,
                  itemBuilder: (context, index) {
                    final recolte = _recoltes[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: ListTile(
                        title: Text('${recolte.nom} - ${recolte.quantite} kg'),
                        subtitle: Text('${recolte.dateRecolte} - ${recolte.qualite}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit),
                              onPressed: () => _showEditRecolteDialog(recolte),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete),
                              onPressed: () => _showDeleteConfirmation(recolte),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }

  void _showAddRecolteDialog() {
    final formKey = GlobalKey<FormState>();
    final nomController = TextEditingController();
    final quantiteController = TextEditingController();
    final uniteController = TextEditingController();
    final qualiteController = TextEditingController();
    final dateRecolteController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ajouter une récolte'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nomController,
                  decoration: const InputDecoration(labelText: 'Nom de la récolte'),
                  validator: (value) => value?.isEmpty ?? true ? 'Requis' : null,
                ),
                TextFormField(
                  controller: quantiteController,
                  decoration: const InputDecoration(labelText: 'Quantité'),
                  keyboardType: TextInputType.number,
                  validator: (value) => value?.isEmpty ?? true ? 'Requis' : null,
                ),
                TextFormField(
                  controller: uniteController,
                  decoration: const InputDecoration(labelText: 'Unité'),
                  validator: (value) => value?.isEmpty ?? true ? 'Requis' : null,
                ),
                TextFormField(
                  controller: qualiteController,
                  decoration: const InputDecoration(labelText: 'Qualité'),
                  validator: (value) => value?.isEmpty ?? true ? 'Requis' : null,
                ),
                TextFormField(
                  controller: dateRecolteController,
                  decoration: const InputDecoration(labelText: 'Date de récolte (YYYY-MM-DD)'),
                  validator: (value) => value?.isEmpty ?? true ? 'Requis' : null,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (formKey.currentState?.validate() ?? false) {
                try {
                  const token = 'your_token_here'; // TODO: Get from secure storage
                  final recolte = Recolte(
                    id: 0, // Will be set by backend
                    userId: 1, // TODO: Get from current user
                    nom: nomController.text,
                    quantite: double.parse(quantiteController.text),
                    unite: uniteController.text,
                    dateRecolte: DateTime.parse(dateRecolteController.text),
                    qualite: qualiteController.text,
                  );
                  final result = await RecolteService.createRecolte(token, recolte);

                  if (result['success']) {
                    Navigator.pop(context);
                    _loadRecoltes();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Récolte ajoutée')),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(result['message'] ?? 'Erreur')),
                    );
                  }
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Erreur: $e')),
                  );
                }
              }
            },
            child: const Text('Ajouter'),
          ),
        ],
      ),
    );
  }

  void _showEditRecolteDialog(Recolte recolte) {
    final formKey = GlobalKey<FormState>();
    final nomController = TextEditingController(text: recolte.nom);
    final quantiteController = TextEditingController(text: recolte.quantite.toString());
    final uniteController = TextEditingController(text: recolte.unite);
    final qualiteController = TextEditingController(text: recolte.qualite);
    final dateRecolteController = TextEditingController(text: recolte.dateRecolte.toString().split(' ')[0]);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Modifier la récolte'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nomController,
                  decoration: const InputDecoration(labelText: 'Nom de la récolte'),
                  validator: (value) => value?.isEmpty ?? true ? 'Requis' : null,
                ),
                TextFormField(
                  controller: quantiteController,
                  decoration: const InputDecoration(labelText: 'Quantité'),
                  keyboardType: TextInputType.number,
                  validator: (value) => value?.isEmpty ?? true ? 'Requis' : null,
                ),
                TextFormField(
                  controller: uniteController,
                  decoration: const InputDecoration(labelText: 'Unité'),
                  validator: (value) => value?.isEmpty ?? true ? 'Requis' : null,
                ),
                TextFormField(
                  controller: qualiteController,
                  decoration: const InputDecoration(labelText: 'Qualité'),
                  validator: (value) => value?.isEmpty ?? true ? 'Requis' : null,
                ),
                TextFormField(
                  controller: dateRecolteController,
                  decoration: const InputDecoration(labelText: 'Date de récolte (YYYY-MM-DD)'),
                  validator: (value) => value?.isEmpty ?? true ? 'Requis' : null,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (formKey.currentState?.validate() ?? false) {
                try {
                  const token = 'your_token_here'; // TODO: Get from secure storage
                  final updatedRecolte = Recolte(
                    id: recolte.id,
                    userId: recolte.userId,
                    nom: nomController.text,
                    quantite: double.parse(quantiteController.text),
                    unite: uniteController.text,
                    dateRecolte: DateTime.parse(dateRecolteController.text),
                    qualite: qualiteController.text,
                  );
                  final result = await RecolteService.updateRecolte(token, recolte.id!, updatedRecolte);

                  if (result['success']) {
                    Navigator.pop(context);
                    _loadRecoltes();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Récolte modifiée')),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(result['message'] ?? 'Erreur')),
                    );
                  }
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Erreur: $e')),
                  );
                }
              }
            },
            child: const Text('Modifier'),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(Recolte recolte) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: Text('Voulez-vous vraiment supprimer cette récolte ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _deleteRecolte(recolte.id!);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteRecolte(int id) async {
    try {
      const token = 'your_token_here'; // TODO: Get from secure storage
      final result = await RecolteService.deleteRecolte(token, id);

      if (result['success']) {
        setState(() {
          _recoltes.removeWhere((recolte) => recolte.id == id);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Récolte supprimée')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result['message'] ?? 'Erreur lors de la suppression')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e')),
      );
    }
  }
}
