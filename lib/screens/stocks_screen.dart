import 'package:flutter/material.dart';
import '../models/stock.dart';
import '../services/stock_service.dart';

class StocksScreen extends StatefulWidget {
  const StocksScreen({super.key});

  @override
  State<StocksScreen> createState() => _StocksScreenState();
}

class _StocksScreenState extends State<StocksScreen> {
  List<Stock> _stocks = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStocks();
  }

  Future<void> _loadStocks() async {
    try {
      const token = 'your_token_here'; // TODO: Get from secure storage
      final result = await StockService.getStocks(token);

      if (result['success']) {
        setState(() {
          _stocks = result['stocks'];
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
        title: const Text('Stocks'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddStockDialog(),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _stocks.isEmpty
              ? const Center(child: Text('Aucun stock trouvé'))
              : ListView.builder(
                  itemCount: _stocks.length,
                  itemBuilder: (context, index) {
                    final stock = _stocks[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: ListTile(
                        title: Text('${stock.produit} - ${stock.quantite} ${stock.unite}'),
                        subtitle: Text('Statut: ${stock.statut} - ${stock.dateSortie?.toString().split(' ')[0] ?? 'N/A'}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit),
                              onPressed: () => _showEditStockDialog(stock),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete),
                              onPressed: () => _showDeleteConfirmation(stock),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }

  void _showAddStockDialog() {
    final formKey = GlobalKey<FormState>();
    final nomProduitController = TextEditingController();
    final quantiteController = TextEditingController();
    final uniteController = TextEditingController();
    final statutController = TextEditingController();
    final dateEntreeController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ajouter un stock'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nomProduitController,
                  decoration: const InputDecoration(labelText: 'Nom du produit'),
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
                  controller: statutController,
                  decoration: const InputDecoration(labelText: 'Statut'),
                  validator: (value) => value?.isEmpty ?? true ? 'Requis' : null,
                ),
                TextFormField(
                  controller: dateEntreeController,
                  decoration: const InputDecoration(labelText: 'Date d\'entrée (YYYY-MM-DD)'),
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
                  final stock = Stock(
                    id: 0, // Will be set by backend
                    userId: 1, // TODO: Get from current user
                    produit: nomProduitController.text,
                    quantite: double.parse(quantiteController.text),
                    unite: uniteController.text,
                    dateEntree: DateTime.parse(dateEntreeController.text),
                    statut: statutController.text,
                  );
                  final result = await StockService.createStock(token, stock);

                  if (result['success']) {
                    Navigator.pop(context);
                    _loadStocks();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Stock ajouté')),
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

  void _showEditStockDialog(Stock stock) {
    final formKey = GlobalKey<FormState>();
    final nomProduitController = TextEditingController(text: stock.produit);
    final quantiteController = TextEditingController(text: stock.quantite.toString());
    final uniteController = TextEditingController(text: stock.unite);
    final prixUnitaireController = TextEditingController(text: stock.unite.toString());
    final dateEntreeController = TextEditingController(
      text: stock.dateEntree?.toString().split(' ')[0] ?? ''
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Modifier le stock'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nomProduitController,
                  decoration: const InputDecoration(labelText: 'Nom du produit'),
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
                  controller: prixUnitaireController,
                  decoration: const InputDecoration(labelText: 'Prix unitaire (€)'),
                  keyboardType: TextInputType.number,
                  validator: (value) => value?.isEmpty ?? true ? 'Requis' : null,
                ),
                TextFormField(
                  controller: dateEntreeController,
                  decoration: const InputDecoration(labelText: 'Date d\'entrée (YYYY-MM-DD)'),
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
                  final updatedStock = Stock(
                    id: stock.id,
                    userId: stock.userId,
                    produit: nomProduitController.text,
                    quantite: double.parse(quantiteController.text),
                    unite: uniteController.text,
                    dateEntree: dateEntreeController.text.isNotEmpty ? DateTime.parse(dateEntreeController.text) : stock.dateEntree,
                    statut: stock.statut,
                  );
                  final result = await StockService.updateStock(token, stock.id, updatedStock);

                  if (result['success']) {
                    Navigator.pop(context);
                    _loadStocks();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Stock modifié')),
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

  void _showDeleteConfirmation(Stock stock) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: Text('Voulez-vous vraiment supprimer "${stock.produit}" ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _deleteStock(stock.id);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteStock(int id) async {
    try {
      const token = 'your_token_here'; // TODO: Get from secure storage
      final result = await StockService.deleteStock(token, id);

      if (result['success']) {
        setState(() {
          _stocks.removeWhere((stock) => stock.id == id);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Stock supprimé')),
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
