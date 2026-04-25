// lib/models/order.dart
// ============================================
// Class Order - Maps to JSON order structure
// ============================================

class Order {
  final String item;
  final String itemName;
  final double price;
  final String currency;
  final int quantity;

  Order({
    required this.item,
    required this.itemName,
    required this.price,
    required this.currency,
    required this.quantity,
  });

  /// Create an Order from a JSON map
  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      item:      json['Item']     as String,
      itemName:  json['ItemName'] as String,
      price:     (json['Price']   as num).toDouble(),
      currency:  json['Currency'] as String,
      quantity:  json['Quantity'] as int,
    );
  }

  /// Convert Order to a JSON map
  Map<String, dynamic> toJson() {
    return {
      'Item':     item,
      'ItemName': itemName,
      'Price':    price,
      'Currency': currency,
      'Quantity': quantity,
    };
  }

  @override
  String toString() {
    return 'Order(item: $item, itemName: $itemName, price: $price, '
           'currency: $currency, quantity: $quantity)';
  }
}
