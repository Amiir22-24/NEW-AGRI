import 'package:flutter/material.dart';
import '../models/culture.dart';
import '../services/culture_service.dart';

class CulturesScreen extends StatefulWidget {
  const CulturesScreen({super.key});

  @override
  State<CulturesScreen> createState() => _CulturesScreenState();
}

class _CulturesScreenState extends State<CulturesScreen> {
  List<Culture> _cultures = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCultures();
  }

  Future<void> _loadCultures() async {
    try {
      const token = 'your_token_here'; // TODO: Get from secure storage
      final result = await CultureService.getCultures(token);

      if (result['success']) {
        setState(() {
          _cultures = result['cultures'];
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

  Future<void> _showAddCultureDialog() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => const AddCultureDialog(),
    );

    if (result == true) {
      _loadCultures();
    }
  }

  Future<void> _showEditCultureDialog(Culture culture) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => EditCultureDialog(culture: culture),
    );

    if (result == true) {
      _loadCultures();
    }
  }

  Future<void> _deleteCulture(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: const Text('Êtes-vous sûr de vouloir supprimer cette culture ?'),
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
        final result = await CultureService.deleteCulture(token, id);

        if (result['success']) {
          _loadCultures();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Culture supprimée avec succès')),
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
        title: const Text('Cultures'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _showAddCultureDialog,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadCultures,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _cultures.isEmpty
              ? const Center(child: Text('Aucune culture trouvée'))
              : ListView.builder(
                  itemCount: _cultures.length,
                  itemBuilder: (context, index) {
                    final culture = _cultures[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: ListTile(
                        title: Text(culture.nom),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Type: ${culture.type}'),
                            Text('Surface: ${culture.surface} hectares'),
                            Text('État: ${culture.etat}'),
                            Text('Date de plantation: ${culture.datePlantation.toString().split(' ')[0]}'),
                          ],
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit),
                              onPressed: () => _showEditCultureDialog(culture),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete),
                              onPressed: () => _deleteCulture(culture.id),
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

class AddCultureDialog extends StatefulWidget {
  const AddCultureDialog({super.key});

  @override
  State<AddCultureDialog> createState() => _AddCultureDialogState();
}

class _AddCultureDialogState extends State<AddCultureDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nomController = TextEditingController();
  final _typeController = TextEditingController();
  final _surfaceController = TextEditingController();
  final _etatController = TextEditingController();
  final _datePlantationController = TextEditingController();

  @override
  void dispose() {
    _nomController.dispose();
    _typeController.dispose();
    _surfaceController.dispose();
    _etatController.dispose();
    _datePlantationController.dispose();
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
        _datePlantationController.text = picked.toString().split(' ')[0];
      });
    }
  }

  Future<void> _saveCulture() async {
    if (_formKey.currentState!.validate()) {
      try {
        const token = 'your_token_here'; // TODO: Get from secure storage

        final culture = Culture(
          id: 0, // Will be set by backend
          userId: 1, // TODO: Get from current user
          nom: _nomController.text,
          type: _typeController.text,
          surface: double.parse(_surfaceController.text),
          datePlantation: DateTime.parse(_datePlantationController.text),
          etat: _etatController.text,
        );

        final result = await CultureService.createCulture(token, culture);

        if (result['success']) {
          Navigator.of(context).pop(true);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Culture ajoutée avec succès')),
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
      title: const Text('Ajouter une culture'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nomController,
                decoration: const InputDecoration(labelText: 'Nom de la culture'),
                validator: (value) => value?.isEmpty ?? true ? 'Champ requis' : null,
              ),
              TextFormField(
                controller: _typeController,
                decoration: const InputDecoration(labelText: 'Type de culture'),
                validator: (value) => value?.isEmpty ?? true ? 'Champ requis' : null,
              ),
              TextFormField(
                controller: _surfaceController,
                decoration: const InputDecoration(labelText: 'Surface (hectares)'),
                keyboardType: TextInputType.number,
                validator: (value) => value?.isEmpty ?? true ? 'Champ requis' : null,
              ),
              TextFormField(
                controller: _etatController,
                decoration: const InputDecoration(labelText: 'État'),
                validator: (value) => value?.isEmpty ?? true ? 'Champ requis' : null,
              ),
              TextFormField(
                controller: _datePlantationController,
                decoration: const InputDecoration(labelText: 'Date de plantation'),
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
          onPressed: _saveCulture,
          child: const Text('Ajouter'),
        ),
      ],
    );
  }
}

class EditCultureDialog extends StatefulWidget {
  final Culture culture;

  const EditCultureDialog({super.key, required this.culture});

  @override
  State<EditCultureDialog> createState() => _EditCultureDialogState();
}

class _EditCultureDialogState extends State<EditCultureDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nomController;
  late final TextEditingController _typeController;
  late final TextEditingController _surfaceController;
  late final TextEditingController _etatController;
  late final TextEditingController _datePlantationController;

  @override
  void initState() {
    super.initState();
    _nomController = TextEditingController(text: widget.culture.nom);
    _typeController = TextEditingController(text: widget.culture.type);
    _surfaceController = TextEditingController(text: widget.culture.surface.toString());
    _etatController = TextEditingController(text: widget.culture.etat);
    _datePlantationController = TextEditingController(text: widget.culture.datePlantation.toString().split(' ')[0]);
  }

  @override
  void dispose() {
    _nomController.dispose();
    _typeController.dispose();
    _surfaceController.dispose();
    _etatController.dispose();
    _datePlantationController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: widget.culture.datePlantation,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );

    if (picked != null) {
      setState(() {
        _datePlantationController.text = picked.toString().split(' ')[0];
      });
    }
  }

  Future<void> _updateCulture() async {
    if (_formKey.currentState!.validate()) {
      try {
        const token = 'your_token_here'; // TODO: Get from secure storage

        final updatedCulture = Culture(
          id: widget.culture.id,
          userId: widget.culture.userId,
          nom: _nomController.text,
          type: _typeController.text,
          surface: double.parse(_surfaceController.text),
          datePlantation: DateTime.parse(_datePlantationController.text),
          etat: _etatController.text,
        );

        final result = await CultureService.updateCulture(token, widget.culture.id, updatedCulture);

        if (result['success']) {
          Navigator.of(context).pop(true);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Culture mise à jour avec succès')),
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
      title: const Text('Modifier la culture'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nomController,
                decoration: const InputDecoration(labelText: 'Nom de la culture'),
                validator: (value) => value?.isEmpty ?? true ? 'Champ requis' : null,
              ),
              TextFormField(
                controller: _typeController,
                decoration: const InputDecoration(labelText: 'Type de culture'),
                validator: (value) => value?.isEmpty ?? true ? 'Champ requis' : null,
              ),
              TextFormField(
                controller: _surfaceController,
                decoration: const InputDecoration(labelText: 'Surface (hectares)'),
                keyboardType: TextInputType.number,
                validator: (value) => value?.isEmpty ?? true ? 'Champ requis' : null,
              ),
              TextFormField(
                controller: _etatController,
                decoration: const InputDecoration(labelText: 'État'),
                validator: (value) => value?.isEmpty ?? true ? 'Champ requis' : null,
              ),
              TextFormField(
                controller: _datePlantationController,
                decoration: const InputDecoration(labelText: 'Date de plantation'),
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
          onPressed: _updateCulture,
          child: const Text('Modifier'),
        ),
      ],
    );
  }
}
