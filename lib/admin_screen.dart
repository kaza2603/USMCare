import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../admin/dashboard_btn_model.dart';
import '../admin/dashboard_btns.dart';
import 'package:shopsmart_users_en/widgets/texts/title_text.dart';
import '../providers/theme_provider.dart';
import '../services/assets_manager.dart';
import 'screens/auth/login_page.dart';

class DashboardScreen extends StatefulWidget {
  static const routeName = '/DashboardScreen';
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => DashboardScreenState();
}

class DashboardScreenState extends State<DashboardScreen> {
  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    return Scaffold(
      appBar: AppBar(
        title: const TitlesTextWidget(label: "Admin Dashboard"),
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Image.asset(AssetsManager.shoppingCart),
        ),
        actions: [
          IconButton(
            onPressed: () {
              // Toggle the theme using the current value
              themeProvider.setDarkTheme(!themeProvider.getIsDarkTheme);
            },
            icon: Icon(
              themeProvider.getIsDarkTheme ? Icons.light_mode : Icons.dark_mode,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Dashboard Buttons Grid
          Expanded(
            child: GridView.count(
              crossAxisCount: 2,
              children: List.generate(
                DashboardButtonsModel.dashboardBtnList(context).length,
                (index) => DashboardButtonsWidget(
                  text: DashboardButtonsModel.dashboardBtnList(context)[index]
                      .text,
                  imagePath:
                      DashboardButtonsModel.dashboardBtnList(context)[index]
                          .imagePath,
                  onPressed:
                      DashboardButtonsModel.dashboardBtnList(context)[index]
                          .onPressed,
                ),
              ),
            ),
          ),
          // Logout Button with Beautiful Styling
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                padding:
                    const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () {
                Navigator.pushReplacementNamed(context, LoginScreen.routeName);
              },
              icon: const Icon(Icons.logout, color: Colors.white),
              label: const Text(
                "Logout",
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
