import 'package:flutter/material.dart';

abstract class RouteInterceptor {
  Uri? call(BuildContext context, Uri uri);
}
