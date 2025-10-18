import 'package:soundscape_dashboard/util/responsive.dart';
import 'package:soundscape_dashboard/widgets/dashboard_widget.dart';
import 'package:soundscape_dashboard/widgets/side_menu_widget.dart';
import 'package:soundscape_dashboard/widgets/summary_widget.dart';
import 'package:flutter/material.dart';

class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDesktop = Responsive.isDesktop(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        centerTitle: true,
        title: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 16, // Adjust the radius as needed
              backgroundImage: AssetImage('assets/images/soundscapeLogo.png'),
            ),
            SizedBox(width: 8), // Adjust the width as needed for spacing
            Image(
              image: AssetImage('assets/images/soundscapename.png'),
              //fit: BoxFit.contain, // Adjust image fit as needed
              height: 30,
            ),
            SizedBox(
              width: 10,
            ),
            Image(
              image: AssetImage('assets/images/dashboard_text.png'),
              //fit: BoxFit.contain, // Adjust image fit as needed
              height: 30,
            ),
          ],
        ),
      ),
      drawer: !isDesktop
          ? const SizedBox(
              width: 250,
              child: SideMenuWidget(),
            )
          : null,
      endDrawer: Responsive.isMobile(context)
          ? SizedBox(
              width: MediaQuery.of(context).size.width * 0.8,
              child: const SummaryWidget(),
            )
          : null,
      body: SafeArea(
        child: Row(
          children: [
            if (isDesktop)
              const Expanded(
                flex: 3,
                child: SizedBox(
                  child: SideMenuWidget(),
                ),
              ),
            const Expanded(
              flex: 8,
              child: DashboardWidget(),
            ),
            if (isDesktop)
              const Expanded(
                flex: 3,
                child: SummaryWidget(),
              ),
          ],
        ),
      ),
    );
  }
}
