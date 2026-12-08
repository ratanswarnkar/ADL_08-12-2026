import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';

void toastMsg(String message) {
  Fluttertoast.showToast(
    msg: message,
    toastLength: Toast.LENGTH_SHORT,
    gravity: ToastGravity.TOP,
    backgroundColor:  Color(0xFF1E293B),
    textColor: Colors.white,
    fontSize: 16,
  );
}
