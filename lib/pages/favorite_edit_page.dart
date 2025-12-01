import 'package:flutter/material.dart';
import '../models/favorite.dart';
import '../services/favorites_service.dart';

class FavoriteEditPage extends StatefulWidget {
  final Favorite favorite;

  const FavoriteEditPage({super.key, required this.favorite});

  @override
  State<FavoriteEditPage> createState() => _FavoriteEditPageState();
}

class _FavoriteEditPageState extends State<FavoriteEditPage> {
  late TextEditingController _commentController;

  @override
  void initState() {
    super.initState();
    _commentController = TextEditingController(text: widget.favorite.comment);
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  void _save() async {
    final updatedFav = Favorite(
      id: widget.favorite.id,
      name: widget.favorite.name,
      image: widget.favorite.image,
      race: widget.favorite.race,
      originPlanet: widget.favorite.originPlanet,
      comment: _commentController.text,
    );

    await FavoritesService.instance.updateFavorite(updatedFav);
    
    if (mounted) {
      Navigator.of(context).pop(true); // Retorna true para indicar cambio
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Editar: ${widget.favorite.name}')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            CircleAvatar(
              radius: 50,
              backgroundImage: NetworkImage(widget.favorite.image),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _commentController,
              decoration: const InputDecoration(
                labelText: 'Comentario / Nota',
                border: OutlineInputBorder(),
                helperText: 'Escribe algo sobre este personaje',
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.save),
                label: const Text('Guardar Cambios'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
