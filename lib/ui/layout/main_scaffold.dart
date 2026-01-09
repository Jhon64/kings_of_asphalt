import 'dart:ffi';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kings_of_asphalt/ui/layout/entities/item_nav_entity.dart';
import 'package:remixicon/remixicon.dart';

class MainScaffold extends StatefulWidget {
  final Widget child;
  const MainScaffold({super.key, required this.child});

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

List<ItemNavEntity> itemsNav = [
  ItemNavEntity(
    id: 'ruta',
    title: 'Ruta',
    route: '/app/route',
    icon: RemixIcons.route_line,
  ),
  ItemNavEntity(
    id: 'map',
    title: 'Map',
    route: '/app/map',
    icon: RemixIcons.pin_distance_fill,
  ),
  ItemNavEntity(
    id: 'perfil',
    title: 'Perfil',
    route: '/app/profile',
    icon: RemixIcons.user_line,
  ),
];

class _MainScaffoldState extends State<MainScaffold> {
  int indexSelected = 0;
  // String? currentRouteSelected='/app/map';
  String? currentRouteFind;

  @override
  void initState() {
    super.initState();
    procesarIndexSelected();
  }

  void procesarIndexSelected() {
    final currentLocation = GoRouter.of(context)
        .routerDelegate
        .currentConfiguration
        .last
        .route
        .path;

    setState(() {
      currentRouteFind = currentLocation;
    });
  }

  @override
  void didUpdateWidget(covariant MainScaffold oldWidget) {
    super.didUpdateWidget(oldWidget);
    procesarIndexSelected();
  }

  @override
  Widget build(BuildContext context) {
    var size = MediaQuery.of(context).size;

    return Scaffold(
        body: SizedBox(
          height: size.height * 0.9,
          width: size.width,
          child: widget.child,
        ),
        bottomNavigationBar: SafeArea(
            child: Container(
                // padding: EdgeInsets.symmetric(vertical: 6.0),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 4,
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: itemsNav.map((item) {
                    bool isSelected = item.route == currentRouteFind;
                    return GestureDetector(
                        onTap: () {
                          if (!isSelected) {
                            GoRouter.of(context).go(item.route);
                          }
                        },
                        child: Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 12.0, vertical: 6.0),
                          decoration: isSelected
                              ? BoxDecoration(
                                  // border: Border.all(color: Colors.blue.shade100, width: 1.0),
                                  // borderRadius: BorderRadius.circular(6.0),
                                  boxShadow: [
                                      BoxShadow(
                                        color: Colors.blue.shade50,
                                        blurRadius: 6,
                                      ),
                                    ])
                              : null,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                item.icon,
                                color: isSelected ? Colors.blue : Colors.grey,
                              ),
                              Text(
                                item.title,
                                style: TextStyle(
                                  color: isSelected ? Colors.blue : Colors.grey,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ));
                  }).toList(),
                ))));
  }
}
