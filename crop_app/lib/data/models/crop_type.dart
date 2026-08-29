class CropType {
  final String id;
  final String name;
  final String icon;
  final List<String> commonDiseases;

  const CropType({
    required this.id,
    required this.name,
    required this.icon,
    required this.commonDiseases,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'icon': icon,
      'commonDiseases': commonDiseases,
    };
  }

  factory CropType.fromMap(Map<String, dynamic> map) {
    return CropType(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      icon: map['icon'] ?? '',
      commonDiseases: List<String>.from(map['commonDiseases'] ?? []),
    );
  }
}

class CropTypes {
  CropTypes._();

  static const List<CropType> supportedCrops = [
    CropType(
      id: 'rice',
      name: 'Rice',
      icon: '🌾',
      commonDiseases: [
        'Bacterial Blight',
        'Blast',
        'Brown Spot',
        'Sheath Blight',
        'Tungro Virus',
      ],
    ),
    CropType(
      id: 'wheat',
      name: 'Wheat',
      icon: '🌿',
      commonDiseases: [
        'Rust',
        'Powdery Mildew',
        'Karnal Bunt',
        'Septoria Leaf Blotch',
        'Fusarium Head Blight',
      ],
    ),
    CropType(
      id: 'cotton',
      name: 'Cotton',
      icon: '☁️',
      commonDiseases: [
        'Boll Rot',
        'Fusarium Wilt',
        'Bacterial Blight',
        'Alternaria Leaf Spot',
        'Verticillium Wilt',
      ],
    ),
    CropType(
      id: 'tomato',
      name: 'Tomato',
      icon: '🍅',
      commonDiseases: [
        'Late Blight',
        'Early Blight',
        'Bacterial Spot',
        'Fusarium Wilt',
        'Septoria Leaf Spot',
      ],
    ),
    CropType(
      id: 'potato',
      name: 'Potato',
      icon: '🥔',
      commonDiseases: [
        'Late Blight',
        'Early Blight',
        'Black Scurf',
        'Common Scab',
        'Verticillium Wilt',
      ],
    ),
    CropType(
      id: 'chilli',
      name: 'Chilli',
      icon: '🌶️',
      commonDiseases: [
        'Anthracnose',
        'Bacterial Leaf Spot',
        'Cercospora Leaf Spot',
        'Fusarium Wilt',
        'Mosaic Virus',
      ],
    ),
    CropType(
      id: 'sugarcane',
      name: 'Sugarcane',
      icon: '🎋',
      commonDiseases: [
        'Red Rot',
        'Smut',
        'Yellow Rust',
        'Leaf Scorch',
        'Smosaic Virus',
      ],
    ),
    CropType(
      id: 'maize',
      name: 'Maize',
      icon: '🌽',
      commonDiseases: [
        'Downy Mildew',
        'Leaf Blight',
        'Gray Leaf Spot',
        'Common Rust',
        'Head Smut',
      ],
    ),
    CropType(
      id: 'orange',
      name: 'Orange',
      icon: '🍊',
      commonDiseases: [
        'Canker',
        'Black Spot',
        'Greening',
        'Alternaria',
      ],
    ),
    CropType(
      id: 'pomegranate',
      name: 'Pomegranate',
      icon: '🍎',
      commonDiseases: [
        'Bacterial Blight',
        'Anthracnose',
        'Cercospora Fruit Spot',
        'Alternaria Fruit Spot',
      ],
    ),
  ];
}
