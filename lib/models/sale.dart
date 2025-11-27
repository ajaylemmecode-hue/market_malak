class Sale {
  final String id;
  final String farmerId;
  final String farmerName;
  final List<SaleItem> items;
  final double totalAmount;
  final DateTime date;
  final bool isPaid;

  Sale({
    required this.id,
    required this.farmerId,
    required this.farmerName,
    required this.items,
    required this.totalAmount,
    required this.date,
    this.isPaid = false,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'farmerId': farmerId,
    'farmerName': farmerName,
    'items': items.map((item) => item.toJson()).toList(),
    'totalAmount': totalAmount,
    'date': date.toIso8601String(),
    'isPaid': isPaid,
  };

  factory Sale.fromJson(Map<String, dynamic> json) => Sale(
    id: json['id'],
    farmerId: json['farmerId'],
    farmerName: json['farmerName'],
    items: (json['items'] as List)
        .map((item) => SaleItem.fromJson(item))
        .toList(),
    totalAmount: json['totalAmount']?.toDouble() ?? 0.0,
    date: DateTime.parse(json['date']),
    isPaid: json['isPaid'] ?? false,
  );
}

class SaleItem {
  final String name;
  final double quantity;
  final double rate;
  final double amount;

  SaleItem({
    required this.name,
    required this.quantity,
    required this.rate,
    required this.amount,
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'quantity': quantity,
    'rate': rate,
    'amount': amount,
  };

  factory SaleItem.fromJson(Map<String, dynamic> json) => SaleItem(
    name: json['name'],
    quantity: json['quantity']?.toDouble() ?? 0.0,
    rate: json['rate']?.toDouble() ?? 0.0,
    amount: json['amount']?.toDouble() ?? 0.0,
  );
}
