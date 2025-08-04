import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:phone_pe_demo/core/routing/routes.dart';
import 'package:phone_pe_demo/core/view_models/base_model.dart';
import 'package:phonepe_payment_sdk/phonepe_payment_sdk.dart';

class CheckoutViewModel extends BaseModel {
  String jsonString = "";
  Object? result;
  String environmentValue = 'PRODUCTION';
  String appId = "";
  String callBackUrl =
      "https://webhook.site/18b97022-5593-4007-8853-a0db128b43dc";
  String merchantId = "RENAEONLINE";
  bool enableLog = true;
  String packageName = "com.budeeapp";
  void phonepeInit() {
    PhonePePaymentSdk.init(environmentValue, appId, merchantId, enableLog)
        .then((val) {
      result = 'PhonePe SDK Initialized - $val';
      updateUI();
    }).catchError((error) {
      handleError(error);
    });
  }

  startTransaction(callbackUrl, packageName, context) async {
    phonepeInit();
    final data = {
      "merchantId": merchantId,
      "merchantTransactionId": "MT${getRandomNumber()}",
      "merchantUserId": "MU${getRandomNumber()}",
      "amount": 100,
      "callbackUrl":
          "https://webhook.site/18b97022-5593-4007-8853-a0db128b43dc",
      "mobileNumber": "7011134385",
      "paymentInstrument": {
        "type": "PAY_PAGE",
      }
    };
    jsonString = jsonEncode(data);
    const saltkey = "e19e0e26-4212-4fb0-9dca-2c01587375c7";
    const apiEndPoint = "/pg/v1/pay";
    const saltIndex = "1";
    String base64Data = jsonString.toBase64;
    String dataToHash = base64Data + apiEndPoint + saltkey;
    String sHA256 = generateSha256Hash(dataToHash);

    print(base64Data);
    print("SHA256>>>>>>>>$sHA256");
    print("$sHA256###$saltIndex");
    String body = base64Data;
    String checksum = "$sHA256###$saltIndex";

    print("body>>>>>$body");
    print("checksum>>>>>$checksum");

    try {
      PhonePePaymentSdk.startTransaction(
              body, callbackUrl, checksum, packageName)
          .then((response) {
        if (response != null) {
          String status = response['status'].toString();
          String error = response['error'].toString();
          if (status == 'SUCCESS') {
            result = "Flow Completed - Status: Success!";
            Navigator.popAndPushNamed(context, Routes.paymentSuccessful);
          } else {
            result = "Flow Completed - Status: $status and Error: $error";
            Navigator.popAndPushNamed(context, Routes.paymentFailed);
            updateUI();
          }
        } else {
          result = "Flow Incomplete";
          updateUI();
        }
      }).catchError((error) {
        handleError(error);
      });
    } catch (error) {
      handleError(error);
    }
  }

  String generateSha256Hash(String input) {
    var bytes = utf8.encode(input);
    var digest = sha256.convert(bytes);
    return digest.toString();
  }

  String getRandomNumber() {
    Random random = Random();
    String randomMerchant = "";
    for (int i = 0; i < 15; i++) {
      randomMerchant += random.nextInt(10).toString();
    }
    print("random Merchant>>>>> $randomMerchant");
    return randomMerchant;
  }

  void handleError(error) {
    if (error is Exception) {
      result = error.toString();
      updateUI();
    } else {
      result = {"error": error};
      updateUI();
    }
  }
}

extension EncodingExtensions on String {
  String get toBase64 {
    return base64.encode(toUtf8);
  }

  List<int> get toUtf8 {
    return utf8.encode(this);
  }

  String get toSha256 {
    return sha256.convert(toUtf8).toString();
  }
}
