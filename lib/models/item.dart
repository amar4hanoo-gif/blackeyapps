class Item {
  final int itemId;
  final String barcode;
  final String itemName;
  final int quantity;
  final double purchasePrice;
  final double sellingPrice;
  final String? categoryName;

  Item({
    required this.itemId,
    required this.barcode,
    required this.itemName,
    required this.quantity,
    required this.purchasePrice,
    required this.sellingPrice,
    this.categoryName,
  });

  factory Item.fromJson(Map<String, dynamic> json) {
    return Item(
      itemId: json['itemID'] ?? json['ItemID'] ?? 0,
      barcode: json['barcode']?.toString() ?? json['Barcode']?.toString() ?? '',
      itemName: json['itemName']?.toString() ?? json['ItemName']?.toString() ?? '',
      quantity: json['quantity'] ?? json['Quantity'] ?? 0,
      purchasePrice: (json['purchasePrice'] ?? json['PurchasePrice'] ?? 0).toDouble(),
      sellingPrice: (json['sellingPrice'] ?? json['SellingPrice'] ?? 0).toDouble(),
      categoryName: json['categoryName']?.toString() ?? json['CategoryName']?.toString(),
    );
  }

  double get profit => sellingPrice - purchasePrice;
}

class Category {
  final int categoryId;
  final String categoryName;
  final int itemsCount;

  Category({
    required this.categoryId,
    required this.categoryName,
    required this.itemsCount,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      categoryId: json['categoryID'] ?? json['CategoryID'] ?? 0,
      categoryName: json['categoryName']?.toString() ?? json['CategoryName']?.toString() ?? '',
      itemsCount: json['itemsCount'] ?? json['ItemsCount'] ?? 0,
    );
  }
}

class LowStockItem {
  final int itemId;
  final String barcode;
  final String itemName;
  final int quantity;

  LowStockItem({
    required this.itemId,
    required this.barcode,
    required this.itemName,
    required this.quantity,
  });

  factory LowStockItem.fromJson(Map<String, dynamic> json) {
    return LowStockItem(
      itemId: json['itemID'] ?? json['ItemID'] ?? 0,
      barcode: json['barcode']?.toString() ?? json['Barcode']?.toString() ?? '',
      itemName: json['itemName']?.toString() ?? json['ItemName']?.toString() ?? '',
      quantity: json['quantity'] ?? json['Quantity'] ?? 0,
    );
  }
}