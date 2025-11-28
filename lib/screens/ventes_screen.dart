import 'package:flutter/material.dart';
import '../models/vente.dart';
import '../services/vente_service.dart';

class VentesScreen extends StatefulWidget {
  const VentesScreen({super.key});

  @override
  State<VentesScreen> createState() => _VentesScreenState();
}

class _VentesScreenState extends State<VentesScreen> {
  List<Vente> _ventes = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadVentes();
  }

  Future<void> _loadVentes() async {
    try {
      const token = 'your_token_here'; // TODO: Get from secure storage
      final result = await VenteService.getVentes(token);

      if (result['success']) {
        setState(() {
          _ventes = result['ventes'];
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

  Future<void> _showAddVenteDialog() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => const AddVenteDialog(),
    );

    if (result == true) {
      _loadVentes();
    }
  }

  Future<void> _showEditVenteDialog(Vente vente) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => EditVenteDialog(vente: vente),
    );

    if (result == true) {
      _loadVentes();
    }
  }

  Future<void> _deleteVente(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: const Text('Êtes-vous sûr de vouloir supprimer cette vente ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        const token = 'your_token_here'; // TODO: Get from secure storage
        final result = await VenteService.deleteVente(token, id);

        if (result['success']) {
          _loadVentes();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Vente supprimée avec succès')),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ventes'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _showAddVenteDialog,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadVentes,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _ventes.isEmpty
              ? const Center(child: Text('Aucune vente trouvée'))
              : ListView.builder(
                  itemCount: _ventes.length,
                  itemBuilder: (context, index) {
                    final vente = _ventes[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: ListTile(
                        title: Text(vente.produit),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Quantité: ${vente.quantite} ${vente.unite}'),
                            Text('Prix unitaire: ${vente.prixUnitaire}€'),
                            Text('Total: ${vente.prixTotal}€'),
                            Text('Client: ${vente.client}'),
                            Text('Date: ${vente.dateVente.toString().split(' ')[0]}'),
                          ],
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit),
                              onPressed: () => _showEditVenteDialog(vente),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete),
                              onPressed: () => _deleteVente(vente.id),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}

class AddVenteDialog extends StatefulWidget {
  const AddVenteDialog({super.key});

  @override
  State<AddVenteDialog> createState() => _AddVenteDialogState();
}

class _AddVenteDialogState extends State<AddVenteDialog> {
  final _formKey = GlobalKey<FormState>();
  final _produitController = TextEditingController();
  final _quantiteController = TextEditingController();
  final _uniteController = TextEditingController();
  final _prixUnitaireController = TextEditingController();
  final _clientController = TextEditingController();
  final _dateVenteController = TextEditingController();

  @override
  void dispose() {
    _produitController.dispose();
    _quantiteController.dispose();
    _uniteController.dispose();
    _prixUnitaireController.dispose();
    _clientController.dispose();
    _dateVenteController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );

    if (picked != null) {
      setState(() {
        _dateVenteController.text = picked.toString().split(' ')[0];
      });
    }
  }

  Future<void> _saveVente() async {
    if (_formKey.currentState!.validate()) {
      try {
        const token = 'your_token_here'; // TODO: Get from secure storage
        final quantite = double.parse(_quantiteController.text);
        final prixUnitaire = double.parse(_prixUnitaireController.text);
        final prixTotal = quantite * prixUnitaire;

        final vente = Vente(
          id: 0, // Will be set by backend
          userId: 1, // TODO: Get from current user
          produit: _produitController.text,
          quantite: quantite,
          unite: _uniteController.text,
          prixUnitaire: prixUnitaire,
          prixTotal: prixTotal,
          dateVente: DateTime.parse(_dateVenteController.text),
          client: _clientController.text,
        );

        final result = await VenteService.createVente(token, vente);

        if (result['success']) {
          Navigator.of(context).pop(true);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Vente ajoutée avec succès')),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(result['message'] ?? 'Erreur lors de l\'ajout')),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Ajouter une vente'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _produitController,
                decoration: const InputDecoration(labelText: 'Produit'),
                validator: (value) => value?.isEmpty ?? true ? 'Champ requis' : null,
              ),
              TextFormField(
                controller: _quantiteController,
                decoration: const InputDecoration(labelText: 'Quantité'),
                keyboardType: TextInputType.number,
                validator: (value) => value?.isEmpty ?? true ? 'Champ requis' : null,
              ),
              TextFormField(
                controller: _uniteController,
                decoration: const InputDecoration(labelText: 'Unité'),
                validator: (value) => value?.isEmpty ?? true ? 'Champ requis' : null,
              ),
              TextFormField(
                controller: _prixUnitaireController,
                decoration: const InputDecoration(labelText: 'Prix unitaire (€)'),
                keyboardType: TextInputType.number,
                validator: (value) => value?.isEmpty ?? true ? 'Champ requis' : null,
              ),
              TextFormField(
                controller: _clientController,
                decoration: const InputDecoration(labelText: 'Client'),
                validator: (value) => value?.isEmpty ?? true ? 'Champ requis' : null,
              ),
              TextFormField(
                controller: _dateVenteController,
                decoration: const InputDecoration(labelText: 'Date de vente'),
                readOnly: true,
                onTap: _selectDate,
                validator: (value) => value?.isEmpty ?? true ? 'Champ requis' : null,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Annuler'),
        ),
        TextButton(
          onPressed: _saveVente,
          child: const Text('Ajouter'),
        ),
      ],
    );
  }
}

class EditVenteDialog extends StatefulWidget {
  final Vente vente;

  const EditVenteDialog({super.key, required this.vente});

  @override
  State<EditVenteDialog> createState() => _EditVenteDialogState();
}

class _EditVenteDialogState extends State<EditVenteDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _produitController;
  late final TextEditingController _quantiteController;
  late final TextEditingController _uniteController;
  late final TextEditingController _prixUnitaireController;
  late final TextEditingController _clientController;
  late final TextEditingController _dateVenteController;

  @override
  void initState() {
    super.initState();
    _produitController = TextEditingController(text: widget.vente.produit);
    _quantiteController = TextEditingController(text: widget.vente.quantite.toString());
    _uniteController = TextEditingController(text: widget.vente.unite);
    _prixUnitaireController = TextEditingController(text: widget.vente.prixUnitaire.toString());
    _clientController = TextEditingController(text: widget.vente.client);
    _dateVenteController = TextEditingController(text: widget.vente.dateVente.toString().split(' ')[0]);
  }

  @override
  void dispose() {
    _produitController.dispose();
    _quantiteController.dispose();
    _uniteController.dispose();
    _prixUnitaireController.dispose();
    _clientController.dispose();
    _dateVenteController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: widget.vente.dateVente,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );

    if (picked != null) {
      setState(() {
        _dateVenteController.text = picked.toString().split(' ')[0];
      });
    }
  }

  Future<void> _updateVente() async {
    if (_formKey.currentState!.validate()) {
      try {
        const token = 'your_token_here'; // TODO: Get from secure storage
        final quantite = double.parse(_quantiteController.text);
        final prixUnitaire = double.parse(_prixUnitaireController.text);
        final prixTotal = quantite * prixUnitaire;

        final updatedVente = Vente(
          id: widget.vente.id,
          userId: widget.vente.userId,
          produit: _produitController.text,
          quantite: quantite,
          unite: _uniteController.text,
          prixUnitaire: prixUnitaire,
          prixTotal: prixTotal,
          dateVente: DateTime.parse(_dateVenteController.text),
          client: _clientController.text,
        );

        final result = await VenteService.updateVente(token, widget.vente.id, updatedVente);

        if (result['success']) {
          Navigator.of(context).pop(true);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Vente mise à jour avec succès')),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(result['message'] ?? 'Erreur lors de la mise à jour')),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Modifier la vente'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _produitController,
                decoration: const InputDecoration(labelText: 'Produit'),
                validator: (value) => value?.isEmpty ?? true ? 'Champ requis' : null,
              ),
              TextFormField(
                controller: _quantiteController,
                decoration: const InputDecoration(labelText: 'Quantité'),
                keyboardType: TextInputType.number,
                validator: (value) => value?.isEmpty ?? true ? 'Champ requis' : null,
              ),
              TextFormField(
                controller: _uniteController,
                decoration: const InputDecoration(labelText: 'Unité'),
                validator: (value) => value?.isEmpty ?? true ? 'Champ requis' : null,
              ),
              TextFormField(
                controller: _prixUnitaireController,
                decoration: const InputDecoration(labelText: 'Prix unitaire (€)'),
                keyboardType: TextInputType.number,
                validator: (value) => value?.isEmpty ?? true ? 'Champ requis' : null,
              ),
              TextFormField(
                controller: _clientController,
                decoration: const InputDecoration(labelText: 'Client'),
                validator: (value) => value?.isEmpty ?? true ? 'Champ requis' : null,
              ),
              TextFormField(
                controller: _dateVenteController,
                decoration: const InputDecoration(labelText: 'Date de vente'),
                readOnly: true,
                onTap: _selectDate,
                validator: (value) => value?.isEmpty ?? true ? 'Champ requis' : null,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Annuler'),
        ),
        TextButton(
          onPressed: _updateVente,
          child: const Text('Modifier'),
        ),
      ],
    );
  }
}
