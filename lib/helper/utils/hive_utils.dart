import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter/material.dart';

class HiveBox {

  String hiveBoxTitle = 'votingsystem';

  Future<void> openBoxes() async {
    await Hive.initFlutter();
    await Hive.openBox(hiveBoxTitle);
    await Hive.openBox('votingsystem2');
  }

  setValue({required String key, required dynamic value}) async {
    var box = Hive.box(hiveBoxTitle);
    await box.put(key, value);
  }

  getValue({required String key, dynamic defaultValue}) {
    var box = Hive.box(hiveBoxTitle);
    return box.get(key, defaultValue: defaultValue);
  }

  deleteValue({required String key}) async {
    var box = Hive.box(hiveBoxTitle);
    await box.delete(key);
  }

  clearAppSession() async{
    var box = Hive.box(hiveBoxTitle);
    await box.clear();


  }



}
