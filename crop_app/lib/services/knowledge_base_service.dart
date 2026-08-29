import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cropshield_ai/data/models/remedy.dart';

class KnowledgeBaseService {
  Map<String, dynamic>? _knowledgeBase;

  Future<void> loadKnowledgeBase() async {
    try {
      final jsonString = await rootBundle.loadString('assets/remedies_knowledge_base.json');
      _knowledgeBase = json.decode(jsonString);
    } catch (e) {
      print('Error loading knowledge base: $e');
      rethrow;
    }
  }

  List<Remedy> getRemedies({
    required String cropType,
    required String diseaseName,
  }) {
    if (_knowledgeBase == null) {
      return [];
    }

    final cropData = _knowledgeBase![cropType.toLowerCase()];
    if (cropData == null) return [];

    final diseaseData = cropData[diseaseName];
    if (diseaseData == null) return [];

    final List<Remedy> remedies = [];

    // Add organic remedies first (organic-first prioritization)
    if (diseaseData['organic'] != null) {
      for (final remedy in diseaseData['organic']) {
        remedies.add(Remedy.fromMap(remedy, isOrganic: true));
      }
    }

    // Add chemical remedies
    if (diseaseData['chemical'] != null) {
      for (final remedy in diseaseData['chemical']) {
        remedies.add(Remedy.fromMap(remedy, isOrganic: false));
      }
    }

    return remedies;
  }

  List<String> getPreventionTips({
    required String cropType,
    required String diseaseName,
  }) {
    final remedies = getRemedies(
      cropType: cropType,
      diseaseName: diseaseName,
    );

    final Set<String> allTips = {};
    for (final remedy in remedies) {
      if (remedy.prevention != null) {
        allTips.addAll(remedy.prevention!);
      }
    }

    return allTips.toList();
  }

  bool get isLoaded => _knowledgeBase != null;
}

final knowledgeBaseServiceProvider = Provider<KnowledgeBaseService>((ref) {
  return KnowledgeBaseService();
});

final knowledgeBaseInitProvider = FutureProvider<void>((ref) async {
  final service = ref.watch(knowledgeBaseServiceProvider);
  await service.loadKnowledgeBase();
});
