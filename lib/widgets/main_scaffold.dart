import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../services/auth_service.dart';

class MainScaffold extends StatelessWidget {
  final Widget child;
  const MainScaffold({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    final isOperator = AuthService.currentUser?.isOperator ?? false;

    int currentIndex = 0;
    if (location.startsWith('/crm')) currentIndex = 1;
    if (location.startsWith('/campaigns')) currentIndex = 2;
    if (location.startsWith('/segments')) currentIndex = 3;

    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: (i) {
          if (i == 0) context.go('/chat');
          if (i == 1 && isOperator) context.go('/crm');
          if (i == 2 && isOperator) context.go('/campaigns');
          if (i == 3 && isOperator) context.go('/segments');
        },
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline),
            selectedIcon: Icon(Icons.chat_bubble),
            label: 'Chat',
          ),
          if (isOperator) ...[
            const NavigationDestination(
              icon: Icon(Icons.people_outline),
              selectedIcon: Icon(Icons.people),
              label: 'CRM',
            ),
            const NavigationDestination(
              icon: Icon(Icons.campaign_outlined),
              selectedIcon: Icon(Icons.campaign),
              label: 'Campanhas',
            ),
            const NavigationDestination(
              icon: Icon(Icons.label_outline),
              selectedIcon: Icon(Icons.label),
              label: 'Segmentos',
            ),
          ],
        ],
      ),
    );
  }
}
