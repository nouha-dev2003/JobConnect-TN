
import 'package:flutter/material.dart';
import '../models/job.dart';

const Color navy = Color(0xFF173B67);
const Color orange = Color(0xFFF28C28);

class JobCard extends StatelessWidget {
  final Job job;
  final bool isFavorite;
  final VoidCallback onFavorite;
  final VoidCallback onTap;

  const JobCard({
    super.key,
    required this.job,
    required this.isFavorite,
    required this.onFavorite,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      // Double tap : ajouter aux favoris
      onDoubleTap: onFavorite,

      // Long press : afficher un message
     onLongPress: () {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        'Offre sélectionnée : ${job.title}',
      ),
      duration: const Duration(seconds: 2),
    ),
  );
},

      // Swipe horizontal : afficher un message
     onHorizontalDragEnd: (details) {
  final velocity = details.primaryVelocity ?? 0;

  final message = velocity < 0
      ? 'Balayage vers la gauche détecté !'
      : 'Balayage vers la droite détecté !';

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      duration: const Duration(seconds: 2),
    ),
  );
},

      child: Card(
        color: Colors.white,
        elevation: 2,
        margin: const EdgeInsets.only(bottom: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: Colors.grey.shade200),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          // Simple tap : ouvrir les détails
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Company and favorite
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFE8D2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.business,
                        color: navy,
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        job.company,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: onFavorite,
                      tooltip: 'Ajouter aux favoris',
                      icon: Icon(
                        isFavorite
                            ? Icons.favorite
                            : Icons.favorite_border,
                        color: isFavorite ? Colors.red : Colors.grey,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                // Job title
                Text(
                  job.title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: navy,
                  ),
                ),

                const SizedBox(height: 10),

                // Location and domain
                Wrap(
                  spacing: 14,
                  runSpacing: 8,
                  children: [
                    _InfoItem(
                      icon: Icons.location_on_outlined,
                      text: job.city,
                    ),
                    _InfoItem(
                      icon: Icons.category_outlined,
                      text: job.domain,
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Contract type and salary
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _Tag(
                      icon: Icons.work_outline,
                      text: job.type,
                    ),
                    _Tag(
                      icon: Icons.payments_outlined,
                      text: job.salary,
                      highlighted: true,
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                // Description
                Text(
                  job.description,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.5,
                    color: Colors.black54,
                  ),
                ),

                const SizedBox(height: 14),

                const Divider(height: 1),

                const SizedBox(height: 10),

                // Details action
                const Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      'Voir les détails',
                      style: TextStyle(
                        color: navy,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    SizedBox(width: 5),
                    Icon(
                      Icons.arrow_forward,
                      size: 16,
                      color: navy,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoItem extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoItem({
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: Colors.grey.shade600),
        const SizedBox(width: 5),
        Text(
          text,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.black54,
          ),
        ),
      ],
    );
  }
}

class _Tag extends StatelessWidget {
  final IconData icon;
  final String text;
  final bool highlighted;

  const _Tag({
    required this.icon,
    required this.text,
    this.highlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: highlighted
            ? const Color(0xFFFFE8D2)
            : const Color(0xFFF1F4F8),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 15,
            color: highlighted ? orange : navy,
          ),
          const SizedBox(width: 5),
          Text(
            text,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: highlighted ? navy : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}
