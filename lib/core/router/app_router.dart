import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cupertino_native_better/cupertino_native_better.dart' show CNTabBarRouteObserver;
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'route_watch.dart';

import 'package:tezkor_himoya_app/core/lawyer_assist/lawyer_assist_models.dart';
import 'package:tezkor_himoya_app/core/lawyer_assist/ui/intake_screen.dart';
import 'package:tezkor_himoya_app/core/lawyer_assist/ui/recording_page.dart';
import 'package:tezkor_himoya_app/core/lawyer_assist/ui/recordings_screen.dart';
import 'package:tezkor_himoya_app/core/lawyer_assist/ui/templates_screen.dart';
import 'package:tezkor_himoya_app/features/agent/ui/agent_approval_screen.dart';
import 'package:tezkor_himoya_app/features/agent/ui/agent_hub_screen.dart';
import 'package:tezkor_himoya_app/features/agent/ui/agent_voice_screen.dart';
import 'package:tezkor_himoya_app/features/account_closure/ui/account_closure_screen.dart';
import 'package:tezkor_himoya_app/features/account_closure/ui/account_closure_done_screen.dart';
import 'package:tezkor_himoya_app/features/ai/ui/ai_chat_screen.dart';
import 'package:tezkor_himoya_app/features/ai/ui/ai_home_screen.dart';
import 'package:tezkor_himoya_app/features/auth/ui/forgot_password_screen.dart';
import 'package:tezkor_himoya_app/features/auth/ui/login_screen.dart';
import 'package:tezkor_himoya_app/features/auth/ui/pending_approval_screen.dart';
import 'package:tezkor_himoya_app/features/auth/ui/register_screen.dart';
import 'package:tezkor_himoya_app/features/auth/ui/splash_screen.dart';
import 'package:tezkor_himoya_app/features/auth/ui/staff_use_web_screen.dart';
import 'package:tezkor_himoya_app/features/auth/ui/two_factor_screen.dart';
import 'package:tezkor_himoya_app/features/auth/ui/welcome_screen.dart';
import 'package:tezkor_himoya_app/features/calendar/ui/calendar_screen.dart';
import 'package:tezkor_himoya_app/features/calls/ui/incoming_call_screen.dart';
import 'package:tezkor_himoya_app/features/chat/ui/chat_room_screen.dart';
import 'package:tezkor_himoya_app/features/chat/ui/chats_screen.dart';
import 'package:tezkor_himoya_app/features/doc_requests/ui/requested_docs_screen.dart';
import 'package:tezkor_himoya_app/features/doc_requests/ui/seller_doc_requests_screen.dart';
import 'package:tezkor_himoya_app/features/documents/ui/document_request_screen.dart';
import 'package:tezkor_himoya_app/features/documents/ui/document_requests_screen.dart';
import 'package:tezkor_himoya_app/features/documents/ui/document_template_screen.dart';
import 'package:tezkor_himoya_app/features/documents/ui/documents_catalog_screen.dart';
import 'package:tezkor_himoya_app/features/home/ui/home_screen.dart';
import 'package:tezkor_himoya_app/features/lawyer_ai/ui/lawyer_ai_screen.dart';
import 'package:tezkor_himoya_app/features/lawyer_templates/ui/lawyer_templates_screen.dart';
import 'package:tezkor_himoya_app/features/lawyers/ui/lawyer_detail_screen.dart';
import 'package:tezkor_himoya_app/features/lawyers/ui/lawyers_screen.dart';
import 'package:tezkor_himoya_app/features/lawyers/ui/service_detail_screen.dart';
import 'package:tezkor_himoya_app/features/lawyers/ui/service_purchase_screen.dart';
import 'package:tezkor_himoya_app/features/legal/logic/consent_gate_controller.dart';
import 'package:tezkor_himoya_app/features/legal/ui/consent_gate_screen.dart';
import 'package:tezkor_himoya_app/features/legal/ui/legal_document_screen.dart';
import 'package:tezkor_himoya_app/features/legal/ui/legal_documents_screen.dart';
import 'package:tezkor_himoya_app/features/meetings/ui/call_history_screen.dart';
import 'package:tezkor_himoya_app/features/meetings/ui/meeting_join_screen.dart';
import 'package:tezkor_himoya_app/features/meetings/ui/meetings_screen.dart';
import 'package:tezkor_himoya_app/features/notifications/ui/notification_settings_screen.dart';
import 'package:tezkor_himoya_app/features/notifications/ui/notifications_screen.dart';
import 'package:tezkor_himoya_app/features/orders/ui/order_detail_screen.dart';
import 'package:tezkor_himoya_app/features/orders/ui/orders_screen.dart';
import 'package:tezkor_himoya_app/features/payments/ui/checkout_screen.dart';
import 'package:tezkor_himoya_app/features/payments/ui/plans_screen.dart';
import 'package:tezkor_himoya_app/features/profile/ui/app_lock_pin_screen.dart';
import 'package:tezkor_himoya_app/features/profile/ui/edit_profile_screen.dart';
import 'package:tezkor_himoya_app/features/profile/ui/family_screen.dart';
import 'package:tezkor_himoya_app/features/profile/ui/language_screen.dart';
import 'package:tezkor_himoya_app/features/profile/ui/otp_channel_screen.dart';
import 'package:tezkor_himoya_app/features/profile/ui/payment_cards_screen.dart';
import 'package:tezkor_himoya_app/features/profile/ui/profile_screen.dart';
import 'package:tezkor_himoya_app/features/profile/ui/referrals_screen.dart';
import 'package:tezkor_himoya_app/features/profile/ui/reviews_screen.dart';
import 'package:tezkor_himoya_app/features/profile/ui/security_screen.dart';
import 'package:tezkor_himoya_app/features/profile/ui/change_password_screen.dart';
import 'package:tezkor_himoya_app/features/profile/ui/sessions_screen.dart';
import 'package:tezkor_himoya_app/features/profile/ui/settings_screen.dart';
import 'package:tezkor_himoya_app/features/recordings/ui/recordings_screen.dart';
import 'package:tezkor_himoya_app/core/scanner/scan_launcher.dart';
import 'package:tezkor_himoya_app/core/scanner/scan_job.dart';
import 'package:tezkor_himoya_app/features/scanner/ui/camera/scan_camera_screen.dart';
import 'package:tezkor_himoya_app/features/scanner/ui/scan_review_screen.dart';
import 'package:tezkor_himoya_app/features/scanner/ui/scans_screen.dart';
import 'package:tezkor_himoya_app/features/seller/logic/work/answer_queue.dart' show pendingAnswerCountProvider;
import 'package:tezkor_himoya_app/features/seller/ui/achievements_screen.dart';
import 'package:tezkor_himoya_app/features/seller/ui/assigned_urgent_screen.dart';
import 'package:tezkor_himoya_app/features/seller/ui/availability_screen.dart';
import 'package:tezkor_himoya_app/features/seller/ui/cabinet_screen.dart';
import 'package:tezkor_himoya_app/features/seller/ui/case_detail_screen.dart';
import 'package:tezkor_himoya_app/features/seller/ui/cases_screen.dart';
import 'package:tezkor_himoya_app/features/seller/ui/experience_screen.dart';
import 'package:tezkor_himoya_app/features/seller/ui/license_screen.dart';
import 'package:tezkor_himoya_app/features/seller/data/proposals/service_proposal.dart';
import 'package:tezkor_himoya_app/features/seller/ui/proposals/proposal_detail_screen.dart';
import 'package:tezkor_himoya_app/features/seller/ui/proposals/proposal_form_screen.dart';
import 'package:tezkor_himoya_app/features/seller/ui/proposals/proposals_screen.dart';
import 'package:tezkor_himoya_app/features/seller/ui/onboarding_screen.dart';
import 'package:tezkor_himoya_app/features/seller/ui/org/organization_screen.dart';
import 'package:tezkor_himoya_app/features/seller/ui/org/organizations_screen.dart';
import 'package:tezkor_himoya_app/features/seller/ui/payouts_screen.dart';
import 'package:tezkor_himoya_app/features/seller/ui/seller_results_screen.dart';
import 'package:tezkor_himoya_app/features/seller/ui/requests_screen.dart';
import 'package:tezkor_himoya_app/features/seller/ui/seller_document_request_screen.dart';
import 'package:tezkor_himoya_app/features/seller/ui/seller_documents_list_screen.dart';
import 'package:tezkor_himoya_app/features/seller/ui/seller_offer_screen.dart';
import 'package:tezkor_himoya_app/features/seller/ui/seller_order_screen.dart';
import 'package:tezkor_himoya_app/features/seller/ui/seller_profile_edit_screen.dart';
import 'package:tezkor_himoya_app/features/seller/ui/seller_profile_screen.dart';
import 'package:tezkor_himoya_app/features/seller/ui/seller_public_profile_screen.dart';
import 'package:tezkor_himoya_app/features/seller/ui/seller_urgent_list_screen.dart';
import 'package:tezkor_himoya_app/features/seller/ui/services_screen.dart';
import 'package:tezkor_himoya_app/features/seller_clients/ui/seller_client_screen.dart';
import 'package:tezkor_himoya_app/features/seller_clients/ui/seller_clients_screen.dart';
import 'package:tezkor_himoya_app/features/shell/ui/client_shell.dart';
import 'package:tezkor_himoya_app/features/shell/ui/seller_shell.dart';
import 'package:tezkor_himoya_app/features/sos/ui/sos_screen.dart';
import 'package:tezkor_himoya_app/features/support/ui/support_feedback_screen.dart';
import 'package:tezkor_himoya_app/features/support/ui/support_new_ticket_screen.dart';
import 'package:tezkor_himoya_app/features/support/ui/support_screen.dart';
import 'package:tezkor_himoya_app/features/support/ui/support_ticket_screen.dart';
import 'package:tezkor_himoya_app/features/tasks/ui/task_form_screen.dart';
import 'package:tezkor_himoya_app/features/tasks/ui/tasks_screen.dart';
import 'package:tezkor_himoya_app/features/urgent/ui/my_urgent_requests_screen.dart';
import 'package:tezkor_himoya_app/features/urgent/ui/urgent_form_screen.dart';
import 'package:tezkor_himoya_app/features/urgent/ui/urgent_request_detail_screen.dart';
import 'package:tezkor_himoya_app/features/urgent/ui/urgent_screen.dart';
import 'package:tezkor_himoya_app/features/workspace/ui/workspace_file_transcript_page.dart';
import 'package:tezkor_himoya_app/features/workspace/ui/workspace_screen.dart';

