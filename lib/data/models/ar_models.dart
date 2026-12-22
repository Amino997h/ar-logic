import 'package:flutter/material.dart';

enum CreatureType { cat, dog, dinosaur, bird }

enum CreatureBehavior { idle, walking, sitting, sleeping, action }

enum PlacementMode { auto, manual, surprise }

enum SurfaceKind { desk, sofa, floor, branch, cup }

class DetectedSurface {
  final SurfaceKind kind;
  final String label;
  final String labelAr;
  final String geometryType;
  final String nearbyObjects;
  final Offset normalizedCenter;
  final double areaScore;

  const DetectedSurface({
    required this.kind,
    required this.label,
    required this.labelAr,
    required this.geometryType,
    required this.nearbyObjects,
    required this.normalizedCenter,
    required this.areaScore,
  });

  static const List<DetectedSurface> presets = [
    DetectedSurface(
      kind: SurfaceKind.desk,
      label: 'Desk',
      labelAr: 'مكتب',
      geometryType: 'Horizontal Plane',
      nearbyObjects: 'Laptop & Books',
      normalizedCenter: Offset(0.50, 0.58),
      areaScore: 0.92,
    ),
    DetectedSurface(
      kind: SurfaceKind.sofa,
      label: 'Sofa',
      labelAr: 'أريكة',
      geometryType: 'Elevated Horizontal',
      nearbyObjects: 'Cushion & Blanket',
      normalizedCenter: Offset(0.52, 0.62),
      areaScore: 0.85,
    ),
    DetectedSurface(
      kind: SurfaceKind.floor,
      label: 'Floor',
      labelAr: 'أرضية',
      geometryType: 'Large Ground Plane',
      nearbyObjects: 'Chair & Rug',
      normalizedCenter: Offset(0.48, 0.68),
      areaScore: 0.98,
    ),
    DetectedSurface(
      kind: SurfaceKind.branch,
      label: 'Tree Branch',
      labelAr: 'غصن شجرة',
      geometryType: 'Elevated Support',
      nearbyObjects: 'Leaves & Sky',
      normalizedCenter: Offset(0.55, 0.44),
      areaScore: 0.60,
    ),
    DetectedSurface(
      kind: SurfaceKind.cup,
      label: 'Coffee Cup',
      labelAr: 'كوب قهوة',
      geometryType: 'Small Rim Surface',
      nearbyObjects: 'Saucer & Spoon',
      normalizedCenter: Offset(0.50, 0.56),
      areaScore: 0.42,
    ),
  ];
}

class CreatureInfo {
  final CreatureType type;
  final String name;
  final String nameAr;
  final Color color;
  final String actionLabel;
  final String descriptionAr;
  final List<SurfaceKind> preferredSurfaces;

  const CreatureInfo({
    required this.type,
    required this.name,
    required this.nameAr,
    required this.color,
    required this.actionLabel,
    required this.descriptionAr,
    required this.preferredSurfaces,
  });

  static const List<CreatureInfo> all = [
    CreatureInfo(
      type: CreatureType.cat,
      name: 'Cat',
      nameAr: 'قطة',
      color: Color(0xFFFFB74D),
      actionLabel: 'Jump',
      descriptionAr: 'تمشي على المكتب وتجلس بجانب الكتب وتراقب حولها.',
      preferredSurfaces: [SurfaceKind.desk, SurfaceKind.cup],
    ),
    CreatureInfo(
      type: CreatureType.dog,
      name: 'Dog',
      nameAr: 'كلب',
      color: Color(0xFFA1887F),
      actionLabel: 'Play',
      descriptionAr: 'يرتاح على الأريكة ويتفاعل مع حركة المستخدم.',
      preferredSurfaces: [SurfaceKind.sofa, SurfaceKind.floor],
    ),
    CreatureInfo(
      type: CreatureType.dinosaur,
      name: 'Dinosaur',
      nameAr: 'ديناصور',
      color: Color(0xFF4ADE80),
      actionLabel: 'Roar',
      descriptionAr: 'يتجول على الأرضية ويتفادى الأثاث المحيط.',
      preferredSurfaces: [SurfaceKind.floor, SurfaceKind.desk],
    ),
    CreatureInfo(
      type: CreatureType.bird,
      name: 'Bird',
      nameAr: 'طائر',
      color: Color(0xFF38BDF8),
      actionLabel: 'Fly',
      descriptionAr: 'يهبط على الأغصان ويوازن نفسه ثم يحلّق.',
      preferredSurfaces: [SurfaceKind.branch, SurfaceKind.cup],
    ),
  ];

  static CreatureInfo byType(CreatureType type) {
    return all.firstWhere((c) => c.type == type);
  }
}

class AiDecision {
  final DetectedSurface surface;
  final CreatureType creature;
  final CreatureBehavior initialBehavior;
  final String reasoningAr;

  const AiDecision({
    required this.surface,
    required this.creature,
    required this.initialBehavior,
    required this.reasoningAr,
  });
}

class AiDecisionEngine {
  static AiDecision decideForSurface(DetectedSurface surface) {
    switch (surface.kind) {
      case SurfaceKind.desk:
        return AiDecision(
          surface: surface,
          creature: CreatureType.cat,
          initialBehavior: CreatureBehavior.walking,
          reasoningAr:
              'تم اكتشاف سطح مكتب أفقي بمساحة مناسبة. أنسب كائن هو القطة للتجول والجلوس قرب الكتب.',
        );
      case SurfaceKind.sofa:
        return AiDecision(
          surface: surface,
          creature: CreatureType.dog,
          initialBehavior: CreatureBehavior.sitting,
          reasoningAr:
              'تم اكتشاف أريكة مريحة. تم اختيار الكلب للجلوس والنوم على سطحها.',
        );
      case SurfaceKind.floor:
        return AiDecision(
          surface: surface,
          creature: CreatureType.dinosaur,
          initialBehavior: CreatureBehavior.walking,
          reasoningAr:
              'مساحة أرضية واسعة متاحة. تم اختيار الديناصور الصغير للاستكشاف وتفادي العوائق.',
        );
      case SurfaceKind.branch:
        return AiDecision(
          surface: surface,
          creature: CreatureType.bird,
          initialBehavior: CreatureBehavior.idle,
          reasoningAr:
              'تم رصد غصن مرتفع مناسب للهبوط. أنسب كائن هو الطائر للموازنة والتحليق.',
        );
      case SurfaceKind.cup:
        return AiDecision(
          surface: surface,
          creature: CreatureType.cat,
          initialBehavior: CreatureBehavior.sitting,
          reasoningAr:
              'سطح صغير قرب كوب قهوة. تم ضبط القطة بوضعية الجلوس الفضولي بجانبه.',
        );
    }
  }
}
