// https://oneto6.github.io/todo/privacy-policy
import 'dart:async';

import 'package:carbide/carbide.dart';
import 'package:todo/todo_cubit.dart';
import 'package:todo/todo_page.dart';
import 'package:todo/todo_page_cubit.dart';
import 'package:todo/todo_storage.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = PreferencesTodoStorage(SharedPreferencesAsync());
  // debugRepaintRainbowEnabled = true;
  runApp(MyApp(storage: storage));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.storage});

  final TodoStorage storage;

  @override
  Widget build(BuildContext context) {
    return CarbonTheme(
      data: CarbonThemeData.white,
      child: WidgetsApp(
        pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) {
          return PageRouteBuilder<T>(
            settings: settings,
            pageBuilder: (context, animation, secondaryAnimation) =>
                builder(context),
            transitionsBuilder: (
              context,
              animation,
              secondaryAnimation,
              child,
            ) => FadeTransition(opacity: animation, child: child),
            transitionDuration: const Duration(milliseconds: 180),
          );
        },
        color: CarbonColors.blue60,
        home: BlocProvider(
          create: (_) => TodoPageCubit(TodoCubit(storage)),
          child: const TodoPage(),
        ),
      ),
    );
  }
}