import '../calls/active_call.dart';
import '../network/json_read.dart';
import '../session/call_permissions.dart';
import '../session/session_controller.dart';
import '../widgets/doc_viewer/doc_viewer.dart';
import '../widgets/tab_shell_scope.dart' show tabBranchContainer;
import 'intro_state.dart';
import 'navigator_keys.dart';
import 'redirect.dart';
import 'routes.dart';

/// Barcha yo'llar. Bu fayl — kompozitsiya ildizi: faqat u bo'limlarning
/// ekranlarini import qiladi. Bo'limlar bir-birini `Routes` orqali ochadi.
final routerProvider = Provider<GoRouter>((ref) {
  final refresh = _RouterRefresh(ref);
  ref.onDispose(refresh.dispose);

  final router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: Routes.splash,
    refreshListenable: refresh,
    // iOS 26+ native (Liquid Glass) pastki menyu: sahifa, oyna va dialog
    // ochilganda shisha ularning ustiga chiqmasin (paket talabi).
    // Agent tugmasi ochiq oynalar va to'liq ekranli sahifalar ustida chizilmaydi (`RouteWatch`).
    observers: [CNTabBarRouteObserver(), ref.read(routeWatchProvider)],
    redirect: (context, state) => appRedirect(
      session: ref.read(sessionProvider),
      // Qo'ng'iroq ekrani ko'rinib turganda rozilik sahifasi kutadi (web
      // `ConsentGate` kabi qo'ng'iroq to'xtamasin; avval `/call` yo'li ozod
      // edi) — qo'ng'iroq tugagach yoki ekran yopilgach router qayta hisoblaydi.
      consentRequired: ref.read(consentGateProvider) == ConsentGateStatus.required && !_callOnScreen(ref),
      introDone: ref.read(introDoneProvider),
      path: state.uri.path,
    ),
    routes: [
      GoRoute(path: Routes.splash, builder: (_, _) => const SplashScreen()),
      // Kirmagan foydalanuvchi: avval xush kelibsiz sahifasi (logo splash'dan
      // uchib keladi), kirish va ro'yxatdan o'tish uning ustida ochiladi —
      // tizim "orqaga"si va iOS surishi unga qaytaradi.
      GoRoute(
        path: Routes.welcome,
        pageBuilder: (_, s) => _fadePage(s, const WelcomeScreen()),
        routes: [
          GoRoute(path: 'login', builder: (_, _) => const LoginScreen()),
          // `?ref=KOD` — taklif havolasi (`app.dart`, MOBILE §5): kod formadagi
          // maydonni to'ldiradi, hech narsa avtomatik yuborilmaydi.
          GoRoute(
            path: 'register',
            builder: (_, s) => RegisterScreen(referralCode: s.uri.queryParameters['ref']),
          ),
          GoRoute(path: '2fa', builder: (_, _) => const TwoFactorScreen()),
          GoRoute(path: 'forgot', builder: (_, _) => const ForgotPasswordScreen()),
        ],
      ),
      GoRoute(path: Routes.pending, builder: (_, _) => const PendingApprovalScreen()),
      GoRoute(path: Routes.useWeb, pageBuilder: (_, s) => _fadePage(s, const StaffUseWebScreen())),
      GoRoute(path: Routes.consents, pageBuilder: (_, s) => _fadePage(s, const ConsentGateScreen())),
      GoRoute(path: Routes.accountClosure, pageBuilder: (_, s) => _fadePage(s, const AccountClosureScreen())),
      GoRoute(path: Routes.accountClosureDone, pageBuilder: (_, s) => _fadePage(s, const AccountClosureDoneScreen())),
      GoRoute(
        path: '${Routes.legalPrefix}/:slug',
        builder: (_, s) => LegalDocumentScreen(slug: s.pathParameters['slug']!),
      ),
      // Hujjat ko'ruvchisi — ildiz navigatorida, pastki menyusiz; faqat
      // `openDocViewer` (extra) bilan. `extra` siz — sahifa o'zini yopadi.
      GoRoute(
        path: Routes.docViewer,
        builder: (_, s) => DocViewerScreen(args: s.extra is DocViewerArgs ? s.extra! as DocViewerArgs : null),
      ),
      GoRoute(path: Routes.guestAi, builder: (_, _) => const AiHomeScreen(guest: true)),
      GoRoute(
        path: '${Routes.guestAi}/:chatId',
        builder: (_, s) => AiChatScreen(chatId: s.pathParameters['chatId']!, guest: true),
      ),
      // Qo'ng'iroq ekrani (`Routes.call`) bu yerda YO'Q: `openCall` uni ildiz
      // navigatorida oddiy sahifa qilib ochadi (`CallHost`, app.dart) — `extra`
      // dagi `CallSession` router yangilanganda yo'qolib, qo'ng'iroq uzilardi.
      GoRoute(
        path: Routes.incomingCall,
        builder: (_, s) => IncomingCallScreen(payload: dict(s.extra)),
      ),
      // Uchrashuvga taklif bo'yicha qo'shilish (2026-11-23) — hamma kirgan rol,
      // xona a'zosi bo'lmasa ham; join-token → sahifa yopiladi → qo'ng'iroq.
      GoRoute(
        path: Routes.meetingJoinPath,
        builder: (_, s) =>
            MeetingJoinScreen(roomId: s.uri.queryParameters['room'] ?? '', callId: s.uri.queryParameters['call'] ?? ''),
      ),

      // Ikkala rol uchun umumiy ekranlar.
      // `?focus=` — agent yoritadigan bildirishnoma.
      GoRoute(
        path: Routes.notifications,
        builder: (_, s) => NotificationsScreen(key: _linkKey(s), link: s.uri.queryParameters),
      ),
      // "Uchrashuv yozuvlari" (8-band) — hamma rol (tasdiqlanmagan advokat ham),
      // pastki menyu ustida; yozuvlar faqat shu telefonda.
      GoRoute(path: Routes.recordings, builder: (_, _) => const RecordingsScreen()),
      // "Skanerlarim" va skanerdan keyingi ko'rib chiqish (2026-11-21) — hamma rol
      // (tasdiqlanmagan advokat ham), pastki menyu ustida; fayllar faqat shu telefonda.
      // Ko'rib chiqish varaqlarni `scanJobProvider` dan oladi (`extra` emas).
      // Ikkalasi alohida (ichma-ich emas): skaner ko'rib chiqishni istalgan sahifa ustidan
      // ochadi, orqaga — o'sha sahifaga ("Skanerlarim" ostida qolmaydi).
      GoRoute(path: Routes.scans, builder: (_, _) => const ScansScreen()),
      // Studiya (tahrir) so'nib ochiladi — kameradan "sahifa o'rtaga tushadi".
      GoRoute(
        path: Routes.scanReview,
        pageBuilder: (_, s) => _fadePage(s, ScanReviewScreen(fromList: s.uri.queryParameters['from'] == 'list')),
      ),
      // O'zimizning skaner kamerasi (iPhone): rasm olinishi bilan kesiladi va studiyaga o'tadi.
      GoRoute(
        path: ScanLauncher.capturePath,
        pageBuilder: (_, s) => _fadePage(
          s,
          ScanCameraScreen(
            mode: ScanMode.parse(s.uri.queryParameters['mode']) ?? ScanMode.document,
            fromList: s.uri.queryParameters['from'] == 'list',
          ),
        ),
      ),
      // Yordam (operator bilan suhbat) — hamma rol uchun. `new` `:ticketId` dan oldin;
      // `new?kind=feedback` — "Xato va takliflar" formasi (`Routes.supportFeedback`).
      GoRoute(
        path: Routes.support,
        builder: (_, _) => const SupportScreen(),
        routes: [
          GoRoute(
            path: 'new',
            builder: (_, s) => s.uri.queryParameters['kind'] == 'feedback'
                ? const SupportFeedbackScreen()
                : const SupportNewTicketScreen(),
          ),
          GoRoute(
            path: ':ticketId',
            builder: (_, s) => SupportTicketScreen(ticketId: s.pathParameters['ticketId']!),
          ),
        ],
      ),
      // «Sozlamalar» (2026-11-24) — yon menyudan, hamma rol; ichki sahifalari quyida (alohida yo'llar).
      GoRoute(path: Routes.settings, builder: (_, _) => const SettingsScreen()),
      GoRoute(path: Routes.settingsProfile, builder: (_, _) => const EditProfileScreen()),
      GoRoute(path: Routes.settingsLanguage, builder: (_, _) => const LanguageScreen()),
      GoRoute(path: Routes.settingsSecurity, builder: (_, _) => const SecurityScreen()),
      GoRoute(
        path: Routes.settingsAppLockPin,
        pageBuilder: (_, s) => MaterialPage<bool>(
          key: s.pageKey,
          fullscreenDialog: true,
          child: AppLockPinScreen(mode: s.uri.queryParameters['mode'] ?? 'verify'),
        ),
      ),
      GoRoute(
        path: Routes.settingsSessions,
        builder: (_, s) => SessionsScreen(focusDevice: s.uri.queryParameters['device']),
      ),
      GoRoute(path: Routes.settingsPassword, builder: (_, _) => const ChangePasswordScreen()),
      GoRoute(path: Routes.settingsOtpChannel, builder: (_, _) => const OtpChannelScreen()),
      GoRoute(path: Routes.settingsNotifications, builder: (_, _) => const NotificationSettingsScreen()),
      GoRoute(path: Routes.settingsLegal, builder: (_, _) => const LegalDocumentsScreen()),
      GoRoute(
        path: Routes.plans,
        // `?focus=personal` / `?focus=ai` (Routes.plansPersonal / plansAi) — shu oila bilan ochiladi.
        builder: (_, s) => PlansScreen(focus: s.uri.queryParameters['focus']),
        routes: [
          GoRoute(
            path: ':planId/checkout',
            builder: (_, s) => CheckoutScreen(planId: s.pathParameters['planId']!),
          ),
        ],
      ),

      // ── Mijoz ──────────────────────────────────────────────────────
      // Pastki menyu (2026-11-18): Bosh sahifa · Xizmatlar · AI · Buyurtmalar ·
      // Profil — shoxchalar shu tartibda. Xabarlar menyuda emas (quyida, `push`).
      StatefulShellRoute(
        // Menyusiz TH AI tabiga kirish va chiqish — tablar birga, so'nib almashadi (TabShellScaffold).
        navigatorContainerBuilder: tabBranchContainer,
        pageBuilder: (_, s, shell) => _fadePage(s, ClientShell(shell: shell)),
        branches: [
          StatefulShellBranch(
            routes: [GoRoute(path: Routes.clientHome, builder: (_, _) => const HomeScreen())],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.lawyers,
                builder: (_, _) => const LawyersScreen(),
                routes: [
                  // Xizmat sahifasi, mutaxassis tanlanmagan (":id" dan oldin — "service"
                  // ID bo'lib qolmasin); "buy" — xarid formasi (mutaxassisni backend tanlaydi).
                  GoRoute(
                    path: 'service/:serviceId',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (_, s) => ServiceDetailScreen(lawyerId: '', serviceId: s.pathParameters['serviceId']!),
                    routes: [
                      GoRoute(
                        path: 'buy',
                        parentNavigatorKey: rootNavigatorKey,
                        builder: (_, s) =>
                            ServicePurchaseScreen(lawyerId: '', serviceId: s.pathParameters['serviceId']!),
                      ),
                    ],
                  ),
                  GoRoute(
                    path: ':id',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (_, s) => LawyerDetailScreen(lawyerId: s.pathParameters['id']!),
                    routes: [
                      // Mutaxassis xizmati sahifasi; "buy" — xarid formasi (`purchase-request`).
                      GoRoute(
                        path: 'services/:serviceId',
                        parentNavigatorKey: rootNavigatorKey,
                        builder: (_, s) => ServiceDetailScreen(
                          lawyerId: s.pathParameters['id']!,
                          serviceId: s.pathParameters['serviceId']!,
                        ),
                        routes: [
                          GoRoute(
                            path: 'buy',
                            parentNavigatorKey: rootNavigatorKey,
                            builder: (_, s) => ServicePurchaseScreen(
                              lawyerId: s.pathParameters['id']!,
                              serviceId: s.pathParameters['serviceId']!,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.ai,
                builder: (_, _) => const AiHomeScreen(),
                routes: [
                  GoRoute(
                    path: ':chatId',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (_, s) => AiChatScreen(chatId: s.pathParameters['chatId']!),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.orders,
                builder: (_, _) => const OrdersScreen(),
                routes: [
                  // Bitta buyurtma — menyu ustida, to'liq ekran (istalgan joydan `push`).
                  GoRoute(
                    path: ':id',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (_, s) => OrderDetailScreen(
                      orderId: s.pathParameters['id']!,
                      focusRating: s.uri.queryParameters['focus'] == 'rate',
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.clientProfile,
                builder: (_, _) => const ProfileScreen(),
                routes: [
                  GoRoute(
                    path: 'family',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (_, _) => const FamilyScreen(),
                  ),
                  GoRoute(
                    path: 'cards',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (_, _) => const PaymentCardsScreen(),
                  ),
                  GoRoute(
                    path: 'referrals',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (_, _) => const ReferralsScreen(),
                  ),
                  GoRoute(
                    path: 'reviews',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (_, _) => const ReviewsScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      // Mijoz: menyudan tashqari.
      // Xabarlar (2026-11-18): sarlavhadagi tugmadan ochiladi; yo'llar o'zgarmagan.
      GoRoute(
        path: Routes.clientChats,
        builder: (_, _) => const ChatsScreen(),
        routes: [
          GoRoute(
            path: ':roomId',
            builder: (_, s) => ChatRoomScreen(roomId: s.pathParameters['roomId']!),
          ),
        ],
      ),
      GoRoute(
        path: Routes.urgent,
        builder: (_, _) => const UrgentScreen(),
        routes: [
          GoRoute(
            path: 'new',
            builder: (_, s) => UrgentFormScreen(serviceKind: s.uri.queryParameters['kind'] ?? ''),
          ),
          GoRoute(
            path: 'requests',
            builder: (_, _) => const MyUrgentRequestsScreen(),
            routes: [
              GoRoute(
                path: ':id',
                builder: (_, s) => UrgentRequestDetailScreen(requestId: s.pathParameters['id']!),
              ),
            ],
          ),
        ],
      ),
      // Shoshilinch yordam (SOS): pastki menyu ustida, to'liq ekran.
      GoRoute(path: Routes.sos, builder: (_, _) => const SosScreen()),
      GoRoute(
        path: Routes.documents,
        builder: (_, _) => const DocumentsCatalogScreen(),
        routes: [
          GoRoute(
            path: ':id',
            builder: (_, s) => DocumentTemplateScreen(templateId: s.pathParameters['id']!),
          ),
        ],
      ),
      GoRoute(
        path: Routes.documentRequests,
        builder: (_, _) => const DocumentRequestsScreen(),
        routes: [
          GoRoute(
            path: ':id',
            builder: (_, s) => DocumentRequestScreen(requestId: s.pathParameters['id']!),
          ),
        ],
      ),
      // "So'ralgan hujjatlar" (2026-11-21, 2-band): advokat so'ragan hujjatlar —
      // menyu ustida; `?focus=<id>` — o'sha so'rovga suriladi.
      GoRoute(
        path: Routes.requestedDocs,
        builder: (_, s) => RequestedDocsScreen(focus: s.uri.queryParameters['focus'] ?? ''),
      ),

      // ── Advokat / yurist ───────────────────────────────────────────
      // Pastki menyu (2026-11-21, v3 "A"): Bosh sahifa · Buyurtmalar ·
      // Xizmatlarim · Profil — shoxchalar shu tartibda ([Routes.sellerTabs]).
      // Xabarlar menyuda emas (quyida, `push` — mijozdagidek).
      StatefulShellRoute(
        navigatorContainerBuilder: tabBranchContainer,
        pageBuilder: (_, s, shell) => _fadePage(
          s,
          // Nishon — bosh sahifa va "Yangi · N" bilan bitta son (sotuvchi navbati).
          SellerShell(shell: shell, ordersBadge: (ref) => ref.watch(pendingAnswerCountProvider)),
        ),
        branches: [
          StatefulShellBranch(
            routes: [GoRoute(path: Routes.cabinet, builder: (_, _) => const CabinetScreen())],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.sellerRequests,
                // Eski `?section=urgent|documents` — alohida sahifalarga.
                redirect: (_, s) => sellerSectionRedirect(s.uri),
                builder: (_, _) => const RequestsScreen(),
                routes: [
                  // Bitta taklif/buyurtma/so'rov va Tezkor hamda hujjat so'rovlari
                  // ro'yxatlari — menyu ustida, to'liq ekran (istalgan joydan `push`).
                  GoRoute(
                    path: 'offers/:id',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (_, s) => SellerOfferScreen(offerId: s.pathParameters['id']!),
                  ),
                  GoRoute(
                    path: 'orders/:id',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (_, s) => SellerOrderScreen(orderId: s.pathParameters['id']!),
                  ),
                  GoRoute(
                    path: 'urgent',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (_, _) => const SellerUrgentListScreen(),
                    routes: [
                      GoRoute(
                        path: ':id',
                        parentNavigatorKey: rootNavigatorKey,
                        builder: (_, s) => AssignedUrgentScreen(requestId: s.pathParameters['id']!),
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'documents',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (_, _) => const SellerDocumentsListScreen(),
                    routes: [
                      GoRoute(
                        path: ':id',
                        parentNavigatorKey: rootNavigatorKey,
                        builder: (_, s) => SellerDocumentRequestScreen(requestId: s.pathParameters['id']!),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          // TH AI (2026-11-23: pastki menyuda); `?q=&t=` — bosh sahifada yozilgan savol (bir marta yuboriladi).
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.sellerAi,
                builder: (_, s) =>
                    LawyerAiScreen(question: s.uri.queryParameters['q'] ?? '', token: s.uri.queryParameters['t'] ?? ''),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: Routes.services, builder: (_, _) => const ServicesScreen())],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.sellerProfile,
                builder: (_, _) => const SellerProfileScreen(),
                routes: [
                  GoRoute(
                    path: 'edit',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (_, _) => const SellerProfileEditScreen(),
                  ),
                  GoRoute(
                    path: 'public',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (_, _) => const SellerPublicProfileScreen(),
                  ),
                  // "Hamkasblarni taklif qilish" (2026-11-23) — rol sessiyadan
                  // (`ReferralsScreen`); tasdiqlanmagan hisobga yopiq.
                  GoRoute(
                    path: 'referrals',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (_, _) => const ReferralsScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      // Advokat: menyudan tashqari.
      // Xabarlar (2026-11-21): sarlavhadagi tugmadan ochiladi; yo'llar o'zgarmagan.
      GoRoute(
        path: Routes.sellerChats,
        // Agent (MD §F `chats`): `client` — shu mijoz chatlari, `room` — yoritiladigan chat.
        builder: (_, s) => ChatsScreen(key: _linkKey(s), link: s.uri.queryParameters),
        routes: [
          GoRoute(
            path: ':roomId',
            builder: (_, s) => ChatRoomScreen(roomId: s.pathParameters['roomId']!),
          ),
        ],
      ),
      // TH AI ish, buyurtma, chat yoki hujjat bilan — o'sha sahifa ustida ("orqaga" — o'sha sahifa).
      GoRoute(
        path: Routes.sellerAiAbout,
        builder: (_, s) =>
            LawyerAiScreen(question: s.uri.queryParameters['q'] ?? '', token: s.uri.queryParameters['t'] ?? ''),
      ),
      // "Vazifalarim": `?case=` — ish vazifalari, `?new=1` — forma, `?focus=` — filtr yoki vazifa (yoritiladi; `open=1` —
      // tafsiloti ochiladi); agent: `q`, `date…`.
      GoRoute(
        path: Routes.sellerTasks,
        builder: (_, s) => TasksScreen(
          key: _linkKey(s),
          caseId: s.uri.queryParameters['case'] ?? '',
          clientId: s.uri.queryParameters['client'] ?? '',
          create: s.uri.queryParameters['new'] == '1',
          focus: s.uri.queryParameters['focus'] ?? '',
          link: s.uri.queryParameters,
        ),
      ),
      // Yangi vazifa (kalendardan, buyurtma sahifasidan): faqat forma, saqlangach yoki orqaga — o'sha sahifaga.
      GoRoute(
        path: Routes.sellerTaskNew,
        builder: (_, s) => TaskFormScreen(
          dueDate: s.uri.queryParameters['due'] ?? '',
          caseId: s.uri.queryParameters['case'] ?? '',
          clientId: s.uri.queryParameters['client'] ?? '',
        ),
      ),
      // "Hisob-kitob" (2026-11-21): balans kartasi va yon menyudan, faqat o'qish.
      GoRoute(path: Routes.sellerMoney, builder: (_, _) => const PayoutsScreen()),
      // "Natijalarim" (2026-11-21): bosh sahifadagi kartalardan, faqat o'qish;
      // `?tab=` — ochiladigan bo'lim (Mijozlar, Buyurtmalar, Reyting).
      GoRoute(
        path: Routes.sellerResults,
        builder: (_, s) => SellerResultsScreen(tab: s.uri.queryParameters['tab'] ?? ''),
      ),
      GoRoute(
        path: Routes.cases,
        // Agent (MD §F `cases`): `client` — shu mijoz ishlari, `case` — yoritiladigan ish.
        builder: (_, s) => CasesScreen(key: _linkKey(s), link: s.uri.queryParameters),
        routes: [
          GoRoute(
            path: ':id',
            builder: (_, s) => CaseDetailScreen(caseId: s.pathParameters['id']!),
          ),
        ],
      ),
      // "Mijozlardan hujjatlar" (2026-11-21, 2-band): `?client=<id>` — bitta
      // mijozniki, `?focus=<id>` — o'sha so'rov. Tasdiqlanmagan hisobga yopiq.
      GoRoute(
        path: Routes.sellerDocRequests,
        builder: (_, s) => SellerDocRequestsScreen(
          key: _linkKey(s),
          client: s.uri.queryParameters['client'] ?? '',
          focus: s.uri.queryParameters['focus'] ?? '',
          create: s.uri.queryParameters['new'] == '1',
        ),
      ),
      // ── Ish joyi (2026-11-23, web bilan tenglik) — menyu ustida, "orqaga" —
      // ochilgan joyga; tasdiqlanmagan hisobga yopiq (`appRedirect`). Ichki
      // sahifalar (formalar, papkalar, tafsilotlar) — sahifalarning o'zidan. ──
      // "Mijozlar": mijozlar bazasi; `/:id` — mijoz kartasi.
      GoRoute(
        path: Routes.sellerClients,
        builder: (_, s) => SellerClientsScreen(key: _linkKey(s), link: s.uri.queryParameters),
        routes: [
          GoRoute(
            path: ':id',
            builder: (_, s) => SellerClientScreen(clientId: s.pathParameters['id']!),
          ),
        ],
      ),
      // "Kalendar": `?day=` — kun, `?case=` — yangi voqea shu ishga, `?new=1` — forma; agent: `date…` — oraliq,
      // `focus` — voqea.
      GoRoute(
        path: Routes.sellerCalendar,
        builder: (_, s) => CalendarScreen(
          key: _linkKey(s),
          day: s.uri.queryParameters['day'] ?? '',
          caseId: s.uri.queryParameters['case'] ?? '',
          create: s.uri.queryParameters['new'] == '1',
          link: s.uri.queryParameters,
        ),
      ),
      // "Fayllar": `?folder=` — papka, `?case=` — shu ishning fayllari; agent (MD §F): `file` — yoritiladigan fayl,
      // `client`, `q`, `type`, `date…`, `page`, `range`.
      GoRoute(
        path: Routes.sellerFiles,
        builder: (_, s) => WorkspaceScreen(
          key: _linkKey(s),
          folderId: s.uri.queryParameters['folder'] ?? '',
          caseId: s.uri.queryParameters['case'] ?? '',
          fileId: s.uri.queryParameters['file'] ?? '',
          link: s.uri.queryParameters,
        ),
      ),
      // Bitta «Fayllarim» faylining yozuv matni (pleer va matn): qo'ng'iroq yozuvlari, mijoz kartasi,
      // bildirishnomalar, chatdagi qo'ng'iroq kartasi. Alohida yo'l — orqaga ochilgan joyga qaytadi
      // (`/s/files` ichida bo'lsa ostida «Fayllarim» turardi). Ruxsat — `/s/files` niki (redirect.dart).
      GoRoute(
        path: Routes.sellerFileTranscriptPath,
        builder: (_, s) => WorkspaceFileTranscriptPage(fileId: s.pathParameters['id'] ?? ''),
      ),
      // "Hujjat shablonlari" — faqat yurist.
      GoRoute(path: Routes.sellerTemplates, builder: (_, _) => const LawyerTemplatesScreen()),
      // "Uchrashuvlar" — `meetingsOpenFor` ochiq bo'lsa.
      GoRoute(path: Routes.meetings, builder: (_, _) => const MeetingsScreen()),
      // "Qo'ng'iroqlar" — qo'ng'iroqlar tarixi (bosh sahifa kartasi, 2026-11-23).
      GoRoute(path: Routes.sellerCalls, builder: (_, _) => const CallHistoryScreen()),
      // «AI yordamchi» (2026-12-07, MD `kdoc.md`): sahifa, amalni tasdiqlash va ovozli seans.
      GoRoute(path: Routes.agent, builder: (_, _) => const AgentHubScreen()),
      GoRoute(
        path: Routes.agentApprovalPath,
        builder: (_, s) => AgentApprovalScreen(id: s.pathParameters['id'] ?? ''),
      ),
      GoRoute(
        path: Routes.agentVoice,
        builder: (_, s) => AgentVoiceScreen(args: agentVoiceArgsOf(s.uri)),
      ),
      // Advokat AI vositalari (MD `LexGo_Lawyer_AI_Mobile.md`): shablonlar, mijozga savollar, yozuv matnlari.
      GoRoute(path: Routes.assistTemplates, builder: (_, _) => const ReplyTemplatesScreen()),
      GoRoute(
        path: Routes.assistIntake,
        builder: (_, s) => IntakeScreen(
          key: ValueKey(s.uri.toString()),
          about: AssistContext(
            clientId: s.uri.queryParameters['client'] ?? '',
            orderId: s.uri.queryParameters['order'] ?? '',
          ),
          clientName: s.uri.queryParameters['name'] ?? '',
        ),
      ),
      GoRoute(
        path: Routes.assistRecordings,
        builder: (_, s) => LawyerRecordingsScreen(
          key: ValueKey(s.uri.toString()),
          clientId: s.uri.queryParameters['client'] ?? '',
          clientName: s.uri.queryParameters['name'] ?? '',
          filter: s.uri.queryParameters['filter'] ?? '',
        ),
      ),
      GoRoute(
        path: Routes.assistRecordingPath,
        builder: (_, s) => LawyerRecordingPage(id: s.pathParameters['id'] ?? ''),
      ),
      // "Tashkilot" (advokat tashkiloti egasi); `/:id` — bitta tashkilot.
      GoRoute(
        path: Routes.organizations,
        builder: (_, _) => const OrganizationsScreen(),
        routes: [
          GoRoute(
            path: ':id',
            builder: (_, s) => OrganizationScreen(orgId: s.pathParameters['id']!),
          ),
        ],
      ),
      GoRoute(path: Routes.availability, builder: (_, _) => const AvailabilityScreen()),
      GoRoute(path: Routes.onboarding, builder: (_, _) => const OnboardingScreen()),
      GoRoute(path: Routes.license, builder: (_, _) => const LicenseScreen()),
      GoRoute(path: Routes.achievements, builder: (_, _) => const AchievementsScreen()),
      GoRoute(path: Routes.experience, builder: (_, _) => const ExperienceScreen()),
      // «Xizmat takliflarim» (2026-12-03 MD §3.1).
      GoRoute(
        path: Routes.sellerProposals,
        builder: (_, _) => const ProposalsScreen(),
        routes: [
          GoRoute(
            path: 'new',
            builder: (_, s) {
              final q = s.uri.queryParameters;
              return ProposalFormScreen(
                kind: ProposalKind.parse(q['kind']),
                serviceId: q['service'] ?? '',
                serviceName: q['name'] ?? '',
              );
            },
          ),
          GoRoute(
            path: ':id',
            builder: (_, s) => ProposalDetailScreen(proposalId: s.pathParameters['id']!),
            routes: [
              GoRoute(
                path: 'edit',
                builder: (_, s) => ProposalFormScreen(proposalId: s.pathParameters['id']),
              ),
            ],
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

/// Sessiya, rozilik yoki kirish animatsiyasi holati o'zgarganda router
/// `redirect` ni qayta hisoblaydi. Sessiyadan — faqat [appRedirect] o'qiydigan
/// qismi ([routerRefreshKey]) o'zgarsa: `/auth/me` qayta o'qilishi (403 dan
/// keyin), kabinet (yangi buyurtma) yoki rol siyosatining bir xil javobi
/// routerni qayta qurmaydi.
class _RouterRefresh extends ChangeNotifier {
  _RouterRefresh(Ref ref) {
    ref.listen(sessionProvider.select(routerRefreshKey), (_, _) => notifyListeners());
    ref.listen(consentGateProvider, (_, _) => notifyListeners());
    ref.listen(introDoneProvider, (_, _) => notifyListeners());
    // Kutayotgan rozilik — qo'ng'iroq ekrani yopilgach.
    ref.listen(activeCallProvider.select((c) => c?.screen ?? false), (_, _) {
      if (ref.read(consentGateProvider) == ConsentGateStatus.required) notifyListeners();
    });
  }
}

/// Qo'ng'iroq ekrani ko'rinib turibdi (ildiz navigatoridagi sahifa — GoRouter
/// yo'li emas, shuning uchun manzildan bilinmaydi).
bool _callOnScreen(Ref ref) => ref.read(activeCallProvider)?.screen ?? false;

/// [appRedirect] o'qiydigan sessiya maydonlari: holat, foydalanuvchi va rol,
/// hisob holati (`account_status`), cheklangan advokat ([SessionState.sellerLimited]),
/// rol siyosati holati, yopiq sahifalar va yopiq web yo'llari (`hidden_routes`),
/// kabinetdagi xabarlar ruxsati (`secure_chat`) va "Uchrashuvlar" ochiqligi
/// ([meetingsOpenFor] — `meetings.manage` ruxsati, kabinetdagi `calls`).
/// Qiymat bo'yicha solishtiriladi (record) — yangi, lekin bir xil obyektlar
/// (`copyWith`) o'zgarish emas. `redirect.dart` yangi maydon o'qisa, shu yerga
/// ham qo'shiladi.
Object routerRefreshKey(SessionState s) {
  final user = s.user;
  final policy = s.policy;
  final hidden = [...?policy.policy?.hiddenPageIds]..sort();
  final hiddenRoutes = [...?policy.policy?.hiddenRoutes]..sort();
  return (
    s.status,
    user?.id,
    user?.appRole,
    user?.accountStatus,
    s.sellerLimited,
    policy.status,
    hidden.join(','),
    hiddenRoutes.join(','),
    s.seller?.secureChat,
    meetingsOpenFor(s),
  );
}

/// Splash'dan keyingi birinchi ekranlar (xush kelibsiz, pastki menyu) yumshoq
/// paydo bo'ladi — logo animatsiyasidan keyin "sakrash" bo'lmasin.
CustomTransitionPage<void> _fadePage(GoRouterState state, Widget child) => CustomTransitionPage<void>(
  key: state.pageKey,
  child: child,
  transitionDuration: const Duration(milliseconds: 380),
  reverseTransitionDuration: const Duration(milliseconds: 250),
  transitionsBuilder: (_, animation, _, child) => FadeTransition(
    opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
    child: child,
  ),
);

/// Havola qabul qiladigan ro'yxat sahifasining kaliti: sahifa yo'li va so'rov parametrlari. Shu sahifa ochiq turganda
/// u boshqa parametrlar bilan qayta ochilsa (agent "ekranda ko'rsat", bildirishnoma — `go`, sahifa almashtirilmaydi),
/// u yangi havola bilan qaytadan quriladi — eski filtr, yoritiladigan qator va forma so'rovi (`new=1`) qolib ketmaydi.
/// Ichki sahifa ochilganda (`/s/chats/<id>`) ota sahifa kaliti o'zgarmaydi — faqat o'z yo'li ([GoRouterState.matchedLocation])
/// va so'rovi olinadi.
ValueKey<String> _linkKey(GoRouterState s) => ValueKey('${s.matchedLocation}?${s.uri.query}');
