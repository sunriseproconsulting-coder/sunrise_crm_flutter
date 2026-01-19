import 'package:flutter/material.dart';

import '../../domain/entities/cold_calling.dart';

class SocietyCard extends StatelessWidget {
  final Society society;
  final VoidCallback? onTap;
  final VoidCallback? onViewOwners;
  final VoidCallback? onImport;

  const SocietyCard({
    super.key,
    required this.society,
    this.onTap,
    this.onViewOwners,
    this.onImport,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                    child: Icon(
                      Icons.apartment,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          society.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (society.area != null || society.city != null)
                          Text(
                            [society.area, society.city]
                                .where((e) => e != null)
                                .join(', '),
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey[600],
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (!society.isActive)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.grey.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        'INACTIVE',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                ],
              ),
              if (society.address != null) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(Icons.location_on, size: 14, color: Colors.grey[600]),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        society.address!,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  _buildInfoChip(
                    'Total Flats',
                    '${society.totalFlats ?? 0}',
                    Icons.home_work,
                    Colors.blue,
                  ),
                  const SizedBox(width: 8),
                  _buildInfoChip(
                    'Occupied',
                    '${society.occupiedFlats ?? 0}',
                    Icons.people,
                    Colors.green,
                  ),
                  const SizedBox(width: 8),
                  _buildInfoChip(
                    'Vacant',
                    '${society.vacantFlats}',
                    Icons.home_outlined,
                    Colors.orange,
                  ),
                ],
              ),
              if (society.builderName != null || society.yearBuilt != null) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    if (society.builderName != null) ...[
                      Icon(Icons.business, size: 14, color: Colors.grey[600]),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          society.builderName!,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ),
                    ],
                    if (society.yearBuilt != null) ...[
                      Icon(Icons.calendar_today, size: 14, color: Colors.grey[600]),
                      const SizedBox(width: 4),
                      Text(
                        'Built ${society.yearBuilt}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ],
                ),
              ],
              if (onViewOwners != null || onImport != null) ...[
                const Divider(height: 24),
                Row(
                  children: [
                    if (onViewOwners != null)
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: onViewOwners,
                          icon: const Icon(Icons.people, size: 18),
                          label: const Text('View Owners'),
                        ),
                      ),
                    if (onViewOwners != null && onImport != null)
                      const SizedBox(width: 12),
                    if (onImport != null)
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: onImport,
                          icon: const Icon(Icons.download, size: 18),
                          label: const Text('Import'),
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoChip(String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(height: 2),
            Text(
              value,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FlatOwnerCard extends StatelessWidget {
  final FlatOwner owner;
  final VoidCallback? onTap;
  final VoidCallback? onCall;

  const FlatOwnerCard({
    super.key,
    required this.owner,
    this.onTap,
    this.onCall,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: owner.isListed
              ? Colors.green.withOpacity(0.1)
              : Theme.of(context).primaryColor.withOpacity(0.1),
          child: Text(
            owner.initials,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: owner.isListed
                  ? Colors.green
                  : Theme.of(context).primaryColor,
            ),
          ),
        ),
        title: Text(
          owner.ownerName,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Flat ${owner.flatNumber}'),
            Row(
              children: [
                Icon(Icons.phone, size: 12, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text(
                  owner.phone,
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (owner.isListed)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text(
                  'LISTED',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
              ),
            if (onCall != null)
              IconButton(
                icon: const Icon(Icons.phone),
                onPressed: onCall,
              ),
          ],
        ),
      ),
    );
  }
}
