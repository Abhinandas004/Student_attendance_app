import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'add_student_screen.dart';
import 'home_screen.dart';
import 'reports_screen.dart';
import 'profile_screen.dart';
import 'search_screen.dart';

class TabIconData {
  TabIconData({
    this.icon,
    this.selectedIcon,
    this.isSelected = false,
    this.index = 0,
    this.animationController,
  });

  IconData? icon;
  IconData? selectedIcon;
  bool isSelected;
  int index;
  AnimationController? animationController;

  static List<TabIconData> tabIconsList = <TabIconData>[
    TabIconData(
      icon: Icons.home_outlined,
      selectedIcon: Icons.home_rounded,
      index: 0,
      isSelected: true,
    ),
    TabIconData(
      icon: Icons.search_outlined,
      selectedIcon: Icons.search_rounded,
      index: 1,
      isSelected: false,
    ),
    TabIconData(
      icon: Icons.event_note_outlined,
      selectedIcon: Icons.event_note_rounded,
      index: 2,
      isSelected: false,
    ),
    TabIconData(
      icon: Icons.person_outline_rounded,
      selectedIcon: Icons.person_rounded,
      index: 3,
      isSelected: false,
    ),
  ];
}

class MainScreen extends StatefulWidget {
  final String teacherName;
  final String teacherEmail;
  final int assignedClass;

  const MainScreen({
    super.key,
    this.teacherName = '',
    this.teacherEmail = '',
    this.assignedClass = 1,
  });

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> with TickerProviderStateMixin {
  int _selectedIndex = 0;
  late final List<Widget> _pages;
  List<TabIconData> tabIconsList = TabIconData.tabIconsList;

  @override
  void initState() {
    super.initState();
    _pages = [
      HomeScreen(
        teacherName: widget.teacherName,
        assignedClass: widget.assignedClass,
      ),
      const SearchScreen(),
      AddStudentScreen(assignedClass: widget.assignedClass),
      ReportsScreen(assignedClass: widget.assignedClass),
      ProfileScreen(
        teacherName: widget.teacherName,
        teacherEmail: widget.teacherEmail,
        assignedClass: widget.assignedClass,
      ),
    ];
  }

  void _onItemTapped(int index) {
    if (!mounted) return;
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),
      bottomNavigationBar: BottomBarView(
        tabIconsList: tabIconsList,
        addClick: () {
          _onItemTapped(2);
        },
        changeIndex: (int index) {
          if (index == 0) {
            _onItemTapped(0);
          } else if (index == 1) {
            _onItemTapped(1);
          } else if (index == 2) {
            _onItemTapped(3);
          } else if (index == 3) {
            _onItemTapped(4);
          }
        },
      ),
    );
  }
}

class BottomBarView extends StatefulWidget {
  const BottomBarView({Key? key, this.tabIconsList, this.changeIndex, this.addClick}) : super(key: key);

  final Function(int index)? changeIndex;
  final Function()? addClick;
  final List<TabIconData>? tabIconsList;
  @override
  _BottomBarViewState createState() => _BottomBarViewState();
}

class _BottomBarViewState extends State<BottomBarView> with TickerProviderStateMixin {
  AnimationController? animationController;

