import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/errors/app_exception.dart';

class Plan {
  final String id; final String name; final String description; final int durationDays; final double price; final String currency; final List<String> facilities; final bool isActive;
  Plan({required this.id,required this.name,required this.description,required this.durationDays,required this.price,required this.currency,required this.facilities,required this.isActive});
  factory Plan.fromMap(Map<String,dynamic> m)=>Plan(
    id:m['plan_id'] as String, name:(m['name']??'') as String, description:(m['description']??'') as String,
    durationDays:(m['duration_days']??0) as int, price:((m['price'] as num?)??0).toDouble(), currency:(m['currency_code']??'EGP') as String,
    facilities: (m['facilities'] as List?)?.map((e)=>e.toString()).toList() ?? const [],
    isActive:(m['is_active']??false) as bool,
  );
}

class Subscription {
  final String id; final String planName; final String status; final DateTime? startDate; final DateTime? endDate; final DateTime requestedAt; final double price; final String currency;
  Subscription({required this.id,required this.planName,required this.status,this.startDate,this.endDate,required this.requestedAt,required this.price,required this.currency});
  factory Subscription.fromMap(Map<String,dynamic> m)=>Subscription(
    id:m['subscription_id'] as String,
    planName:(m['plan_name_snapshot'] ?? m['plan_name'] ?? 'Plan') as String,
    status:(m['status']??'pending') as String,
    startDate: m['start_date']==null?null:DateTime.parse(m['start_date'] as String),
    endDate: m['end_date']==null?null:DateTime.parse(m['end_date'] as String),
    requestedAt: DateTime.parse(m['requested_at'] as String),
    price: ((m['price_snapshot'] as num?)??0).toDouble(),
    currency: (m['currency_snapshot']??'EGP') as String,
  );
}

class PaymentRecord {
  final String id; final String subscriptionId; final double amount; final String currency; final String method; final String status; final DateTime? paidAt; final DateTime createdAt; final String? planName;
  PaymentRecord({required this.id,required this.subscriptionId,required this.amount,required this.currency,required this.method,required this.status,this.paidAt,required this.createdAt,this.planName});
  factory PaymentRecord.fromMap(Map<String,dynamic> m){
    final sub = m['subscriptions'] as Map?;
    final plan = sub?['plan_name_snapshot'] ?? sub?['membership_plans']?['name'];
    return PaymentRecord(
      id:m['payment_id'] as String, subscriptionId:m['subscription_id'] as String,
      amount:((m['amount'] as num?)??0).toDouble(), currency:(m['currency_code']??'EGP') as String,
      method:(m['method']??'cash') as String, status:(m['status']??'pending') as String,
      paidAt: m['paid_at']==null?null:DateTime.parse(m['paid_at'] as String),
      createdAt: DateTime.parse(m['created_at'] as String),
      planName: plan as String?,
    );
  }
}

class MembershipRepository {
  final SupabaseClient _c;
  MembershipRepository(this._c);

  Future<List<Plan>> getActivePlans() async {
    final data = await _c.from('membership_plans').select().eq('is_active', true).order('price');
    return (data as List).map((e)=>Plan.fromMap(Map<String,dynamic>.from(e))).toList();
  }
  Future<Plan?> getPlan(String id) async {
    final data = await _c.from('membership_plans').select().eq('plan_id', id).maybeSingle();
    if (data==null) return null;
    return Plan.fromMap(Map<String,dynamic>.from(data));
  }
  Future<void> requestSubscription(String planId) async {
    try {
      await _c.rpc('request_subscription', params: {'p_plan_id': planId});
    } on PostgrestException catch (e) {
      throw AppException(e.message, code: e.code, cause: e);
    }
  }
  Future<List<Subscription>> getMySubscriptions() async {
    final uid = _c.auth.currentUser?.id;
    if (uid==null) return [];
    final data = await _c.from('subscriptions').select().eq('member_id', uid).order('requested_at', ascending:false);
    return (data as List).map((e)=>Subscription.fromMap(Map<String,dynamic>.from(e))).toList();
  }
  Future<Subscription?> getCurrentSubscription() async {
    final subs = await getMySubscriptions();
    for (final s in subs) { if (s.status=='active' || s.status=='pending') return s; }
    return subs.isEmpty ? null : subs.first;
  }
  Future<List<PaymentRecord>> getMyPayments() async {
    final uid = _c.auth.currentUser?.id;
    if (uid==null) return [];
    final data = await _c.from('payments')
      .select('*, subscriptions!inner(member_id, plan_name_snapshot)')
      .eq('subscriptions.member_id', uid)
      .order('created_at', ascending:false);
    return (data as List).map((e)=>PaymentRecord.fromMap(Map<String,dynamic>.from(e))).toList();
  }
}
