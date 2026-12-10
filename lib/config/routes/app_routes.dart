import 'package:go_router/go_router.dart';
import 'package:uas_mobile_todo/config/config.dart';
import 'package:uas_mobile_todo/screens/screens.dart';

final appRoutes = <RouteBase>[
  GoRoute(
    path: RouteLocation.home,
    builder: HomeScreen.builder,
  ),
  GoRoute(
    path: RouteLocation.taskForm,
    builder: TaskFormScreen.builder,
  ),
];
