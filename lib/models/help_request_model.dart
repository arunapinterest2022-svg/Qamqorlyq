import 'package:cloud_firestore/cloud_firestore.dart';

class HelpRequestModel {
  final String id;
  final String ownerId;
  final String ownerName;
  final String category;
  final String description;
  final String address;
  final String status;
  final String acceptedBy;
  final String acceptedByName;
  final DateTime? createdAt;

  const HelpRequestModel({
    required this.id,
    required this.ownerId,
    required this.ownerName,
    required this.category,
    required this.description,
    required this.address,
    required this.status,
    required this.acceptedBy,
    required this.acceptedByName,
    required this.createdAt,
  });

  factory HelpRequestModel.fromDocument(
      DocumentSnapshot<Map<String, dynamic>> document,
      ) {
    final data = document.data() ?? {};

    final timestamp = data['createdAt'];

    return HelpRequestModel(
      id: document.id,
      ownerId: data['ownerId']?.toString() ?? '',
      ownerName: data['ownerName']?.toString() ?? 'Пайдаланушы',
      category: data['category']?.toString() ?? 'Басқа',
      description: data['description']?.toString() ?? '',
      address: data['address']?.toString() ?? '',
      status: data['status']?.toString() ?? 'pending',
      acceptedBy: data['acceptedBy']?.toString() ?? '',
      acceptedByName: data['acceptedByName']?.toString() ?? '',
      createdAt: timestamp is Timestamp
          ? timestamp.toDate()
          : null,
    );
  }
}