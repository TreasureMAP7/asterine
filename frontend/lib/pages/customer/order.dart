import 'package:flutter/material.dart';
import 'package:frontend/config/dummy.dart';

class CustomerOrderPage extends StatefulWidget {
  const new({super.key});

  @override
  State<CustomerOrderPage> createState() => _CustomerOrderPageState();
}

class _CustomerOrderPageState extends State<CustomerOrderPage> {
  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'preparing':
        return Colors.blue;
      case 'completed':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  void _showOrderActions(Map<String, dynamic> order) {
    showModalBottomSheet(
      context: context,
      constraints: BoxConstraints(minWidth: 600),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Order #${order['id']}",
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "Status: ${order['status'].toUpperCase()}",
                style: TextStyle(
                  color: _getStatusColor(order['status']),
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),

              if (order['status'] == 'pending' ||
                  order['status'] == 'preparing')
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                    ),
                    onPressed: () {
                      Navigator.pop(context);
                      // TODO: Replace with API call: ApiService.delete('/orders/${order['id']}')
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Order cancelled (Dummy Mode)"),
                        ),
                      );
                    },
                    icon: const Icon(Icons.cancel, color: Colors.white),
                    label: const Text(
                      "Cancel Order",
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),

              if (order['status'] == 'completed' && order['rating'] == null)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amber,
                    ),
                    onPressed: () {
                      Navigator.pop(context);
                      // TODO: Replace with API call: ApiService.post('/orders/${order['id']}/rating', {"rating": 5})
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Rating 5 submitted (Dummy Mode)"),
                        ),
                      );
                    },
                    icon: const Icon(Icons.star, color: Colors.white),
                    label: const Text(
                      "Rate Order",
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),

              if (order['status'] == 'completed' && order['rating'] != null)
                const Text(
                  "This order has already been rated.",
                  style: TextStyle(color: Colors.grey),
                ),

              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // TODO: Replace with API call: ApiService.get('/orders?scope=customer')
    final orders = DummyData.orders;

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: orders.length,
      itemBuilder: (context, index) {
        final order = orders[index];
        return Column(
          children: [
            Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: InkWell(
                onTap: () => _showOrderActions(order),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Order #${order['id']}",
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          Chip(
                            label: Text(
                              order['status'].toUpperCase(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                              ),
                            ),
                            backgroundColor: _getStatusColor(order['status']),
                            padding: EdgeInsets.zero,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Total: Rp ${int.parse(order['total'].toString()).toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}",
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Items: ${order['items'].length} product(s)",
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                      if (order['rating'] != null) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(
                              Icons.star,
                              color: Colors.amber,
                              size: 16,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              "Rating: ${order['rating']}/5",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(height: 12),
          ],
        );
      },
    );
  }
}
