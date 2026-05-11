import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../screens/auth/login_screen.dart';
import '../screens/chat/chat_list_screen.dart';
import '../screens/chat/chat_screen.dart';
import '../screens/crm/client_list_screen.dart';
import '../screens/crm/client_detail_screen.dart';
import '../screens/crm/client_create_screen.dart';
import '../screens/campaigns/campaign_list_screen.dart';
import '../screens/campaigns/campaign_create_screen.dart';
import '../screens/segments/segment_list_screen.dart';
import '../widgets/main_scaffold.dart';
import '../services/auth_service.dart';

final router = GoRouter(
  initialLocation: '/login',
  redirect: (context, state) async {
    final user = await AuthService.restoreSession();
    final isLogin = state.matchedLocation == '/login';
    if (user == null && !isLogin) return '/login';
    if (user != null && isLogin) return '/chat';
    return null;
  },
  routes: [
    GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
    ShellRoute(
      builder: (_, __, child) => MainScaffold(child: child),
      routes: [
        GoRoute(path: '/chat', builder: (_, __) => const ChatListScreen()),
        GoRoute(path: '/chat/:userId', builder: (_, s) =>
            ChatScreen(userId: int.parse(s.pathParameters['userId']!))),
        GoRoute(path: '/crm', builder: (_, __) => const ClientListScreen()),
        GoRoute(path: '/crm/new', builder: (_, __) => const ClientCreateScreen()),
        GoRoute(path: '/crm/:id', builder: (_, s) =>
            ClientDetailScreen(clientId: int.parse(s.pathParameters['id']!))),
        GoRoute(path: '/campaigns', builder: (_, __) => const CampaignListScreen()),
        GoRoute(path: '/campaigns/new', builder: (_, __) => const CampaignCreateScreen()),
        GoRoute(path: '/segments', builder: (_, __) => const SegmentListScreen()),
      ],
    ),
  ],
);
