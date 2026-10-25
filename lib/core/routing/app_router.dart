import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/application/session_controller.dart';
import '../../features/notifications/presentation/notifications_page.dart';
import '../../features/auth/presentation/login_page.dart';
import '../../features/auth/presentation/signup_page.dart';
import '../../features/home/presentation/nobank_shell.dart';
import '../../features/pix/domain/pix_draft.dart';
import '../../features/pix/presentation/pix_page.dart';
import '../../features/pix/presentation/pix_processing_page.dart';
import '../../features/pix/presentation/pix_receipt_page.dart';
import '../../features/pix/presentation/pix_review_page.dart';
import '../../features/pix/presentation/pix_result_page.dart';
import '../../features/transactions/presentation/transaction_detail_page.dart';

abstract final class AppRoutes {
  static const notifications = 'notifications';
  static const login = 'login';
  static const signup = 'signup';
  static const home = 'home';
  static const transactions = 'transactions';
  static const transactionDetail = 'transaction-detail';
  static const cards = 'cards';
  static const profile = 'profile';
  static const pix = 'pix';
  static const pixReview = 'pix-review';
  static const pixProcessing = 'pix-processing';
  static const pixSuccess = 'pix-success';
  static const pixFailure = 'pix-failure';
  static const pixReceipt = 'pix-receipt';
}

GoRouter createRouter(
  SessionController session, {
  GlobalKey<NavigatorState>? navigatorKey,
}) {
  return GoRouter(
    navigatorKey: navigatorKey,
    initialLocation: '/login',
    refreshListenable: session,
    redirect: (context, state) {
      final isPublic =
          state.matchedLocation == '/login' ||
          state.matchedLocation == '/cadastro';

      if (!session.isAuthenticated && !isPublic) {
        final target = Uri.encodeComponent(state.uri.toString());
        return '/login?redirect=$target';
      }

      if (session.isAuthenticated && isPublic) {
        final target = state.uri.queryParameters['redirect'];
        return target == null ? '/home' : Uri.decodeComponent(target);
      }

      final needsDraft = {
        '/pix/revisao',
        '/pix/processando',
        '/pix/erro',
      }.contains(state.matchedLocation);
      if (needsDraft && state.extra is! PixDraft) return '/pix';

      return null;
    },
    errorBuilder: (context, state) => _RouteErrorPage(error: state.error),
    routes: [
      GoRoute(
        path: '/notificacoes',
        name: AppRoutes.notifications,
        builder: (context, state) => const NotificationsPage(),
      ),
      GoRoute(
        path: '/login',
        name: AppRoutes.login,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/cadastro',
        name: AppRoutes.signup,
        builder: (context, state) => const SignupPage(),
      ),
      GoRoute(
        path: '/home',
        name: AppRoutes.home,
        builder: (context, state) => const NoBankShell(selectedIndex: 0),
      ),
      GoRoute(
        path: '/extrato',
        name: AppRoutes.transactions,
        builder: (context, state) => const NoBankShell(selectedIndex: 1),
      ),
      GoRoute(
        path: '/extrato/:transactionId',
        name: AppRoutes.transactionDetail,
        builder: (context, state) => TransactionDetailPage(
          transactionId: state.pathParameters['transactionId']!,
        ),
      ),
      GoRoute(
        path: '/cartoes',
        name: AppRoutes.cards,
        builder: (context, state) => const NoBankShell(selectedIndex: 2),
      ),
      GoRoute(
        path: '/conta',
        name: AppRoutes.profile,
        builder: (context, state) => const NoBankShell(selectedIndex: 3),
      ),
      GoRoute(
        path: '/pix',
        name: AppRoutes.pix,
        builder: (context, state) => PixPage(
          initialDraft: state.extra is PixDraft
              ? state.extra as PixDraft
              : null,
        ),
      ),
      GoRoute(
        path: '/pix/revisao',
        name: AppRoutes.pixReview,
        builder: (context, state) =>
            PixReviewPage(draft: _requiredDraft(state, context)),
      ),
      GoRoute(
        path: '/pix/processando',
        name: AppRoutes.pixProcessing,
        builder: (context, state) =>
            PixProcessingPage(draft: _requiredDraft(state, context)),
      ),
      GoRoute(
        path: '/pix/:transactionId/enviado',
        name: AppRoutes.pixSuccess,
        builder: (context, state) => PixResultPage.success(
          transactionId: state.pathParameters['transactionId']!,
        ),
      ),
      GoRoute(
        path: '/pix/erro',
        name: AppRoutes.pixFailure,
        builder: (context, state) =>
            PixResultPage.failure(draft: _requiredDraft(state, context)),
      ),
      GoRoute(
        path: '/pix/:transactionId/comprovante',
        name: AppRoutes.pixReceipt,
        builder: (context, state) => PixReceiptPage(
          transactionId: state.pathParameters['transactionId']!,
        ),
      ),
    ],
  );
}

PixDraft _requiredDraft(GoRouterState state, BuildContext context) {
  return state.extra as PixDraft;
}

class _RouteErrorPage extends StatelessWidget {
  const _RouteErrorPage({this.error});

  final Exception? error;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline_rounded, size: 56),
              const SizedBox(height: 16),
              Text(
                'Página não encontrada',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () => context.goNamed(AppRoutes.home),
                child: const Text('Voltar ao início'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
