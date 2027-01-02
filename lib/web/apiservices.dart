import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:recharge_retry/widgets/loginpage.dart';
import 'dart:developer' as developer;

import '../widgets/native_prefs.dart';
import 'deviceinfohelper.dart';

String baseurl = "https://mysaving.in/IntegraAccount/api/";



class ApiHelper {

  String getRandomnumber()
  {
    String a=DateTime.now().microsecondsSinceEpoch.toString();

    return a;
  }
  static showLoaderDialog(BuildContext context){
    AlertDialog alert=AlertDialog(
      content: new Row(
        children: [
          CircularProgressIndicator(),
          Container(margin: EdgeInsets.only(left: 7),child:Text("Loading..." )),
        ],),
    );
    showDialog(barrierDismissible: false,
      context:context,
      builder:(BuildContext context){
        return alert;
      },
    );
  }

  Future<String> getApiResponse(String url,BuildContext context) async {

    final helper = DeviceInfoHelper();
    final deviceInfo = await helper.buildDeviceInfoString();
    print("deviceinfo : "+deviceInfo);
    String? token=await NativePrefs.getValue("Token");

    Map<String, String> headers = {

      "Content-Type": "application/json",
      'Authorization':(token!=null)? token : "",
      'X-Device-Id':deviceInfo

    };

print(url);

    final response = await http.get(
      Uri.parse(url),
      headers: headers,
    );


    if (response.statusCode == 200) {
      developer.log(response.body, name: "API response");
      return response.body;
    }
    else if(response.statusCode == 401){

      await NativePrefs.saveValue("user_id", "");
      await NativePrefs.saveValue("Token", "");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unauthorizaed')),
      );
      Navigator.pushReplacement(context,
          MaterialPageRoute(builder: (context) => LoginPage()));

      return "";
    }
    else {
      await NativePrefs.saveValue("user_id", "");
      await NativePrefs.saveValue("Token", "");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unauthorizaed')),
      );
      Navigator.pushReplacement(context,
          MaterialPageRoute(builder: (context) => LoginPage()));
      throw Exception(
        'Failed to load data: ${response.statusCode} - ${response.body}',
      );
    }
  }


  Future<String> postApiResponse(String url, Map <String,String> postData,BuildContext context) async {
    print(url);
    final helper = DeviceInfoHelper();
    final deviceInfo = await helper.buildDeviceInfoString();
    print("deviceinfo : "+deviceInfo);
    print("parameters: "+postData.toString());
    String? token=await NativePrefs.getValue("Token");
    final response = await http.post(
      Uri.parse(url),
      headers: {
        'Content-Type': 'application/x-www-form-urlencoded',
        'Authorization':(token!=null)? token : "",
        'X-Device-Id':deviceInfo


      },
      body: postData,
    );

    if (response.statusCode == 200) {
      developer.log(response.body, name: "API response");
      return response.body;
    }
    else if(response.statusCode == 401){

      await NativePrefs.saveValue("user_id", "");
      await NativePrefs.saveValue("Token", "");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unauthorizaed')),
      );
      Navigator.pushReplacement(context,
          MaterialPageRoute(builder: (context) => LoginPage()));

      return "";
    }
    else {
      throw Exception(
        'Failed to post data: ${response.statusCode} - ${response.body}',
      );
    }
  }


  static showAlertDialog(BuildContext context,String message)async{
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Save App Settings'),
          content: Text(message),
          actions: [

            ElevatedButton(
              child: Text('OK'),
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
                // Add your action here
              },
            ),
          ],
        );
      },
    );

  }


}