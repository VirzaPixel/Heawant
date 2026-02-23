

class AnimalModel {
  final int id;
  final String name;
  final String type;
  final int age;
  final String color;
  final String body;
  final double weight;
  final double height;
  final double price;
  final int stock;
  final String? imageUrl;
  final DateTime createdAt;
  final DateTime updatedAt;

  AnimalModel({
    required this.id,
    required this.name,
    required this.type,
    required this.age,
    required this.color,
    required this.body,
    required this.weight,
    required this.height,
    required this.price,
    required this.stock,
    this.imageUrl,
    required this.createdAt,
    required this.updatedAt,
  });

  factory AnimalModel.fromJson(Map<String, dynamic> json) {
    final dynamic idValue = json['ID'] ?? json['id'];
    final int id = (idValue is int) ? idValue : (idValue is String) ? int.tryParse(idValue) ?? 0 : 0;
    
    // FIX: Handle imageUrl dengan benar
    String? imageUrl;
    final dynamic imageUrlRaw = json['imageUrl'] ?? json['image_url'];
    
    if (imageUrlRaw != null) {
      if (imageUrlRaw is String) {
        imageUrl = imageUrlRaw;
      } else {
        imageUrl = imageUrlRaw.toString();
      }
    }
    
    print('📸 Animal ${json['name']}: imageUrl = "$imageUrl"');
    
    return AnimalModel(
      id: id,
      name: (json['name'] ?? '') as String,
      type: (json['type'] ?? '') as String,
      age: (json['age'] ?? 0) as int,
      color: (json['color'] ?? '') as String,
      body: (json['body'] ?? '') as String,
      weight: ((json['weight'] ?? 0) as num).toDouble(),
      height: ((json['height'] ?? 0) as num).toDouble(),
      price: ((json['price'] ?? 0) as num).toDouble(),
      stock: (json['stock'] ?? 0) as int,
      imageUrl: imageUrl, // <-- sudah nullable
      createdAt: _parseDateTime(json['CreatedAt'] ?? json['createdAt']),
      updatedAt: _parseDateTime(json['UpdatedAt'] ?? json['updatedAt']),
    );
  }

  // Helper method untuk parse DateTime dengan aman
  static DateTime _parseDateTime(dynamic dateTimeStr) {
    try {
      if (dateTimeStr == null) return DateTime.now();
      return DateTime.parse(dateTimeStr.toString());
    } catch (e) {
      print('⚠️ Error parsing DateTime: $dateTimeStr');
      return DateTime.now();
    }
  }

  String get formattedPrice {
    return 'Rp ${price.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    )}';
  }

  String get typeEmoji {
    switch (type.toLowerCase()) {
      case 'kambing': return '🐐';
      case 'sapi': return '🐄';
      case 'domba': return '🐑';
      default: return '🐾';
    }
  }
  
  // Tambahkan toJson() untuk konsistensi
  Map<String, dynamic> toJson() {
    return {
      'ID': id,
      'name': name,
      'type': type,
      'age': age,
      'color': color,
      'body': body,
      'weight': weight,
      'height': height,
      'price': price,
      'stock': stock,
      'imageUrl': imageUrl,
      'CreatedAt': createdAt.toIso8601String(),
      'UpdatedAt': updatedAt.toIso8601String(),
    };
  }
}