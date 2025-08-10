import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:developer';
import 'package:flutter_paypal_payment/flutter_paypal_payment.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../../controller/loginstate.dart';
import '../../controller/shelterpage_controller.dart';
import '../../model/shelterpage_model.dart';

class DonatePage extends StatefulWidget {
  final String shelterName;
  final String distance;
  final List<Map<String, dynamic>> list;
  final String shelterid;

  const DonatePage(
      {super.key,
        required this.shelterName,
        required this.distance,
        required this.list,
        required this.shelterid});

  @override
  DonatePageState createState() => DonatePageState();
}

class DonatePageState extends State<DonatePage> {
  final ShelterpageController controller =
  ShelterpageController(ShelterpageModel());
  double subtotal = 0.0;

  @override
  void initState() {
    super.initState();
  }

  double getSubtotal() {
    return subtotal;
  }

  String truncateText(String text, int maxLength) {
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength - 3)}...';
  }

  @override
  Widget build(BuildContext context) {
    final loginState = Provider.of<LoginState>(context);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_outlined),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: const Text('Donation',
            style: TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Inter')),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Donate to Shelters',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Inter'),
            ),
            const SizedBox(height: 8),
            const Text(
                'Your contributions can make a difference. Donate items needed by these shelters to support those affected.',
                style: TextStyle(color: Colors.grey, fontFamily: 'Inter',fontSize: 12)),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.location_on,
                        color: Color.fromRGBO(26, 35, 126, 1)),
                    const SizedBox(width: 8),
                    Text(truncateText(widget.shelterName, 35)),
                  ],
                ),
                Text(widget.distance),
              ],
            ),
            //const SizedBox(height: 10),
            SizedBox(
              height: 420,
              child: ListView.builder(
                itemCount: widget.list.length,
                itemBuilder: (context, index) {
                  Map<String, dynamic> item = widget.list[index];
                  return _buildItemRow(item);
                },
              ),
            ),
            const SizedBox(height: 5),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Subtotal',
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Inter'
                  ),
                ),
                Text(
                  'RM ${getSubtotal().toStringAsFixed(2)}',
                  style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.bold,fontFamily: 'Inter'),
                ),
              ],
            ),
            const SizedBox(height: 5),
            ElevatedButton.icon(
              onPressed: () async {
                try {
                  if (subtotal > 0) {
                    await dotenv.load(fileName: ".env");
                    List<Map<String, dynamic>> items = [];
                    for (var item in widget.list) {
                      if (item['quantity'] != '0') {
                        items.add({
                          "name": item['item_name'],
                          "quantity": double.parse(item['quantity'].toString()),
                          "price": item['item_price'],
                          "currency": "MYR"
                        });
                      }
                    }
                    Navigator.of(context).push(MaterialPageRoute(
                      builder: (BuildContext context) => PaypalCheckoutView(
                        sandboxMode: true,
                        clientId: dotenv.env['clientId']!,
                        secretKey: dotenv.env['secretKey']!,
                        transactions: [
                          {
                            "amount": {
                              "total": '$subtotal',
                              "currency": "MYR",
                              "details": {
                                "subtotal": '$subtotal',
                                "shipping": '0',
                                "shipping_discount": 0
                              }
                            },
                            "description": "Donation for ${widget.shelterName}",
                            "item_list": {"items": items}
                          }
                        ],
                        note: "Contact us for any questions on your order.",
                        onSuccess: (Map params) async {
                          try {
                            int donationId =
                            await controller.insertDonationIntoAWS(
                                widget.shelterid, loginState.loggedUserid);
                            String donationIdStr = donationId.toString();
                            for (var item in widget.list) {
                              if (item['quantity'] != '0') {
                                await controller.insertDonationDetailsIntoAWS(
                                    donationIdStr,
                                    item['itemid'],
                                    int.parse(item['quantity']));
                              }
                            }
                            Navigator.pop(context);
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content:
                                    Text('Thank you for your support',style: TextStyle(fontFamily: 'Inter'))));
                          } catch (e) {
                            ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(e.toString())));
                          }
                        },
                        onError: (error) {
                          log("onError: $error");
                          Navigator.pop(context);
                        },
                        onCancel: () {
                          log('cancelled:');
                          Navigator.pop(context);
                        },
                      ),
                    ));
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content: Text(
                            "Please Choose at least one item before checking out",style: TextStyle(fontFamily: 'Inter'))));
                  }
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text("Failed to Make Transaction",style: TextStyle(fontFamily: 'Inter'))));
                }
              },
              label: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Pay with',style: TextStyle(fontFamily: 'Inter')),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 60,
                    height: 28,
                    child: Image.asset('assets/Paypal.png',
                        fit: BoxFit.cover), // Example PayPal logo
                  ),
                ],
              ),
              style: ElevatedButton.styleFrom(
                foregroundColor: Colors.black,
                backgroundColor: const Color.fromARGB(255, 255, 196, 58),
                minimumSize: const Size(double.infinity, 50),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildItemRow(Map<String, dynamic> item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.5),
            spreadRadius: 2,
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              image: DecorationImage(
                image: MemoryImage(item['item_image']),
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['item_name'],
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                const Text('Need: '),
                const SizedBox(height: 4),
                Text(
                  'RM ${item['item_price']}0',
                  style: const TextStyle(
                      color: Color.fromRGBO(26, 35, 126, 1),
                      fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          Column(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_drop_up_outlined),
                color: const Color.fromARGB(255, 39, 194, 70),
                iconSize: 50, // Adjust the size as needed
                onPressed: () {
                  setState(() {
                    ///itemQuantities[item] = itemQuantities[item]! + 1;
                    if (item['quantity'] != null &&
                        item['item_price'] != null) {
                      try {
                        double price = double.parse(item['item_price']);
                        int quantity = int.parse(item['quantity']);
                        quantity += 1;
                        item['quantity'] = quantity.toString();
                        subtotal += price;
                      } catch (e) {
                        print('Error parsing item data: $e');
                      }
                    }
                  });
                },
              ),
              Text(
                //'${itemQuantities[item]} item${itemQuantities[item]! > 1 ? 's' : ''}',
                item['quantity'],
              ),
              IconButton(
                icon: const Icon(Icons.arrow_drop_down_outlined),
                color: const Color.fromARGB(255, 194, 39, 39),
                iconSize: 50, // Adjust the size as needed
                onPressed: () {
                  setState(() {
                    // if (itemQuantities[item]! > 0) {
                    //   itemQuantities[item] = itemQuantities[item]! - 1;
                    // }
                    if (item['quantity'] != null &&
                        item['item_price'] != null) {
                      try {
                        double price = double.parse(item['item_price']);
                        int quantity = int.parse(item['quantity']);
                        if (quantity > 0) {
                          quantity -= 1;
                        } else {
                          throw ('Cannot below under 0');
                        }
                        item['quantity'] = quantity.toString();
                        subtotal -= price;
                      } catch (e) {
                        print('Error parsing item data: $e');
                      }
                    }
                  });
                },
              ),
            ],
          )
        ],
      ),
    );
  }

  void paypalPayment() {}
}