import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/agent/ui/agent_link.dart';
import 'package:tezkor_himoya_app/core/agent/ui/agent_ui_screens.dart';
import 'package:tezkor_himoya_app/core/router/routes.dart';
import 'package:tezkor_himoya_app/features/seller/data/work/models/seller_order.dart';

/// «Buyurtmalar» sahifasiga havola (MD §F `orders`): bo'lim (`section` yoki `status`), sana oralig'i
/// (`date`/`date_from`/`date_to` — buyurtma yaratilgan Toshkent kuni, backend `search_orders` bilan bir qoida),
/// to'lov holati, mijoz, qidiruv va yoritiladigan buyurtma (`focus`).
///
/// Havolasiz ochilsa — «Hammasi», agent filtrlarisiz (1-qoida). Agent havolasi oldingi agent filtrlarini to'liq
/// almashtiradi (qo'shib qo'ymaydi); filtrlar faqat sahifa ochiq turganda yashaydi.
@immutable
class OrdersLink {
  const OrdersLink({
    this.section = '',
    this.days,
    this.payment = '',
    this.client = '',
    this.query = '',
    this.focus = '',
    this.agent = false,
  });

  /// `all`, [Routes.sectionNew], [Routes.sectionActive], [Routes.sectionDone] yoki '' (berilmagan).
  final String section;
  final LinkDays? days;

  /// `paid`, `unpaid`, `pending` yoki ''.
  final String payment;

  /// Mijozning foydalanuvchi id'si (`client_user_id`).
  final String client;
  final String query;
  final String focus;

  /// Havolada bo'limdan boshqa parametr bor (agent yoki uning kartasi).
  final bool agent;

  bool get isEmpty => section.isEmpty && !agent;

  static const payments = {'paid', 'unpaid', 'pending'};

  static OrdersLink of(Map<String, String> q, {DateTime? now}) {
    String v(String k) => (q[k] ?? '').trim();
    String id(String k) => AgentPlace.validId(v(k)) ? v(k) : '';
    final section = switch (v('section')) {
      'all' => 'all',
      Routes.sectionNew || Routes.sectionOffers => Routes.sectionNew,
      Routes.sectionActive || Routes.sectionOrders => Routes.sectionActive,
      Routes.sectionDone => Routes.sectionDone,
      _ => switch (v('status').toLowerCase()) {
        'all' => 'all',
        'pending' || 'new' => Routes.sectionNew,
        'active' => Routes.sectionActive,
        'completed' || 'done' || 'cancelled' => Routes.sectionDone,
        _ => '',
      },
    };
    final payment = payments.contains(v('payment_status').toLowerCase()) ? v('payment_status').toLowerCase() : '';
    final query = v('q').length > 120 ? v('q').substring(0, 120) : v('q');
    const keys = ['status', 'date', 'date_from', 'date_to', 'payment_status', 'client', 'q', 'focus'];
    return OrdersLink(
      section: section,
      days: LinkDays.of(q, now: now),
      payment: payment,
      client: id('client'),
      query: query,
      focus: id('focus'),
      agent: keys.any((k) => v(k).isNotEmpty),
    );
  }

  /// [status] (buyurtmaning `payment_status`) [group] ga tushadimi (backend `payment_values`).
  static bool paymentIs(String group, String status) => switch (group) {
    'paid' => const {'paid', 'completed', 'released'}.contains(status),
    'unpaid' => const {'unpaid', 'failed'}.contains(status),
    'pending' => const {'pending', 'processing', 'held'}.contains(status),
    _ => true,
  };
}

/// Sahifadagi agent filtrlari (bo'lim va qidiruvdan tashqari).
@immutable
class OrdersAgentFilter {
  const OrdersAgentFilter({this.days, this.payment = '', this.client = ''});

  final LinkDays? days;
  final String payment;
  final String client;

  bool get isEmpty => days == null && payment.isEmpty && client.isEmpty;

  /// Buyurtma filtrdan o'tadimi. Buyurtmasiz qator (taklif) — filtr bo'lsa o'tmaydi (backend faqat buyurtmalarni
  /// sanaydi).
  bool keeps(SellerOrder? o) {
    if (isEmpty) return true;
    if (o == null) return false;
    if (days != null && !days!.contains(o.createdAt)) return false;
    if (payment.isNotEmpty && !OrdersLink.paymentIs(payment, o.paymentStatus)) return false;
    if (client.isNotEmpty && o.clientUserId != client) return false;
    return true;
  }

  OrdersAgentFilter without(String id) => OrdersAgentFilter(
    days: id == 'date' ? null : days,
    payment: id == 'payment' ? '' : payment,
    client: id == 'client' ? '' : client,
  );

  /// `ui_context.filters` uchun.
  Map<String, Object> get report => {
    ...?days?.report,
    if (payment.isNotEmpty) 'payment_status': payment,
    if (client.isNotEmpty) 'client': client,
  };
}
