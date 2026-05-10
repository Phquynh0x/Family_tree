import 'package:flutter/material.dart';

import '../models/member.dart';
import '../utils/image_provider_utils.dart';

class MemberCard extends StatelessWidget {
  final Member member;
  final VoidCallback? onTap;

  const MemberCard({
    super.key,
    required this.member,
    this.onTap,
  });

  static const int _avatarSize = 52;
  static const int _cacheSize = 104; // 2x cho pixel ratio

  @override
  Widget build(BuildContext context) {
    final avatarImage = getImageProvider(member.imagePath);

    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              _buildAvatar(avatarImage),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      member.fullName,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade200,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${member.birthYear}'
                            '${member.deathYear != null ? ' - ${member.deathYear}' : ' - Nay'}',
                            style: TextStyle(
                              color: Colors.grey.shade800,
                              fontSize: 11,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          member.relationship.label,
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      member.occupation,
                      style: const TextStyle(
                        color: Color(0xFF2563EB),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.chevron_right,
                color: Colors.grey,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAvatar(ImageProvider? imageProvider) {
    if (imageProvider != null) {
      final resized = ResizeImage.resizeIfNeeded(
        _cacheSize,
        _cacheSize,
        imageProvider,
      );
      return ClipOval(
        child: Image(
          image: resized,
          width: _avatarSize.toDouble(),
          height: _avatarSize.toDouble(),
          fit: BoxFit.cover,
        ),
      );
    }
    return CircleAvatar(
      radius: 26,
      child: Text(
        member.fullName.isNotEmpty
            ? member.fullName[0].toUpperCase()
            : '?',
        style: const TextStyle(fontSize: 22),
      ),
    );
  }
}

