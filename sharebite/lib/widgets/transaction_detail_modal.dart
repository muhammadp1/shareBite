import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class TransactionDetailModal extends StatefulWidget {
  final Map<String, dynamic> data;
  final String docId;
  final String type; // "Request" or "Donation"
  final bool fromHistoryTab; // true

  const TransactionDetailModal({
    Key? key,
    required this.data,
    required this.docId,
    required this.type,
    this.fromHistoryTab = false,
  }) : super(key: key);

  @override
  State<TransactionDetailModal> createState() => _TransactionDetailModalState();
}

class _TransactionDetailModalState extends State<TransactionDetailModal> {
  Map<String, dynamic>? transactionData;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.fromHistoryTab) {
      transactionData = widget.data; // Pre-fill for history case
    } else if (widget.data['flag_1'] == 1) {
      fetchTransactionDetails();
    }
  }

  Future<void> fetchTransactionDetails() async {
    try {
      // if (!widget.fromHistoryTab) {
      //   fetchTransactionDetails();
      // }

      String idField = widget.type == "Donation" ? "donation_id" : "request_id";

      QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection('transactions')
          .where(idField, isEqualTo: widget.docId)
          .get();

      if (snapshot.docs.isNotEmpty) {
        final data = snapshot.docs.first.data() as Map<String, dynamic>;
        setState(() {
          transactionData = data;
        });
      }
    } catch (e) {
      print("Error fetching transaction details: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final displayData = widget.fromHistoryTab ? widget.data : transactionData;

    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        padding: const EdgeInsets.all(20),
        width: MediaQuery.of(context).size.width * 0.9,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "${widget.type} Details",
                style:
                    const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const Divider(thickness: 2),
              const SizedBox(height: 10),
              _buildDetailRow("Food Name", widget.data['foodName']),
              _buildDetailRow("Food Type", widget.data['foodType']),
              _buildDetailRow(
                  "Quantity", "${widget.data['quantity']} servings"),
              _buildDetailRow("Food Date", widget.data['foodDate']),
              _buildDetailRow("Food Time", widget.data['foodTime']),
              _buildDetailRow("Location", widget.data['location']),
              _buildDetailRow(
                  "Contact Person", widget.data['contactPersonName']),
              _buildDetailRow(
                  "Contact Number", widget.data['contactPersonNumber']),
              _buildDetailRow("Pickup Method", widget.data['pickupMethod']),
              _buildDetailRow("Donation Type", widget.data['donationType']),
              _buildDetailRow("Status",
                  widget.data['flag_1'] == 1 ? "Completed" : "Pending"),
              if (isLoading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 10),
                  child: CircularProgressIndicator(),
                ),
              if (transactionData != null) ...[
                const Divider(),
                const SizedBox(height: 10),
                const Text(
                  "Transaction Info",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
                const SizedBox(height: 10),
                _buildDetailRow(
                    "Transaction ID", transactionData!['transaction_id']),
                _buildDetailRow("Delivered At",
                    transactionData!['timestamp'].toDate().toString()),
                _buildDetailRow("Sender",
                    "${transactionData!['senderName']} (${transactionData!['senderNumber']})"),
                _buildDetailRow("Receiver",
                    "${transactionData!['contactPersonName']} (${transactionData!['contactNumber']})"),
              ],
              const SizedBox(height: 20),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepOrange,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: () => Navigator.pop(context),
                child:
                    const Text("Close", style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("$label: ", style: const TextStyle(fontWeight: FontWeight.bold)),
          Expanded(child: Text(value?.toString() ?? 'N/A')),
        ],
      ),
    );
  }
}
