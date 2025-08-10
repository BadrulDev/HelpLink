import '../model/stockmain_model.dart';
import 'database.dart';
import 'loginstate.dart';
import 'dart:typed_data';

class StockmainController {
  final StockmainModel model;

  StockmainController(this.model);

  Future<void> setShelterId(String shelterId) async {
    model.shelterId = shelterId;
  }

  Future<void> setShelterItemImage(Uint8List imageData) async {
    model.itemImage = imageData;
  }

  Future<void> setItemDetail(String itemName,
      String neededQty, String price) async {
    model.itemName = itemName;
    model.neededQuantity = neededQty;
    model.price = price;
  }

  Future<List<Map<String, dynamic>>> getShelterItemFromAWS(LoginState loginState) async {
    try {
      List<Map<String, dynamic>> shelterItemAll = await Database().getShelterItemFromAWS(loginState.loggedShelterid);
      return shelterItemAll;
    } catch (e) {
      throw Exception(e);
    }
  }

  Future<void> insertShelterItem(Uint8List bytes, LoginState loginState) async {
    try {
      await Database().insertShelterItem(model.itemName, bytes, model.price,
          model.needOrNot(), loginState.loggedShelterid, model.neededQuantity);
    } catch (e) {
      throw Exception(e);
    }
  }

  Future<void> updateIsFlagged(String itemId, String option) async {
    try {
      await Database().updateIsFlagged(itemId,option);
    } catch (e) {
      throw Exception(e);
    }
  }

  Future<void> updateItem(String itemId, String itemName, int neededQty, double price) async {
    try {
      await Database().updateItem(itemId,itemName,neededQty,price);
    } catch (e) {
      throw Exception(e);
    }
  }

  Future<void> updateItemUsage(String itemId,int qtyUsed) async {
    try {
      await Database().updateItemUsage(itemId,qtyUsed);
    } catch (e) {
      throw Exception(e);
    }
  }

  Future<void> deleteItem(String itemId) async {
    try {
      await Database().deleteItem(itemId);
    } catch (e) {
      throw Exception(e);
    }
  }
}
