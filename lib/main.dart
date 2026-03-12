import 'dart:math';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:voting_system/firebase_options.dart';
import 'package:voting_system/helper/utils/hive_utils.dart';
import 'package:voting_system/presentation/routes/app_router.dart';
import 'package:voting_system/presentation/routes/routes.dart';

import 'helper/theme/app_theme.dart';
import 'helper/resources/string_resources.dart';
import 'helper/utils/image_picker_utils.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  HiveBox box = HiveBox();
  box.openBoxes();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});


  @override
  Widget build(BuildContext context) {
    final ImagePickerUtils imagePickerUtils = ImagePickerUtils();
    final AppRouter appRouter = AppRouter(imagePickerUtils);
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: StringResources.STR_PROJECT_TITLE,
        theme: AppTheme.appThemeData,
        initialRoute: AppRoutes.ON_SPLASH_SCREEN,
        onGenerateRoute: appRouter.generateRoute,
      ),
    );
  }


}



