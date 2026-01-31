class Sale {
  final int saleId;
  final DateTime saleDate;
  final String customerName;
  final double totalAmount;
  final String invoiceType;
  final String username;
  final String status;
  final double paidAmount;
  final double remainingAmount;
  final List<SaleDetail> details;

  Sale({
    required this.saleId,
    required this.saleDate,
    required this.customerName,
    required this.totalAmount,
    required this.invoiceType,
    required this.username,
    required this.status,
    required this.paidAmount,
    required this.remainingAmount,
    this.details = const [],
  });

  factory Sale.fromJson(Map<String, dynamic> json) {
    return Sale(
      saleId: json['saleID'] ?? json['SaleID'] ?? 0,
      saleDate: DateTime.tryParse(
        json['saleDate']?.toString() ?? json['SaleDate']?.toString() ?? ''
      ) ?? DateTime.now(),
      customerName: json['customerName']?.toString() ?? json['CustomerName']?.toString() ?? '',
      totalAmount: (json['totalAmount'] ?? json['TotalAmount'] ?? 0).toDouble(),
      invoiceType: json['invoiceType']?.toString() ?? json['InvoiceType']?.toString() ?? '',
      username: json['username']?.toString() ?? json['Username']?.toString() ?? '',
      status: json['status']?.toString() ?? json['Status']?.toString() ?? '',
      paidAmount: (json['paidAmount'] ?? json['PaidAmount'] ?? 0).toDouble(),
      remainingAmount: (json['remainingAmount'] ?? json['RemainingAmount'] ?? 0).toDouble(),
      details: (json['details'] as List?)
          ?.map((e) => SaleDetail.fromJson(e))
          .toList() ?? [],
    );
  }
}

class SaleDetail {
  final String barcode;
  final String productName;
  final double price;
  final int quantity;
  final double total;

  SaleDetail({
    required this.barcode,
    required this.productName,
    required this.price,
    required this.quantity,
    required this.total,
  });

  factory SaleDetail.fromJson(Map<String, dynamic> json) {
    return SaleDetail(
      barcode: json['barcode']?.toString() ?? json['Barcode']?.toString() ?? '',
      productName: json['productName']?.toString() ?? json['ProductName']?.toString() ?? '',
      price: (json['price'] ?? json['Price'] ?? 0).toDouble(),
      quantity: json['quantity'] ?? json['Quantity'] ?? 0,
      total: (json['total'] ?? json['Total'] ?? 0).toDouble(),
    );
  }
}