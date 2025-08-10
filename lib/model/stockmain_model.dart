import 'dart:typed_data';

class StockmainModel {
  String shelterId = '';

  late Uint8List itemImage;
  String itemName = '';
  String currentQuantity = '';
  String neededQuantity = '';
  String price = '';

  String needOrNot() {
    return '1';
  }
}
