import '../../domain/entities/product.dart';

/// Modelo de dados para Product com serialização/deserialização JSON.
/// Estende a entidade de domínio [Product] com capacidades da camada de dados.
class ProductModel extends Product {
  /// Cria um ProductModel com as propriedades informadas.
  const ProductModel({
    required super.id,
    required super.title,
    required super.price,
    required super.image,
    required super.description,
    super.favorite = false,
  });

  /// Cria um [ProductModel] a partir de um mapa JSON.
  /// Lança [FormatException] caso o JSON seja inválido ou ausente campos obrigatórios.
  factory ProductModel.fromJson(Map<String, dynamic> json) {
    // Valida se o JSON não é nulo
    final id = json['id'];
    if (id == null) {
      throw const FormatException('Field "id" is required');
    }
    if (id is! int) {
      throw FormatException('Field "id" must be an integer, got: ${id.runtimeType}');
    }

    // Valida e obtém o campo 'title'
    final title = json['title'];
    if (title == null) {
      throw const FormatException('Field "title" is required');
    }
    if (title is! String) {
      throw FormatException('Field "title" must be a string, got: ${title.runtimeType}');
    }

    // Valida e obtém o campo 'price'
    final price = json['price'];
    if (price == null) {
      throw const FormatException('Field "price" is required');
    }
    if (price is! num) {
      throw FormatException('Field "price" must be a number, got: ${price.runtimeType}');
    }

    // Resolve a imagem do produto. O DummyJSON usa "thumbnail" e uma lista
    // "images"; mantemos compatibilidade com APIs que enviam "image".
    final image = _resolveImage(json);

    // Valida e obtém o campo 'description'
    final description = json['description'] ?? '';
    if (description is! String) {
      throw FormatException('Field "description" must be a string, got: ${description.runtimeType}');
    }

    // Obtém o campo 'favorite' (opcional, padrão false)
    final favorite = json['favorite'] as bool? ?? false;

    return ProductModel(
      id: id,
      title: title,
      price: price.toDouble(),
      image: image,
      description: description,
      favorite: favorite,
    );
  }

  /// Extrai a URL da imagem priorizando "thumbnail", depois "images[0]"
  /// e, por fim, o campo "image" (compatibilidade). Retorna '' se ausente.
  static String _resolveImage(Map<String, dynamic> json) {
    final thumbnail = json['thumbnail'];
    if (thumbnail is String && thumbnail.isNotEmpty) {
      return thumbnail;
    }

    final images = json['images'];
    if (images is List && images.isNotEmpty && images.first is String) {
      return images.first as String;
    }

    final image = json['image'];
    return image is String ? image : '';
  }

  /// Converte este [ProductModel] para um mapa JSON.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'price': price,
      'image': image,
      'description': description,
      'favorite': favorite,
    };
  }

  /// Cria um [ProductModel] a partir de uma entidade de domínio [Product].
  factory ProductModel.fromEntity(Product product) {
    return ProductModel(
      id: product.id,
      title: product.title,
      price: product.price,
      image: product.image,
      description: product.description,
      favorite: product.favorite,
    );
  }

  /// Converte este modelo para uma entidade de domínio [Product].
  Product toEntity() {
    return Product(
      id: id,
      title: title,
      price: price,
      image: image,
      description: description,
      favorite: favorite,
    );
  }
}

