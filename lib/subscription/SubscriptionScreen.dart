import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../services/assets_manager.dart';
import '../../root_screen.dart'; // Adjust the path as needed

class SubscriptionScreen extends StatefulWidget {
  static const String routeName = '/subscription';
  const SubscriptionScreen({super.key});

  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  // Function to show a confirmation dialog
  Future<void> _showConfirmationDialog({
    required String title,
    required String message,
    required VoidCallback onConfirm,
  }) async {
    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title:
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          content: Text(message),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
              ),
              child: const Text('Confirm'),
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
                onConfirm(); // Execute the confirm action
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Subscription Screen"),
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Image.asset(AssetsManager.ai), // Add relevant icon
        ),
        actions: [
          IconButton(
            onPressed: () {
              themeProvider.setDarkTheme(!themeProvider.getIsDarkTheme);
            },
            icon: Icon(
              themeProvider.getIsDarkTheme ? Icons.light_mode : Icons.dark_mode,
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Current Subscription Details
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Current Subscription',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      const Text('Plan: Free Shipping for One Month'),
                      const Text('Next Payment Date: 15th Feb 2025'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Subscription Plans
              const Text(
                'Choose a Plan:',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
                child: Column(
                  children: [
                    ListTile(
                      title: const Text('Free Shipping for One Week'),
                      trailing: ElevatedButton(
                        onPressed: () {
                          _showConfirmationDialog(
                            title: 'Subscribe to One Week Plan',
                            message:
                                'Are you sure you want to subscribe to this plan?',
                            onConfirm: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content:
                                        Text('Subscribed to One Week Plan!')),
                              );
                              Navigator.of(context)
                                  .pushNamed(RootScreen.routeName);
                            },
                          );
                        },
                        child: const Text('Subscribe'),
                      ),
                    ),
                    const Divider(),
                    ListTile(
                      title: const Text('Free Shipping for One Month'),
                      trailing: ElevatedButton(
                        onPressed: () {
                          _showConfirmationDialog(
                            title: 'Subscribe to One Month Plan',
                            message:
                                'Are you sure you want to subscribe to this plan?',
                            onConfirm: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content:
                                        Text('Subscribed to One Month Plan!')),
                              );
                              Navigator.of(context)
                                  .pushNamed(RootScreen.routeName);
                            },
                          );
                        },
                        child: const Text('Subscribe'),
                      ),
                    ),
                    const Divider(),
                    ListTile(
                      title: const Text('Free Shipping for One Year'),
                      trailing: ElevatedButton(
                        onPressed: () {
                          _showConfirmationDialog(
                            title: 'Subscribe to One Year Plan',
                            message:
                                'Are you sure you want to subscribe to this plan?',
                            onConfirm: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content:
                                        Text('Subscribed to One Year Plan!')),
                              );
                              Navigator.of(context)
                                  .pushNamed(RootScreen.routeName);
                            },
                          );
                        },
                        child: const Text('Subscribe'),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Renew or Cancel Subscription
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  ElevatedButton(
                    onPressed: () {
                      _showConfirmationDialog(
                        title: 'Renew Subscription',
                        message:
                            'Are you sure you want to renew your subscription?',
                        onConfirm: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text('Subscription Renewed!')),
                          );
                          Navigator.of(context).pushNamed(RootScreen.routeName);
                        },
                      );
                    },
                    child: const Text('Renew Subscription'),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                    ),
                    onPressed: () {
                      _showConfirmationDialog(
                        title: 'Cancel Subscription',
                        message:
                            'Are you sure you want to cancel your subscription?',
                        onConfirm: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text('Subscription Cancelled!')),
                          );
                          Navigator.of(context).pushNamed(RootScreen.routeName);
                        },
                      );
                    },
                    child: const Text('Cancel Subscription'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
