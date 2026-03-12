
import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';

import '../../../helper/resources/dimension_resources.dart';
import '../../routes/routes.dart';

class ReadFingerPrintScreen extends StatefulWidget {
  const ReadFingerPrintScreen({super.key});

  @override
  State<ReadFingerPrintScreen> createState() => _ReadFingerPrintScreenState();
}

class _ReadFingerPrintScreenState extends State<ReadFingerPrintScreen> {


  final LocalAuthentication auth  = LocalAuthentication();


  checkAuth() async {
    bool isAvailable;
    isAvailable = await auth.canCheckBiometrics;
    print('Is Available: $isAvailable');

    if(isAvailable){

      bool result = await auth.authenticate(
          localizedReason: 'Scan your fingerprint to proceed',
        options: AuthenticationOptions(
         biometricOnly: true,
        )
      );
      if(result){
        Navigator.pushNamed(context, AppRoutes.ON_LOGIN_SCREEN,);
      } else {
        print('Permission denied');
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          behavior: SnackBarBehavior.floating, // Set behavior to floating
          margin: EdgeInsets.all(Dim.D_20),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Dim.D_8)
          ),
          padding: EdgeInsets.all(Dim.D_20),
          backgroundColor: Colors.redAccent,
          content: Text('Peermission Denied', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),),
        ));
      }

    } else {
      print('No Biometric sensor detected');
    }





  }












  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Verify Fingerprint'),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,

          children: [
            ElevatedButton(onPressed: (){
              checkAuth();
            }, child: Text('Authenticate'))
          ],

        ),
      ),

    );
  }
}
