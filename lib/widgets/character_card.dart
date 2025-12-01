import 'package:flutter/material.dart';
import '../models/character.dart';
import '../models/favorite.dart';
import '../services/favorites_service.dart';

class CharacterCard extends StatefulWidget {
  final Character character;
  final bool showSaveButton;

  const CharacterCard({
    super.key,
    required this.character,
    this.showSaveButton = true,
  });

  @override
  State<CharacterCard> createState() => _CharacterCardState();
}

class _CharacterCardState extends State<CharacterCard> {
  bool isFav = false;

  @override
  void initState() {
    super.initState();
    _checkFavorite();
  }

  void _checkFavorite() async {
    final exists = await FavoritesService.instance.isFavorite(widget.character.id);
    if (mounted) setState(() => isFav = exists);
  }

  void _toggleFavorite() async {
    if (isFav) {
      await FavoritesService.instance.deleteFavorite(widget.character.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Eliminado de favoritos')),
        );
      }
    } else {
      final fav = Favorite(
        id: widget.character.id,
        name: widget.character.name,
        image: widget.character.image,
        race: widget.character.race,
        originPlanet: widget.character.originPlanet,
        comment: 'Sin comentarios',
      );
      await FavoritesService.instance.addFavorite(fav);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Guardado en favoritos')),
        );
      }
    }
    _checkFavorite();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            child: Image.network(
              widget.character.image,
              height: 250,
              fit: BoxFit.contain, // Changed to contain to see full image
              errorBuilder: (context, error, stackTrace) =>
                  const SizedBox(height: 200, child: Icon(Icons.broken_image, size: 50)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        widget.character.name,
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ),
                    if (widget.showSaveButton)
                      IconButton(
                        icon: Icon(
                          isFav ? Icons.favorite : Icons.favorite_border,
                          color: Colors.red,
                        ),
                        onPressed: _toggleFavorite,
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                _buildInfoRow(Icons.person, 'Raza', widget.character.race),
                _buildInfoRow(Icons.public, 'Planeta', widget.character.originPlanet),
                _buildInfoRow(Icons.transgender, 'Género', widget.character.gender),
                _buildInfoRow(Icons.group, 'Afiliación', widget.character.affiliation),
                const SizedBox(height: 12),
                Text(
                  widget.character.description,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey[600]),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
