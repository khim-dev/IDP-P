import 'dart:convert';
import 'package:flutter/material.dart';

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

  factory Order.fromJson(Map<String, dynamic> json) => Order(
        item: json['Item'] as String,
        itemName: json['ItemName'] as String,
        price: (json['Price'] as num).toDouble(),
        currency: json['Currency'] as String,
        quantity: json['Quantity'] as int,
      );

  Map<String, dynamic> toJson() => {
        'Item': item,
        'ItemName': itemName,
        'Price': price,
        'Currency': currency,
        'Quantity': quantity,
      };
}

const String jsonString =
    '[{"Item":"A1000","ItemName":"Iphone 15","Price":1200,"Currency":"USD","Quantity":1},'
    '{"Item":"A1001","ItemName":"Iphone 16","Price":1500,"Currency":"USD","Quantity":1},'
    '{"Item":"A1002","ItemName":"Samsung S24","Price":1100,"Currency":"USD","Quantity":2},'
    '{"Item":"A1003","ItemName":"Macbook Pro","Price":2500,"Currency":"USD","Quantity":1},'
    '{"Item":"A1004","ItemName":"iPad Air","Price":800,"Currency":"USD","Quantity":3}]';

void main() => runApp(const MyOrderApp());

class MyOrderApp extends StatelessWidget {
  const MyOrderApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'My Order',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFE07B39)),
          useMaterial3: true,
        ),
        home: const OrderListPage(),
      );
}

class OrderListPage extends StatefulWidget {
  const OrderListPage({super.key});
  @override
  State<OrderListPage> createState() => _OrderListPageState();
}

class _OrderListPageState extends State<OrderListPage> {
  late List<Order> orders;
  List<Order> filteredOrders = [];
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    final list = jsonDecode(jsonString) as List<dynamic>;
    orders = list.map((e) => Order.fromJson(e as Map<String, dynamic>)).toList();
    filteredOrders = List.from(orders);
  }

  void _search(String q) => setState(() {
        filteredOrders = q.trim().isEmpty
            ? List.from(orders)
            : orders
                .where((o) => o.itemName.toLowerCase().contains(q.toLowerCase()))
                .toList();
      });

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xFFF5F5F5),
        body: Column(children: [
          // Orange top bar
          Container(
            height: 5,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                  colors: [Color(0xFFE07B39), Color(0xFFFFB347)]),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(children: [
                // Title
                const Text('My Order',
                    style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFE07B39))),
                const SizedBox(height: 20),

                // Search bar
                TextField(
                  controller: _searchCtrl,
                  onChanged: _search,
                  decoration: InputDecoration(
                    hintText: 'Search by Item Name...',
                    prefixIcon:
                        const Icon(Icons.search, color: Color(0xFFE07B39)),
                    suffixIcon: _searchCtrl.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchCtrl.clear();
                              _search('');
                            })
                        : null,
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none),
                    focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                            color: Color(0xFFE07B39), width: 1.5)),
                  ),
                ),
                const SizedBox(height: 20),

                // Table
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withOpacity(0.06),
                          blurRadius: 8,
                          offset: const Offset(0, 2))
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Table(
                      columnWidths: const {
                        0: FixedColumnWidth(50),
                        1: FlexColumnWidth(1),
                        2: FlexColumnWidth(2),
                        3: FlexColumnWidth(1),
                        4: FlexColumnWidth(1.2),
                        5: FlexColumnWidth(1),
                      },
                      children: [
                        // Header
                        TableRow(
                          decoration:
                              const BoxDecoration(color: Color(0xFFE07B39)),
                          children: ['Id', 'Item', 'Item Name', 'Quantity', 'Price', 'Currency']
                              .map((h) => Padding(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 14, horizontal: 12),
                                    child: Text(h,
                                        style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 13)),
                                  ))
                              .toList(),
                        ),
                        // Rows
                        ...filteredOrders.asMap().entries.map((entry) {
                          final i = entry.key;
                          final o = entry.value;
                          return TableRow(
                            decoration: BoxDecoration(
                                color: i.isEven
                                    ? Colors.white
                                    : const Color(0xFFFFF8F4)),
                            children: [
                              _cell('${i + 1}', color: Colors.grey.shade500),
                              _cell(o.item),
                              _cell(o.itemName, bold: true),
                              _cell('${o.quantity}'),
                              _cell('\$${o.price.toStringAsFixed(0)}',
                                  color: Colors.green.shade700, bold: true),
                              _cell(o.currency),
                            ],
                          );
                        }),
                        if (filteredOrders.isEmpty)
                          TableRow(children: [
                            TableCell(
                              child: Padding(
                                padding: const EdgeInsets.all(32),
                                child: Center(
                                    child: Text('No orders found',
                                        style: TextStyle(
                                            color: Colors.grey.shade400))),
                              ),
                            ),
                            ...List.generate(
                                5, (_) => const TableCell(child: SizedBox())),
                          ]),
                      ],
                    ),
                  ),
                ),
              ]),
            ),
          ),
          // Footer
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                  colors: [Color(0xFFE07B39), Color(0xFFFFB347)]),
            ),
            padding:
                const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
            child: const Text(
              'Số 8, Tôn Thất Thuyết, Cầu Giấy, Hà Nội',
              style: TextStyle(color: Colors.white, fontSize: 13),
            ),
          ),
        ]),
      );

  Widget _cell(String text, {bool bold = false, Color? color}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        child: Text(text,
            style: TextStyle(
                fontSize: 13,
                fontWeight: bold ? FontWeight.w600 : FontWeight.normal,
                color: color)),
      );
}