  @override
  void initState() {
    animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    animationController?.forward();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: AlignmentDirectional.bottomCenter,
      children: <Widget>[
        AnimatedBuilder(
          animation: animationController!,
          builder: (BuildContext context, Widget? child) {
            return Stack(
              children: [
                // Shadow Layer
                CustomPaint(
                  size: Size(MediaQuery.of(context).size.width, 62 + MediaQuery.of(context).padding.bottom),
                  painter: _TabShadowPainter(
                    clipper: TabClipper(
                      radius: Tween<double>(begin: 0.0, end: 1.0)
                              .animate(CurvedAnimation(parent: animationController!, curve: Curves.fastOutSlowIn))
                              .value *
                          38.0,
                    ),
                    shadow: Shadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 12,
                      offset: const Offset(0, -4),
                    ),
                  ),
                ),
                // Background & Content Layer
                ClipPath(
                  clipper: TabClipper(
                      radius: Tween<double>(begin: 0.0, end: 1.0)
                              .animate(CurvedAnimation(parent: animationController!, curve: Curves.fastOutSlowIn))
                              .value *
                          38.0),
                  child: Container(
                    color: Theme.of(context).colorScheme.surface,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        SizedBox(
                          height: 62,
                          child: Padding(
                            padding: const EdgeInsets.only(left: 8, right: 8, top: 4),
                            child: Row(
                              children: <Widget>[
                                Expanded(
                                  child: TabIcons(
                                      tabIconData: widget.tabIconsList?[0],
                                      removeAllSelect: () {
                                        setRemoveAllSelection(widget.tabIconsList?[0]);
                                        widget.changeIndex!(0);
                                      }),
                                ),
                                Expanded(
                                  child: TabIcons(
                                      tabIconData: widget.tabIconsList?[1],
                                      removeAllSelect: () {
                                        setRemoveAllSelection(widget.tabIconsList?[1]);
                                        widget.changeIndex!(1);
                                      }),
                                ),
                                SizedBox(
                                  width: Tween<double>(begin: 0.0, end: 1.0)
                                          .animate(CurvedAnimation(parent: animationController!, curve: Curves.fastOutSlowIn))
                                          .value *
                                      64.0,
                                ),
                                Expanded(
                                  child: TabIcons(
                                      tabIconData: widget.tabIconsList?[2],
                                      removeAllSelect: () {
                                        setRemoveAllSelection(widget.tabIconsList?[2]);
                                        widget.changeIndex!(2);
                                      }),
                                ),
                                Expanded(
                                  child: TabIcons(
                                      tabIconData: widget.tabIconsList?[3],
                                      removeAllSelect: () {
                                        setRemoveAllSelection(widget.tabIconsList?[3]);
                                        widget.changeIndex!(3);
                                      }),
                                ),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(
                          height: MediaQuery.of(context).padding.bottom,
                        )
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
        Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom),
          child: SizedBox(
            width: 38 * 2.0,
            height: 38 + 62.0,
            child: Container(
              alignment: Alignment.topCenter,
              color: Colors.transparent,
              child: SizedBox(
                width: 38 * 2.0,
                height: 38 * 2.0,
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: ScaleTransition(
                    alignment: Alignment.center,
                    scale: Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: animationController!, curve: Curves.fastOutSlowIn)),
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                            colors: [
                              Theme.of(context).colorScheme.primary,
                              Theme.of(context).colorScheme.secondary,
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight),
                        shape: BoxShape.circle,
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          splashColor: Colors.white.withOpacity(0.1),
                          highlightColor: Colors.transparent,
                          focusColor: Colors.transparent,
                          onTap: widget.addClick,
                          child: const Icon(
                            Icons.add,
                            color: Colors.white,
                            size: 32,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void setRemoveAllSelection(TabIconData? tabIconData) {
    if (!mounted) return;
    setState(() {
      widget.tabIconsList?.forEach((TabIconData tab) {
        tab.isSelected = false;
        if (tabIconData!.index == tab.index) {
          tab.isSelected = true;
        }
      });
    });
  }
}

class TabIcons extends StatelessWidget {
  const TabIcons({Key? key, this.tabIconData, this.removeAllSelect}) : super(key: key);

  final TabIconData? tabIconData;
  final Function()? removeAllSelect;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: Center(
        child: InkWell(
          splashColor: Colors.transparent,
          focusColor: Colors.transparent,
          highlightColor: Colors.transparent,
          hoverColor: Colors.transparent,
          onTap: () {
            if (!tabIconData!.isSelected) {
              removeAllSelect!();
            }
          },
          child: Icon(
            tabIconData!.isSelected ? tabIconData!.selectedIcon : tabIconData!.icon,
            size: 28,
            color: tabIconData!.isSelected ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class TabClipper extends CustomClipper<Path> {
  TabClipper({this.radius = 38.0});

  final double radius;

  @override
  Path getClip(Size size) {
    final Path path = Path();

    final double v = radius * 2;
    path.lineTo(0, 0);
    path.arcTo(Rect.fromLTWH(0, 0, radius, radius), degreeToRadians(180), degreeToRadians(90), false);
    path.arcTo(Rect.fromLTWH(((size.width / 2) - v / 2) - radius + v * 0.04, 0, radius, radius), degreeToRadians(270), degreeToRadians(70), false);

    path.arcTo(Rect.fromLTWH((size.width / 2) - v / 2, -v / 2, v, v), degreeToRadians(160), degreeToRadians(-140), false);

    path.arcTo(Rect.fromLTWH((size.width - ((size.width / 2) - v / 2)) - v * 0.04, 0, radius, radius), degreeToRadians(200), degreeToRadians(70), false);
    path.arcTo(Rect.fromLTWH(size.width - radius, 0, radius, radius), degreeToRadians(270), degreeToRadians(90), false);
    path.lineTo(size.width, 0);
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);

    path.close();
    return path;
  }

  @override
  bool shouldReclip(TabClipper oldClipper) => true;

  double degreeToRadians(double degree) {
    final double redian = (math.pi / 180) * degree;
    return redian;
  }
}

class _TabShadowPainter extends CustomPainter {
  _TabShadowPainter({required this.clipper, required this.shadow});

  final CustomClipper<Path> clipper;
  final Shadow shadow;

  @override
  void paint(Canvas canvas, Size size) {
    final Path path = clipper.getClip(size);
    final Paint paint = Paint()
      ..color = shadow.color
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, shadow.blurRadius);
    
    canvas.save();
    canvas.translate(shadow.offset.dx, shadow.offset.dy);
    canvas.drawPath(path, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => true;
}
